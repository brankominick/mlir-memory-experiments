// driver.cpp

// Loads kernel variants, checks each against a plain C++ reference,
// then times them in interleaved, seeded-shuffled rounds with hardware counters.

//   bench run    --manifest M --out DIR [--rounds R] [--warmup W] [--reps-per-sample N]
//                       [--flush-mb M] [--settle-ms S] [--gate-ramp-ms MS] [--align-offset-bytes B]
//                       [--seed S] [--fault corrupt-output|blocked|wrong-dylib]
//                       [--kpc-user-only] [--kpc-rotate N]
//   bench check  --manifest M --out DIR          (correctness only)
//   bench stride --out DIR [--reps N]            (calibration C1)
//   bench gatetest --thermal-gate G [--gate-ramp-ms MS]
//   bench coreprobe
//   bench selftest-sha FILE                      (prints sha256)


#include "hw_counters/counter_backend.h"
#include "mlir/ExecutionEngine/CRunnerUtils.h"
#include "reference.h"
#include "sha256.h"

#include <algorithm>
#include <cerrno>
#include <cmath>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <cstring>
#include <ctime>
#include <fstream>
#include <iostream>
#include <map>
#include <sstream>
#include <string>
#include <vector>

#include <dlfcn.h>
#include <pthread.h>
#include <sys/mman.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <unistd.h>

#ifdef __APPLE__
#include <mach-o/dyld.h>
#include <pthread/qos.h>
#include <sys/sysctl.h>
#endif

namespace anchor {

uint64_t column_scan_load(const uint32_t*, size_t, size_t, size_t);
void column_scan_store(uint32_t*, size_t, size_t, size_t);
uint64_t chase(const uint64_t*, uint64_t, size_t);

using Desc = StridedMemRefType<float, 2>;

/*
Small Utilities
*/

struct DieError {
    int code;
};

[[noreturn]] static void die(const std::string& m, int code = 2) {
    std::cerr << "anchor-bench: " << m << "\n";
    throw DieError{code};
}

static uint64_t now_ns() {
#ifdef __APPLE__
    return clock_gettime_nsec_np(CLOCK_UPTIME_RAW);
#else
    timespec ts;
    clock_gettime(CLOCK_MONOTONIC_RAW, &ts);
    return uint64_t(ts.tv_sec) * 1000000000ull + uint64_t(ts.tv_nsec);
#endif
}

static long minflt() {
    rusage ru{};
    getrusage(RUSAGE_SELF, &ru);
    return ru.ru_minflt;
}

struct SplitMix64 {
    uint64_t s;
    explicit SplitMix64(uint64_t seed) : s(seed) {}
    uint64_t next() {
        uint64_t z = (s += 0x9e3779b97f4a7c15ull);
        z = (z ^ (z >> 30)) * 0xbf58476d1ce4e5b9ull;
        z = (z ^ (z >> 27)) * 0x94d049bb133111ebull;
        return z ^ (z >> 31);
    }
    uint64_t below(uint64_t n) { return next() % n; }
};

static std::string json_str(const std::string& s) {
    std::string o = "\"";
    for (char c : s) {
        switch (c) {
            case '"': o += "\\\""; break;
            case '\\': o += "\\\\"; break;
            case '\n': o += "\\n"; break;
            case '\t': o += "\\t"; break;
            default:
                if (static_cast<unsigned char>(c) < 0x20) {
                    char b[8];
                    std::snprintf(b, sizeof b, "\\u%04x", c);
                    o += b;
                } else {
                    o += c;
                }
        }
    }
    return o + "\"";
}

static size_t host_page_size() {
    static const size_t page = []() -> size_t {
        long p = sysconf(_SC_PAGESIZE);
        return (p > 0) ? static_cast<size_t>(p) : 4096;
    }();
    return page;
}

static void* aligned_buffer(size_t bytes, size_t* rounded_out = nullptr) {
    const size_t page = host_page_size();
    size_t rounded = (bytes + page - 1) / page * page;
    if (rounded == 0) rounded = page;
    void* p = nullptr;
    if (posix_memalign(&p, page, rounded) != 0) die("out of memory");
    std::memset(p, 0, rounded);
    if (rounded_out) *rounded_out = rounded;
    return p;
}

static bool touch_and_lock(void* p, size_t bytes) {
    const size_t page = host_page_size();
    volatile uint8_t* vp = static_cast<volatile uint8_t*>(p);
    for (size_t off = 0; off < bytes; off += page) {
        uint8_t b = vp[off];
        vp[off] = b;
    }
    return mlock(p, bytes) == 0;
}

static void mkdirs(const std::string& path) {
    std::string cur;
    std::stringstream ss(path);
    std::string part;
    if (!path.empty() && path[0] == '/') cur = "/";
    while (std::getline(ss, part, '/')) {
        if (part.empty()) continue;
        cur += part + "/";
        if (mkdir(cur.c_str(), 0755) != 0 && errno != EEXIST) die("cannot create " + cur);
    }
}

static std::string self_path() {
#ifdef __APPLE__
    char buf[4096];
    uint32_t n = sizeof buf;
    if (_NSGetExecutablePath(buf, &n) == 0) {
        char real[PATH_MAX];
        if (realpath(buf, real)) return real;
        return buf;
    }
    return "";
#else
    char buf[4096];
    ssize_t n = readlink("/proc/self/exe", buf, sizeof buf - 1);
    if (n <= 0) return "";
    buf[n] = 0;
    return buf;
#endif
}

#ifdef __APPLE__
static std::string sysctl_str(const char* name) {
    size_t n = 0;
    if (sysctlbyname(name, nullptr, &n, nullptr, 0) != 0 || n == 0) return "";
    std::string s(n, '\0');
    if (sysctlbyname(name, s.data(), &n, nullptr, 0) != 0) return "";
    while (!s.empty() && s.back() == '\0') s.pop_back();
    return s;
}
static long long sysctl_int(const char* name) {
    int64_t v = 0;
    size_t n = sizeof v;
    if (sysctlbyname(name, &v, &n, nullptr, 0) != 0) return -1;
    if (n == sizeof(int32_t)) return static_cast<int32_t>(v);
    return v;
}
#endif

static size_t host_cacheline_size() {
    static const size_t line = []() -> size_t {
#ifdef __APPLE__
        long long v = sysctl_int("hw.cachelinesize");
        if (v > 0 && (v & (v - 1)) == 0) return static_cast<size_t>(v);
#elif defined(_SC_LEVEL1_DCACHE_LINESIZE)
        long v = sysconf(_SC_LEVEL1_DCACHE_LINESIZE);
        if (v > 0 && (v & (v - 1)) == 0) return static_cast<size_t>(v);
#endif
        return 64;
    }();
    return line;
}

static std::string machine_json() {
    std::ostringstream o;
    o << "{";
#ifdef __APPLE__
    o << "\"hw.model\":" << json_str(sysctl_str("hw.model"))
      << ",\"cpu\":" << json_str(sysctl_str("machdep.cpu.brand_string"))
      << ",\"os\":" << json_str(sysctl_str("kern.osproductversion"))
      << ",\"os_build\":" << json_str(sysctl_str("kern.osversion"))
      << ",\"cachelinesize\":" << sysctl_int("hw.cachelinesize")
      << ",\"perflevel0\":{\"name\":" << json_str(sysctl_str("hw.perflevel0.name"))
      << ",\"physicalcpu\":" << sysctl_int("hw.perflevel0.physicalcpu")
      << ",\"l1dcachesize\":" << sysctl_int("hw.perflevel0.l1dcachesize")
      << ",\"l2cachesize\":" << sysctl_int("hw.perflevel0.l2cachesize") << "}"
      << ",\"perflevel1\":{\"name\":" << json_str(sysctl_str("hw.perflevel1.name"))
      << ",\"physicalcpu\":" << sysctl_int("hw.perflevel1.physicalcpu")
      << ",\"l1dcachesize\":" << sysctl_int("hw.perflevel1.l1dcachesize")
      << ",\"l2cachesize\":" << sysctl_int("hw.perflevel1.l2cachesize") << "}"
      << ",\"memsize\":" << sysctl_int("hw.memsize");
#endif
    o << "}";
    return o.str();
}

static void chown_to_sudo_user(const std::vector<std::string>& paths) {
    if (geteuid() != 0) return;
    const char* u = std::getenv("SUDO_UID");
    const char* g = std::getenv("SUDO_GID");
    if (!u || !g) return;
    for (const std::string& p : paths)
        if (chown(p.c_str(), static_cast<uid_t>(std::atol(u)), static_cast<gid_t>(std::atol(g))) != 0)
            std::cerr << "anchor-bench: warning: cannot chown " << p << "\n";
}


// Options

struct Options {
    std::string cmd, manifest, out, fault;
    int rounds = 30;
    int warmup = 3;
    int reps = 3;
    int reps_per_sample = 1;         // batch overwrite-only short calls (>= 500 us)
    int flush_mb = 32;               // per-call cache flush buffer (MiB, 0 = off)
    int settle_ms = 15;              // uniform pre-call DVFS settle spin (ms)
    int gate_ramp_ms = 150;          // post-sleep DVFS ramp spin (ms)
    size_t align_offset_bytes = 0;   //  stagger arg pointers by k * align_offset_bytes
    double thermal_gate_ghz = 0.0;   // 0 = off. Wait before each round until f >= this
    int gate_max_wait_s = 120;
    uint64_t seed = 20261004;
    bool seed_given = false;
    hw_counters::CounterOptions counters;
    std::vector<std::string> argv;
};

static Options parse(int argc, char** argv) {
    Options o;
    for (int i = 0; i < argc; ++i) o.argv.push_back(argv[i]);
    if (argc < 2) die("usage: anchor-bench run|check|stride|gatetest|coreprobe|selftest-sha ...");
    o.cmd = argv[1];
    for (int i = 2; i < argc; ++i) {
        std::string a = argv[i];
        auto val = [&](void) -> std::string {
            if (i + 1 >= argc) die("missing value for " + a);
            return argv[++i];
        };
        if (a == "--manifest") o.manifest = val();
        else if (a == "--out") o.out = val();
        else if (a == "--rounds") o.rounds = std::atoi(val().c_str());
        else if (a == "--warmup") o.warmup = std::atoi(val().c_str());
        else if (a == "--reps") o.reps = std::atoi(val().c_str());
        else if (a == "--reps-per-sample") o.reps_per_sample = std::atoi(val().c_str());
        else if (a == "--flush-mb") o.flush_mb = std::atoi(val().c_str());
        else if (a == "--settle-ms") o.settle_ms = std::atoi(val().c_str());
        else if (a == "--gate-ramp-ms") o.gate_ramp_ms = std::atoi(val().c_str());
        else if (a == "--align-offset-bytes") o.align_offset_bytes = std::strtoull(val().c_str(), nullptr, 10);
        else if (a == "--seed") { o.seed = std::strtoull(val().c_str(), nullptr, 10); o.seed_given = true; }
        else if (a == "--fault") o.fault = val();
        else if (a == "--kpc-user-only") o.counters.kpc_user_only = true;
        else if (a == "--kpc-rotate") o.counters.kpc_rotate = std::atoi(val().c_str());
        else if (a == "--thermal-gate") o.thermal_gate_ghz = std::atof(val().c_str());
        else if (a == "--gate-max-wait-s") o.gate_max_wait_s = std::atoi(val().c_str());
        else if (o.cmd == "selftest-sha" && o.manifest.empty()) o.manifest = a;
        else die("unknown argument " + a);
    }
    if (!o.fault.empty() && o.fault != "corrupt-output" && o.fault != "blocked" &&
        o.fault != "wrong-dylib")
        die("unknown fault " + o.fault);
    if (o.rounds < 1) die("--rounds must be >= 1");
    if (o.warmup < 0) die("--warmup must be >= 0");
    if (o.reps < 1) die("--reps must be >= 1");
    if (o.reps_per_sample < 1) die("--reps-per-sample must be >= 1");
    if (o.flush_mb < 0) die("--flush-mb must be >= 0");
    if (o.settle_ms < 0) die("--settle-ms must be >= 0");
    if (o.gate_ramp_ms < 0) die("--gate-ramp-ms must be >= 0");
    if (o.align_offset_bytes % 64 != 0) die("--align-offset-bytes must be a multiple of 64");
    return o;
}

struct Variant {
    std::string id, dylib, sha, symbol, family;
    bool has_ret = false;
    Shape ret;
    int out_arg = -1;
    std::vector<Shape> args;
    size_t group = 0;
    void* fn = nullptr;
    std::string correctness = "not-run";
    bool returns_owned = false;
};

struct Manifest {
    std::string family;
    uint64_t seed = 20261004;
    std::vector<Variant> variants;
};

static Shape parse_shape(const std::string& s) {
    size_t x = s.find('x');
    if (x == std::string::npos) die("bad shape " + s);
    return {std::atoll(s.substr(0, x).c_str()), std::atoll(s.substr(x + 1).c_str())};
}

static Manifest load_manifest(const std::string& path) {
    std::ifstream in(path);
    if (!in) die("cannot read manifest " + path);
    Manifest m;
    std::string line;
    bool magic = false;
    while (std::getline(in, line)) {
        if (line.empty() || line[0] == '#') continue;
        std::istringstream ls(line);
        std::string key;
        ls >> key;
        if (key == "anchor-bench-manifest") { int v; ls >> v; if (v != 1) die("manifest version"); magic = true; }
        else if (key == "family") ls >> m.family;
        else if (key == "seed") ls >> m.seed;
        else if (key == "variant") {
            Variant v;
            std::string ret, out, args;
            ls >> v.id >> v.dylib >> v.sha >> v.symbol >> ret >> out >> args;
            if (ret.rfind("ret=", 0) || out.rfind("out=", 0) || args.rfind("args=", 0))
                die("bad variant line: " + line);
            ret = ret.substr(4);
            v.has_ret = ret != "none";
            if (v.has_ret) v.ret = parse_shape(ret);
            v.out_arg = std::atoi(out.substr(4).c_str());
            std::stringstream as(args.substr(5));
            std::string a;
            while (std::getline(as, a, ',')) v.args.push_back(parse_shape(a));
            std::string fam;
            if (ls >> fam) {
                if (fam.rfind("family=", 0)) die("bad variant line: " + line);
                v.family = fam.substr(7);
            }
            m.variants.push_back(v);
        } else {
            die("unknown manifest key " + key);
        }
    }
    if (!magic) die("not an anchor-bench manifest: " + path);
    if (m.variants.empty()) die("manifest has no variants");
    for (Variant& v : m.variants) {
        if (v.family.empty()) v.family = m.family;
        if (v.family.empty()) die(v.id + ": no family (manifest default or family=)");
    }
    return m;
}

/*
// Kernel invocation (C interface: memref args by descriptor pointer; a memref
// result, if any, through a pointer to a result descriptor passed FIRST)
*/

static void invoke(const Variant& v, std::vector<Desc>& a, Desc* ret) {
    void* f = v.fn;
    using D = Desc*;
    if (v.has_ret) {
        switch (a.size()) {
            case 3: reinterpret_cast<void (*)(D, D, D, D)>(f)(ret, &a[0], &a[1], &a[2]); return;
            case 4: reinterpret_cast<void (*)(D, D, D, D, D)>(f)(ret, &a[0], &a[1], &a[2], &a[3]); return;
        }
    } else {
        switch (a.size()) {
            case 3: reinterpret_cast<void (*)(D, D, D)>(f)(&a[0], &a[1], &a[2]); return;
            case 4: reinterpret_cast<void (*)(D, D, D, D)>(f)(&a[0], &a[1], &a[2], &a[3]); return;
        }
    }
    die("unsupported arity for " + v.id);
}

static Desc make_desc(float* p, Shape s) {
    Desc d{};
    d.basePtr = p;
    d.data = p;
    d.offset = 0;
    d.sizes[0] = s.r;
    d.sizes[1] = s.c;
    d.strides[0] = s.c;
    d.strides[1] = 1;
    return d;
}

/*
// Core probe: which core type is this thread on? Counter-free, so it works
// without root. QoS is only a hint (observed 2026-10-04: a USER_INTERACTIVE
// thread launched from a background session ran on an E-core). A pointer chase
// over 32 KiB fits both cores' L1D; 96 KiB fits only the P-core's (128 KiB vs
// 64 KiB on the M3). On a P-core the two latencies are about equal; on an
// E-core the 96 KiB chase falls out to L2.
*/

struct CoreProbe { double ns_32k = 0, ns_96k = 0, ratio = 0; std::string verdict; };

static double chase_ns_per_step(size_t bytes, uint64_t seed) {
    const size_t line_words = 128 / 8, lines = bytes / 128;
    auto* next = static_cast<uint64_t*>(aligned_buffer(bytes));
    std::vector<uint64_t> perm(lines);
    for (size_t i = 0; i < lines; ++i) perm[i] = i;
    SplitMix64 rng(seed);
    for (size_t i = lines - 1; i > 0; --i) std::swap(perm[i], perm[rng.below(i)]);
    for (size_t i = 0; i < lines; ++i) next[perm[i] * line_words] = perm[(i + 1) % lines] * line_words;
    const size_t steps = size_t(1) << 20;
    volatile uint64_t sink = chase(next, perm[0] * line_words, lines * 4);   // warm
    double best = 1e30;
    for (int rep = 0; rep < 5; ++rep) {   // best of 5: the probe asks "can it be fast"
        uint64_t t0 = now_ns();
        sink = sink + chase(next, perm[0] * line_words, steps);
        best = std::min(best, double(now_ns() - t0) / double(steps));
    }
    std::free(next);
    return best;
}

static CoreProbe core_probe() {
    CoreProbe p;
    p.ns_32k = chase_ns_per_step(32 << 10, 1);
    p.ns_96k = chase_ns_per_step(96 << 10, 2);
    p.ratio = p.ns_96k / p.ns_32k;
    p.verdict = p.ratio < 1.6 ? "performance" : p.ratio > 2.2 ? "efficiency" : "ambiguous";
    return p;
}

static std::string probe_json(const CoreProbe& p) {
    std::ostringstream o;
    o << "{\"chase_ns_32k\":" << p.ns_32k << ",\"chase_ns_96k\":" << p.ns_96k
      << ",\"ratio\":" << p.ratio << ",\"verdict\":" << json_str(p.verdict) << "}";
    return o.str();
}

// ---------------------------------------------------------------------------
// run / check
// ---------------------------------------------------------------------------

// One input set per (family, arg shapes): buffers, pristine DPS output, reference.
struct Group {
    std::string family;
    const Family* fam = nullptr;
    std::vector<Shape> shapes;
    std::vector<float*> args;
    std::vector<float> pristine_out, expected;
};

struct Bench {
    Options opt;
    Manifest m;
    std::vector<Group> groups;
    std::string inputs_sha;
    bool mlock_ok = true;

    std::string hash_inputs() {
        Sha256 h;
        for (const Group& g : groups)
            for (size_t i = 0; i < g.args.size(); ++i)
                if (static_cast<int>(i) != g.fam->dps_out)
                    h.update(reinterpret_cast<const uint8_t*>(g.args[i]), g.shapes[i].n() * sizeof(float));
        return h.hex();
    }

    void reset_out(const Variant& v) {
        Group& g = groups[v.group];
        std::memcpy(g.args[g.fam->dps_out], g.pristine_out.data(), g.pristine_out.size() * sizeof(float));
    }

    bool aliases_args(const float* p) {
        const auto addr = reinterpret_cast<std::uintptr_t>(p);
        for (const Group& g : groups) {
            for (size_t i = 0; i < g.args.size(); ++i) {
                const auto lo = reinterpret_cast<std::uintptr_t>(g.args[i]);
                const auto hi = reinterpret_cast<std::uintptr_t>(g.args[i] + g.shapes[i].n());
                if (addr >= lo && addr < hi) return true;
            }
        }
        return false;
    }

    // One call; returns the result values row-major (for correctness only).
    std::vector<float> call_and_read(Variant& v, std::vector<Desc>& descs) {
        Desc ret{};
        reset_out(v);
        invoke(v, descs, v.has_ret ? &ret : nullptr);
        std::vector<float> out;
        if (v.has_ret) {
            if (!ret.data || ret.sizes[0] != v.ret.r || ret.sizes[1] != v.ret.c)
                die(v.id + ": returned memref descriptor has invalid data pointer or shape");
            out.resize(v.ret.n());
            for (int64_t i = 0; i < v.ret.r; ++i)
                for (int64_t j = 0; j < v.ret.c; ++j)
                    out[i * v.ret.c + j] = ret.data[ret.offset + i * ret.strides[0] + j * ret.strides[1]];
            const bool owned = !aliases_args(ret.basePtr);
            v.returns_owned = owned;
            if (owned)
                std::free(ret.basePtr);
        } else {
            const Group& g = groups[v.group];
            const float* p = g.args[v.out_arg];
            out.assign(p, p + g.shapes[v.out_arg].n());
        }
        return out;
    }

    static bool same_shapes(const std::vector<Shape>& a, const std::vector<Shape>& b) {
        if (a.size() != b.size()) return false;
        for (size_t i = 0; i < a.size(); ++i)
            if (a[i].r != b[i].r || a[i].c != b[i].c) return false;
        return true;
    }

    void setup() {
        m = load_manifest(opt.manifest);
        if (opt.seed_given) m.seed = opt.seed;
        for (Variant& v : m.variants) {
            const Family* fam = family(v.family);
            if (!fam) die(v.id + ": unknown family " + v.family);
            if (static_cast<int>(v.args.size()) != fam->nargs) die(v.id + ": arg count does not match family");
            if (std::string e = check_shapes(v.family, v.args); !e.empty()) die(v.id + ": " + e);
            if (exact_bound(v.family, v.args) >= (int64_t(1) << 24))
                die(v.id + ": sizes too large for bit-exact f32 correctness (bound >= 2^24)");
            size_t gi = 0;
            while (gi < groups.size() && !(groups[gi].family == v.family && same_shapes(groups[gi].shapes, v.args))) ++gi;
            if (gi == groups.size()) groups.push_back(Group{v.family, fam, v.args, {}, {}, {}});
            v.group = gi;
            const Shape& outs = v.args[fam->dps_out];
            if (v.has_ret ? (v.ret.r != outs.r || v.ret.c != outs.c)
                          : (v.out_arg < 0 || v.out_arg >= static_cast<int>(v.args.size()) ||
                             v.args[v.out_arg].r != outs.r || v.args[v.out_arg].c != outs.c))
                die(v.id + ": result location inconsistent with family");
        }
        // Verify, then load. The hash check is the last gate before dlopen.
        for (size_t i = 0; i < m.variants.size(); ++i) {
            Variant& v = m.variants[i];
            std::string expected_sha = v.sha;
            if (opt.fault == "wrong-dylib" && i == 0)   // deliberate, for the self-test
                expected_sha[0] = expected_sha[0] == '0' ? '1' : '0';
            std::string got = sha256_file(v.dylib);
            if (got != expected_sha)
                die(v.id + ": dylib sha256 mismatch (" + v.dylib + "): manifest " + expected_sha +
                        ", file " + (got.empty() ? "<unreadable>" : got), 4);
            void* h = dlopen(v.dylib.c_str(), RTLD_NOW | RTLD_LOCAL);
            if (!h) die(v.id + ": dlopen failed: " + dlerror());
            v.fn = dlsym(h, v.symbol.c_str());
            if (!v.fn) die(v.id + ": symbol " + v.symbol + " not found");
        }
        // Inputs: small integers in {-2..2} as f32 (see reference.h). Group g is
        // seeded with seed + g, so a single-group manifest gets exactly the inputs
        // the single-family driver produced.
        for (size_t gi = 0; gi < groups.size(); ++gi) {
            Group& g = groups[gi];
            SplitMix64 rng(m.seed + gi);
            for (size_t ai = 0; ai < g.shapes.size(); ++ai) {
                const Shape& s = g.shapes[ai];
                const size_t shift = opt.align_offset_bytes ? ((ai * opt.align_offset_bytes) % host_page_size()) : 0;
                size_t alloc_bytes = 0;
                uint8_t* raw = static_cast<uint8_t*>(aligned_buffer(s.n() * sizeof(float) + shift, &alloc_bytes));
                float* p = reinterpret_cast<float*>(raw + shift);
                for (int64_t i = 0; i < s.n(); ++i) p[i] = static_cast<float>(int(rng.below(5)) - 2);
                if (!touch_and_lock(raw, alloc_bytes)) mlock_ok = false;
                g.args.push_back(p);
            }
            g.pristine_out.assign(g.args[g.fam->dps_out], g.args[g.fam->dps_out] + g.shapes[g.fam->dps_out].n());
            std::vector<const float*> cargs(g.args.begin(), g.args.end());
            reference(g.family, cargs, g.shapes, g.expected);
        }
        inputs_sha = hash_inputs();
    }

    // Returns the number of variants that failed.
    int correctness(std::vector<std::vector<Desc>>& descs) {
        int failed = 0;
        for (size_t i = 0; i < m.variants.size(); ++i) {
            Variant& v = m.variants[i];
            const std::vector<float>& expected = groups[v.group].expected;
            std::vector<float> got = call_and_read(v, descs[i]);
            if (got.size() != expected.size()) {
                v.correctness = "SIZE MISMATCH: got " + std::to_string(got.size()) +
                                ", expected " + std::to_string(expected.size());
                ++failed;
                continue;
            }
            if (opt.fault == "corrupt-output" && i == 0 && !got.empty()) got[0] += 1.0f;   // deliberate
            int64_t bad = -1;
            for (size_t k = 0; k < got.size(); ++k)
                if (std::memcmp(&got[k], &expected[k], sizeof(float)) != 0) { bad = int64_t(k); break; }
            if (bad < 0) {
                v.correctness = "bit-exact";
            } else {
                std::ostringstream os;
                os << "MISMATCH at element " << bad << ": got " << got[bad] << ", expected " << expected[bad];
                v.correctness = os.str();
                ++failed;
            }
        }
        return failed;
    }

    std::string header(const std::string& status, const hw_counters::ICounterBackend* be,
                       const std::string& qos, uint64_t t0, uint64_t t1, bool inputs_ok,
                       const std::string& probes = "null") {
        std::ostringstream o;
        o << "{\"schema\":\"anchor-bench/v1\",\"status\":" << json_str(status)
          << ",\"command\":" << json_str(opt.cmd) << ",\"argv\":[";
        for (size_t i = 0; i < opt.argv.size(); ++i) o << (i ? "," : "") << json_str(opt.argv[i]);
        std::string self = self_path();
        o << "],\"driver\":{\"path\":" << json_str(self) << ",\"sha256\":" << json_str(sha256_file(self)) << "}"
          << ",\"manifest\":{\"path\":" << json_str(opt.manifest)
          << ",\"sha256\":" << json_str(sha256_file(opt.manifest)) << "}"
          << ",\"groups\":[";
        for (size_t g = 0; g < groups.size(); ++g) {
            o << (g ? "," : "") << "{\"family\":" << json_str(groups[g].family)
              << ",\"definition\":" << json_str(groups[g].fam->what) << ",\"args\":[";
            for (size_t k = 0; k < groups[g].shapes.size(); ++k)
                o << (k ? "," : "") << json_str(std::to_string(groups[g].shapes[k].r) + "x" +
                                               std::to_string(groups[g].shapes[k].c));
            o << "]}";
        }
        o << "]"
          << ",\"seed\":" << m.seed << ",\"rounds\":" << opt.rounds << ",\"warmup\":" << opt.warmup
          << ",\"reps_per_sample\":" << opt.reps_per_sample
          << ",\"flush_mb\":" << opt.flush_mb
          << ",\"settle_ms\":" << opt.settle_ms
          << ",\"gate_ramp_ms\":" << opt.gate_ramp_ms
          << ",\"align_offset_bytes\":" << opt.align_offset_bytes
          << ",\"mlock_ok\":" << (mlock_ok ? "true" : "false")
          << ",\"schedule\":" << json_str(opt.fault == "blocked" ? "blocked (FAULT)" : "interleaved-balanced-latin")
          << ",\"fault\":" << json_str(opt.fault)
          << ",\"euid\":" << geteuid()
          << ",\"counters\":{\"backend\":" << json_str(be ? be->name() : "none")
          << ",\"available\":" << (be && be->available() ? "true" : "false")
          << ",\"config\":" << (be && !be->config().empty() ? be->config() : "null") << "}"
          << ",\"qos\":" << json_str(qos) << ",\"core_probe\":" << probes
          << ",\"inputs_unchanged\":" << (inputs_ok ? "true" : "false")
          << ",\"machine\":" << machine_json()
          << ",\"t_start_ns\":" << t0 << ",\"t_end_ns\":" << t1 << ",\"variants\":[";
        for (size_t i = 0; i < m.variants.size(); ++i) {
            const Variant& v = m.variants[i];
            o << (i ? "," : "") << "{\"id\":" << json_str(v.id) << ",\"dylib\":" << json_str(v.dylib)
              << ",\"sha256\":" << json_str(v.sha) << ",\"symbol\":" << json_str(v.symbol)
              << ",\"family\":" << json_str(v.family) << ",\"group\":" << v.group
              << ",\"result\":" << json_str(v.has_ret ? "returned" : "arg " + std::to_string(v.out_arg))
              << ",\"correctness\":" << json_str(v.correctness) << "}";
        }
        o << "]}\n";
        return o.str();
    }
};

// Thermal gate and pre-call state equalization.
// The fanless M3 (Mac15,12) holds ~3.78 GHz for ~2.5 min of sustained load, then drops to ~3.0 GHz.
// Post-sleep DVFS ramp takes 80-120 ms (plateau ~4.03 GHz by 120 ms), so after a sleep(2) the gate
// spins for gate_ramp_ms (default 150 ms) before measuring over 10 ms.
struct GateResult { double ghz = 0; int waits = 0; bool timed_out = false; };

static void busy_spin_ms(int ms) {
    if (ms <= 0) return;
    volatile double a = 1.0000001, b = 0.9999999;
    const uint64_t dur = static_cast<uint64_t>(ms) * 1'000'000ull;
    const uint64_t t0 = now_ns();
    while (now_ns() - t0 < dur) {
        a = a * 1.0000001 + b;
        b = b * 0.9999999 + 1e-7;
    }
}

static double spin_ghz(hw_counters::ICounterBackend& be, int ramp_ms = 20) {
    busy_spin_ms(ramp_ms);
    volatile double a = 1.0000001, b = 0.9999999;
    be.start();
    const uint64_t t0 = now_ns();
    while (now_ns() - t0 < 10'000'000ull) {
        a = a * 1.0000001 + b;
        b = b * 0.9999999 + 1e-7;
    }
    const uint64_t t1 = now_ns();
    hw_counters::CounterSnapshot c = be.stop();
    return (c.available && t1 > t0) ? (double(c.cycles) / double(t1 - t0)) : 0.0;
}

constexpr int kGateBudgetS = 900;   // total gate sleeping per run; then the gate disables itself
static int g_gate_slept_s = 0;

static GateResult thermal_gate(hw_counters::ICounterBackend& be, double min_ghz, int max_wait_s,
                               int ramp_ms, bool after_sleep = false) {
    GateResult g;
    if (min_ghz <= 0 || !be.available()) 
        return g;
    bool slept = after_sleep;
    for (;;) {
        g.ghz = spin_ghz(be, slept ? ramp_ms : 10);
        if (g.ghz >= min_ghz) 
            return g;
        if (g.waits * 2 >= max_wait_s || g_gate_slept_s >= kGateBudgetS) {
            g.timed_out = true; 
            return g; 
        }
        ++g.waits;
        g_gate_slept_s += 2;
        sleep(2);
        slept = true;
    }
}

// make every within-round variant slot starts from identical cold L1D/L2/prefetcher state
static uint64_t flush_caches(uint8_t* buf, size_t bytes) {
    if (!buf || bytes == 0) return 0;
    volatile uint64_t acc = 0;
    const size_t kLine = host_cacheline_size();
    for (size_t off = 0; off < bytes; off += kLine) {
        uint8_t v = buf[off] + 1;
        buf[off] = v;
        acc = acc + v;
    }
    return acc;
}

static void write_file_checked(const std::string& path, const std::string& content) {
    std::ofstream out(path);
    if (!out.is_open()) die("cannot open " + path + " for writing");
    out << content;
    out.flush();
    if (!out.good()) die("write failed for " + path);
}

static int cmd_run(const Options& opt, bool timing) {
    if (opt.manifest.empty() || opt.out.empty()) die("--manifest and --out are required");
    Bench b;
    b.opt = opt;
    b.setup();
    mkdirs(opt.out);
    const std::string hdr_path = opt.out + "/header.json";
    const std::string csv_path = opt.out + "/samples.csv";

    std::vector<std::vector<Desc>> descs(b.m.variants.size());
    for (size_t i = 0; i < b.m.variants.size(); ++i) {
        const Group& g = b.groups[b.m.variants[i].group];
        for (size_t k = 0; k < g.args.size(); ++k) descs[i].push_back(make_desc(g.args[k], g.shapes[k]));
    }

    uint64_t t0 = now_ns();
    int failed = b.correctness(descs);
    if (failed || !timing) {
        bool ok = b.hash_inputs() == b.inputs_sha;
        std::string status = failed ? "correctness-failed" : (ok ? "correctness-ok" : "inputs-modified");
        write_file_checked(hdr_path, b.header(status, nullptr, "n/a", t0, now_ns(), ok));
        chown_to_sudo_user({opt.out, hdr_path});
        for (const Variant& v : b.m.variants)
            std::cout << v.id << ": " << v.correctness << "\n";
        if (failed) { std::cerr << "anchor-bench: correctness FAILED for " << failed << " variant(s); not timed\n"; return 3; }
        if (!ok) { std::cerr << "anchor-bench: a kernel modified an input buffer\n"; return 3; }
        return 0;
    }

    std::string qos = "unsupported";
#ifdef __APPLE__
    int qrc = pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
    qos = qrc == 0 ? "QOS_CLASS_USER_INTERACTIVE" : "pthread_set_qos_class_self_np failed rc=" + std::to_string(qrc);
#endif
    auto backend = hw_counters::make_counter_backend(opt.counters);
    if (!backend->available())
        std::cerr << "anchor-bench: hardware counters unavailable (" << backend->name()
                  << "); timing only. Counters need root on macOS.\n";

    const CoreProbe probe_start = core_probe();
    if (probe_start.verdict != "performance")
        std::cerr << "anchor-bench: WARNING: core probe says '" << probe_start.verdict
                  << "' (96K/32K chase ratio " << probe_start.ratio << "); a background or "
                     "clamped session runs on E-cores. Launch from a foreground terminal.\n";

    const size_t nv = b.m.variants.size();
    if (opt.reps_per_sample > 1) {
        for (const Variant& v : b.m.variants) {
            if (v.family == "matmul_plain" || v.family == "matmul_t") {
                die("--reps-per-sample > 1 is refused for accumulating family '" + v.family +
                    "' (" + v.id + "); only overwrite-only families may batch");
            }
        }
    }

    // Allocate and lock the cache-flush buffer before warmup so all harness pages are resident.
    uint8_t* flush_buf = nullptr;
    size_t flush_bytes = static_cast<size_t>(opt.flush_mb) * (size_t(1) << 20);
    if (flush_bytes > 0) {
        size_t alloc_bytes = 0;
        flush_buf = static_cast<uint8_t*>(aligned_buffer(flush_bytes, &alloc_bytes));
        if (!touch_and_lock(flush_buf, alloc_bytes)) b.mlock_ok = false;
    }

    // Warmup mirrors the timed call (flush + full reps_per_sample) so libmalloc magazines
    // and code pages are faulted in before round 0.
    volatile uint64_t warmup_sink = 0;
    for (int w = 0; w < opt.warmup; ++w) {
        for (size_t i = 0; i < nv; ++i) {
            Variant& v = b.m.variants[i];
            b.reset_out(v);
            if (flush_buf) warmup_sink = warmup_sink + flush_caches(flush_buf,
            flush_bytes);
            for (int rep = 0; rep < opt.reps_per_sample; ++rep) {
                Desc ret{};
                invoke(v, descs[i], v.has_ret ? &ret : nullptr);
                if (v.has_ret && v.returns_owned) std::free(ret.basePtr);
            }
        }
    }
    (void)warmup_sink;

    if (opt.thermal_gate_ghz > 0 && backend->available())
        busy_spin_ms(opt.gate_ramp_ms);

    // Schedule: (round, variant) pairs in execution order.
    std::vector<std::pair<int, size_t>> sched;
    SplitMix64 rng(b.m.seed ^ 0x5eed5eed5eed5eedull);
    if (opt.fault == "blocked") {   // deliberate confound for schedule check
        for (size_t i = 0; i < nv; ++i)
            for (int r = 0; r < opt.rounds; ++r) sched.push_back({r, i});
    } else {
        std::vector<size_t> perm(nv), shifts(nv);
        int r = 0;
        while (r + static_cast<int>(nv) <= opt.rounds) {
            for (size_t i = 0; i < nv; ++i) { perm[i] = i; shifts[i] = i; }
            for (size_t i = nv; i > 1; --i) std::swap(perm[i - 1], perm[rng.below(i)]);
            for (size_t i = nv; i > 1; --i) std::swap(shifts[i - 1], shifts[rng.below(i)]);
            for (size_t k = 0; k < nv; ++k) {
                for (size_t j = 0; j < nv; ++j)
                    sched.push_back({r + static_cast<int>(k), perm[(j + shifts[k]) % nv]});
            }
            r += static_cast<int>(nv);
        }
        while (r < opt.rounds) {
            for (size_t i = 0; i < nv; ++i) perm[i] = i;
            for (size_t i = nv; i > 1; --i) std::swap(perm[i - 1], perm[rng.below(i)]);
            for (size_t i : perm) sched.push_back({r, i});
            ++r;
        }
    }

    std::ofstream csv(csv_path);
    if (!csv.is_open()) die("cannot open " + csv_path + " for writing");
    csv << "seq,round,variant,reps,wall_ns,cycles,instructions,l1d_ld_miss,l1d_st_miss,l1d_tlb_miss,"
           "papi_l1_dcm,papi_l2_dcm,papi_l3_tcm,minflt,counters\n";
    const std::string gate_path = opt.out + "/gate.csv";
    std::ofstream gate_csv(gate_path);
    if (!gate_csv.is_open()) die("cannot open " + gate_path + " for writing");
    gate_csv << "round,ghz,waits,timed_out\n";
    int gate_waits_total = 0, gate_timeouts = 0;
    int last_epoch = -1;
    volatile uint64_t flush_sink = 0;
    for (size_t s = 0; s < sched.size(); ++s) {
        auto [r, i] = sched[s];
        const int epoch = (opt.fault == "blocked") ? static_cast<int>(s / nv) : r;
        if (epoch != last_epoch && opt.thermal_gate_ghz > 0) {   // once per round/epoch
            GateResult gr = thermal_gate(*backend, opt.thermal_gate_ghz, opt.gate_max_wait_s,
                                         opt.gate_ramp_ms);
            gate_csv << epoch << "," << gr.ghz << "," << gr.waits << "," << (gr.timed_out ? 1 : 0) << "\n";
            gate_waits_total += gr.waits;
            gate_timeouts += gr.timed_out;
        }
        last_epoch = epoch;
        Variant& v = b.m.variants[i];
        b.reset_out(v);
        // equalize cache + DVFS state before every variant call (slot 0..nv-1).
        if (flush_buf) flush_sink = flush_sink + flush_caches(flush_buf, flush_bytes);
        if (opt.settle_ms > 0) busy_spin_ms(opt.settle_ms);
        long f0 = minflt();
        backend->start();
        uint64_t w0 = now_ns();
        for (int rep = 0; rep < opt.reps_per_sample; ++rep) {
            Desc ret{};
            invoke(v, descs[i], v.has_ret ? &ret : nullptr);
            if (v.has_ret && v.returns_owned)
                std::free(ret.basePtr);
        }
        uint64_t w1 = now_ns();
        hw_counters::CounterSnapshot c = backend->stop();
        long f1 = minflt();
        csv << s << "," << r << "," << v.id << "," << opt.reps_per_sample << "," << (w1 - w0) << ","
            << c.cycles << "," << c.instructions << "," << c.l1d_ld_miss << "," << c.l1d_st_miss << ","
            << c.l1d_tlb_miss << "," << c.papi_l1_dcm << "," << c.papi_l2_dcm << "," << c.papi_l3_tcm << ","
            << (f1 - f0) << "," << (c.available ? 1 : 0) << "\n";
    }
    if (flush_buf) 
        std::free(flush_buf);
    csv.flush();
    if (!csv.good()) die("write failed for " + csv_path);
    csv.close();
    gate_csv.flush();
    if (!gate_csv.good()) die("write failed for " + gate_path);
    gate_csv.close();
    uint64_t t1 = now_ns();
    const CoreProbe probe_end = core_probe();
    bool ok = b.hash_inputs() == b.inputs_sha;
    std::string probes = "{\"start\":" + probe_json(probe_start) + ",\"end\":" + probe_json(probe_end) +
                         "},\"thermal_gate\":{\"min_ghz\":" + std::to_string(opt.thermal_gate_ghz) +
                         ",\"max_wait_s\":" + std::to_string(opt.gate_max_wait_s) +
                         ",\"total_waits\":" + std::to_string(gate_waits_total) +
                         ",\"timeouts\":" + std::to_string(gate_timeouts) +
                         ",\"active\":" + (opt.thermal_gate_ghz > 0 && backend->available() ? "true" : "false") + "}";
    write_file_checked(hdr_path, b.header(ok ? "complete" : "inputs-modified", backend.get(), qos, t0, t1, ok, probes));
    chown_to_sudo_user({opt.out, hdr_path, csv_path, gate_path});
    std::cout << "anchor-bench: " << sched.size() << " samples, " << nv << " variants, counters "
              << (backend->available() ? "on" : "OFF") << " -> " << opt.out << "\n";
    return ok ? 0 : 3;
}

// ---------------------------------------------------------------------------
// stride (calibration C1)
// ---------------------------------------------------------------------------

static int cmd_stride(const Options& opt) {
    if (opt.out.empty()) die("--out is required");
    mkdirs(opt.out);
    std::string qos = "unsupported";
#ifdef __APPLE__
    qos = pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0) == 0 ? "QOS_CLASS_USER_INTERACTIVE" : "failed";
#endif
    auto be = hw_counters::make_counter_backend(opt.counters);
    if (!be->available())
        std::cerr << "anchor-bench: counters unavailable; stride calibration will record timing only\n";
    const CoreProbe probe = core_probe();

    const std::vector<size_t> footprints = {16 << 10, 32 << 10, 64 << 10, 96 << 10, 128 << 10, 192 << 10,
                                            256 << 10, 512 << 10, 1 << 20, 4 << 20, 8 << 20, 16 << 20,
                                            24 << 20, 32 << 20, 64 << 20, 256 << 20};
    const std::vector<size_t> strides = {4, 64, 128, 256, 4096};
    const size_t target = size_t(1) << 22;

    const std::string csv_path = opt.out + "/stride.csv";
    std::ofstream csv(csv_path);
    if (!csv.is_open()) die("cannot open " + csv_path + " for writing");
    csv << "op,footprint_bytes,stride_bytes,rep,accesses,wall_ns,cycles,instructions,l1d_ld_miss,"
           "l1d_st_miss,l1d_tlb_miss,counters\n";
    volatile uint64_t sink = 0;
    auto measure = [&](const char* op, size_t fp, size_t st, int rep, size_t accesses, auto&& fn) {
        be->start();
        uint64_t w0 = now_ns();
        fn();
        uint64_t w1 = now_ns();
        hw_counters::CounterSnapshot c = be->stop();
        csv << op << "," << fp << "," << st << "," << rep << "," << accesses << "," << (w1 - w0) << ","
            << c.cycles << "," << c.instructions << "," << c.l1d_ld_miss << "," << c.l1d_st_miss << ","
            << c.l1d_tlb_miss << "," << (c.available ? 1 : 0) << "\n";
    };
    for (size_t fp : footprints) {
        auto* buf = static_cast<uint32_t*>(aligned_buffer(fp));
        const size_t n = fp / 4;
        for (size_t i = 0; i < n; ++i) buf[i] = uint32_t(i);
        for (size_t st : strides) {
            const size_t sw = st / 4;
            if (sw >= n) continue;
            const size_t passes = std::max<size_t>(1, (target + n - 1) / n);
            sink += column_scan_load(buf, n, sw, 1);   // warm
            for (int rep = 0; rep < opt.reps; ++rep) {
                measure("load", fp, st, rep, passes * n, [&] { sink += column_scan_load(buf, n, sw, passes); });
                measure("store", fp, st, rep, passes * n, [&] { column_scan_store(buf, n, sw, passes); });
            }
        }
        // Pointer chase over a random single cycle of cache lines (Sattolo).
        const size_t line_words = 128 / 8;
        const size_t lines = fp / 128;
        if (lines >= 2) {
            auto* next = reinterpret_cast<uint64_t*>(buf);
            std::vector<uint64_t> perm(lines);
            for (size_t i = 0; i < lines; ++i) perm[i] = i;
            SplitMix64 rng(opt.seed + fp);
            for (size_t i = lines - 1; i > 0; --i) std::swap(perm[i], perm[rng.below(i)]);
            for (size_t i = 0; i < lines; ++i) next[perm[i] * line_words] = perm[(i + 1) % lines] * line_words;
            const size_t steps = std::max(target, lines);
            sink += chase(next, perm[0] * line_words, lines);   // warm
            for (int rep = 0; rep < opt.reps; ++rep)
                measure("chase", fp, 128, rep, steps, [&] { sink += chase(next, perm[0] * line_words, steps); });
        }
        std::free(buf);
    }
    csv.flush();
    if (!csv.good()) die("write failed for " + csv_path);
    csv.close();
    const std::string hdr_path = opt.out + "/header.json";
    std::string self = self_path();
    std::ostringstream shdr;
    shdr << "{\"schema\":\"anchor-bench-stride/v1\",\"driver\":{\"path\":" << json_str(self)
         << ",\"sha256\":" << json_str(sha256_file(self)) << "},\"euid\":" << geteuid()
         << ",\"counters\":{\"backend\":" << json_str(be->name()) << ",\"available\":"
         << (be->available() ? "true" : "false") << ",\"config\":"
         << (be->config().empty() ? "null" : be->config()) << "},\"qos\":" << json_str(qos)
         << ",\"core_probe\":" << probe_json(probe)
         << ",\"reps\":" << opt.reps << ",\"machine\":" << machine_json()
         << ",\"sink\":" << sink << "}\n";
    write_file_checked(hdr_path, shdr.str());
    chown_to_sudo_user({opt.out, csv_path, hdr_path});
    std::cout << "anchor-bench stride: wrote " << csv_path << " (counters " << (be->available() ? "on" : "OFF") << ")\n";
    return 0;
}

} 

int main(int argc, char** argv) try {
    anchor::Options opt = anchor::parse(argc, argv);
    if (opt.cmd == "run") return anchor::cmd_run(opt, /*timing=*/true);
    if (opt.cmd == "check") return anchor::cmd_run(opt, /*timing=*/false);
    if (opt.cmd == "stride") return anchor::cmd_stride(opt);
    if (opt.cmd == "gatetest") {   // exercise both immediate and post-sleep ramp paths
#ifdef __APPLE__
        pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
#endif
        auto be = hw_counters::make_counter_backend(opt.counters);
        if (!be->available()) { std::cerr << "gatetest: counters unavailable (run with sudo)\n"; return 2; }
        double best_imm = 0, best_sleep = 0;
        for (int i = 0; i < 3; ++i) {
            double g = anchor::spin_ghz(*be, 20);
            best_imm = std::max(best_imm, g);
            std::cout << "gatetest immediate spin " << i << ": " << g << " GHz\n";
        }
        sleep(2);
        for (int i = 0; i < 3; ++i) {
            double g = anchor::spin_ghz(*be, opt.gate_ramp_ms);
            best_sleep = std::max(best_sleep, g);
            std::cout << "gatetest post-sleep spin " << i << " (ramp " << opt.gate_ramp_ms
                      << " ms): " << g << " GHz\n";
        }
        bool ok = best_imm >= opt.thermal_gate_ghz && best_sleep >= opt.thermal_gate_ghz;
        std::cout << "gatetest: immediate " << best_imm << " GHz, post-sleep " << best_sleep
                  << " GHz vs gate " << opt.thermal_gate_ghz << " -> "
                  << (ok ? "PASS" : "FAIL (let the machine cool, check power source / Low Power Mode)") << "\n";
        return ok ? 0 : 1;
    }
    if (opt.cmd == "coreprobe") {
#ifdef __APPLE__
        pthread_set_qos_class_self_np(QOS_CLASS_USER_INTERACTIVE, 0);
#endif
        std::cout << anchor::probe_json(anchor::core_probe()) << "\n";
        return 0;
    }
    if (opt.cmd == "selftest-sha") {
        std::cout << anchor::sha256_file(opt.manifest) << "\n";
        return 0;
    }
    anchor::die("unknown command " + opt.cmd);
} catch (const anchor::DieError& e) {
    return e.code;
}
