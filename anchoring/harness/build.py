"""Build every executable variant, check the builds, and write anchor-bench's manifests.

A variant is (kernel, pipeline, boundary) at a size. Its IR is stock mlir-opt running the
pipeline's top-level passes up to the boundary (the prefix), then config/completion.json's three
stages, each a separate mlir-opt run, then mlir-translate. Each LLVM pipeline (config/
llvm-pipelines.json) then runs opt, llc, and the toolchain clang to link a dylib.

    <prepared>/
      inputs/...                         as in static.py, plus the attribution kernels (B3)
      variants/<size>/<variant>/prefix.mlir, stage-a.mlir, stage-b.mlir, stage-c.mlir, kernel.ll, *.stderr
      variants/<size>/<variant>/<llvm pipeline>/opt.ll, kernel.o, kernel.dylib, *.stderr, variant.json
      traces/<kernel>.<pipeline>.<size>.txt   stock mlir-opt, full pipeline, IR before and after every pass
      roundtrip/<kernel>.{template,attribution}.mlir   B3
      manifests/<manifest>-<size>-<llvm pipeline>.txt  anchor-bench manifests (also aa-*: calibration A/A)
      aa/<size>/<llvm pipeline>/{a,b}/kernel.dylib     two copies of the A/A variant's dylib
      checks/<manifest>-<size>-<llvm pipeline>/        anchor-bench check output (header.json, stdout.txt)
      build-checks.json                  B1-B6, each PASS or FAIL with its failures
      dylibs.SHA256SUMS                  every dylib a manifest names (shasum -c format)

Build checks:
  B1  every invocation exited 0; stage A's bufferization is the static run's probe pipeline
  B2  stage A's function takes the kernel's arguments as identity-layout memrefs and returns nothing
      or one fresh buffer of the output's shape (the manifest then says ret=RxC); stage B clones
      nothing; kernel.ll defines the C wrapper the manifest names, one pointer per argument and result
  B3  each template at its attribution size round-trips to the same IR as the attribution kernel
  B4  anchor-bench check is bit-exact for every variant of every manifest
  B5  the identities the corpus states (identical_to, telescopes_into) hold as byte-identical dylibs
  B6  every prefix's output equals stock mlir-opt's IR at that boundary in the full pipeline
  B7  within each manifest, every variant's symbol resolves (dladdr) into its own dylib file, so no
      two variants share an image
"""

from __future__ import annotations

from concurrent.futures import ThreadPoolExecutor
import ctypes
import json
import os
from pathlib import Path
import re

from . import inputs, rundir, static

# The argument each family writes (reference.h dps_out). anchor-bench check verifies it (B4).
FAMILY_OUT = {"matmul_plain": 2, "matmul_t": 2, "transpose_add": 2, "chain": 3}
# A/A calibration covers all 12 sizes across k1_matmul_transposed, k2_transpose_add, and
# k3_elemwise_chain so every scored size has a directly measured placement-bias band.
AA_VARIANT = "matmul_plain.baseline.end"
AA_VARIANTS = {
    "k1_matmul_transposed": "matmul_plain.baseline.end",
    "k2_transpose_add": "k2_transpose_add.fold-fuse.before-linalg-fold-into-elementwise",
    "k3_elemwise_chain": "k3_elemwise_chain.fold-fuse.before-linalg-fuse-elementwise-ops",
}
SEED = 20261004
TRACE_FLAGS = ("-mlir-disable-threading", "-mlir-print-ir-before-all", "-mlir-print-ir-after-all",
               "-mlir-print-ir-module-scope")
WORKERS = 8
# The linker's default install name is the output path, which would make two builds of identical code
# differ byte for byte (B5). Every dylib gets this one; B7 checks each still loads as its own image.
INSTALL_NAME = "@rpath/kernel.dylib"

_DUMP = re.compile(r"// -----// IR Dump (?P<when>Before|After) (?P<name>\S+)(?P<failed> Failed)? "
                   r"\((?P<argument>[^()]*)\) \('(?P<op>[^']+)' operation(?:: @\S+)?\) //----- //")
_SHAPE = re.compile(r"(tensor|memref)<(\d+)x(\d+)xf32>")


class BuildError(ValueError):
    pass


def sdk_for(clang_path: Path) -> Path:
    """The macOS SDK of the Xcode whose toolchain clang toolpaths resolved."""
    parents = clang_path.parents
    if len(parents) < 5 or parents[4].name != "Developer" or parents[3].name != "Toolchains":
        raise BuildError(f"clang {clang_path} is not inside an Xcode Developer/Toolchains directory")
    sdk = parents[4] / "Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk"
    if not (sdk / "SDKSettings.json").is_file():
        raise BuildError(f"no macOS SDK at {sdk}")
    return sdk.resolve()


def variant_dir(label: str, vid: str) -> str:
    return f"variants/{label}/{vid}"


def manifest_file(name: str, label: str, lp: str) -> str:
    return f"manifests/{name}-{label}-{lp}.txt"


def check_dir(name: str, label: str, lp: str) -> str:
    return f"checks/{name}-{label}-{lp}"


def pipeline_arg(passes: list[str]) -> str:
    return f"--pass-pipeline=builtin.module({','.join(passes)})"


# IR helpers


def parse_dumps(text: str) -> list[dict]:
    dumps, cur = [], None
    for line in text.splitlines():
        if line.startswith("// -----// IR Dump "):
            m = _DUMP.fullmatch(line)
            if not m:
                raise BuildError(f"unrecognised IR dump header {line!r}")
            cur = {"when": m["when"], "argument": m["argument"], "failed": bool(m["failed"]), "lines": []}
            dumps.append(cur)
        elif cur is not None:
            cur["lines"].append(line)
        elif line.strip():
            raise BuildError(f"output before the first IR dump: {line!r}")
    for d in dumps:
        d["module"] = normalize("\n".join(d.pop("lines")))
    return dumps


def normalize(text: str) -> str:
    return "\n".join(l.rstrip() for l in text.strip("\n").splitlines()) + "\n"


def state_after(dumps: list[dict], passes: list[str], k: int) -> str:
    """The module after the first k top-level passes, from a full-pipeline trace."""
    if len(dumps) != 2 * len(passes):
        raise BuildError(f"{len(dumps)} dumps for {len(passes)} passes")
    for i, p in enumerate(passes):
        arg = re.split(r"[{(]", p, maxsplit=1)[0]
        for d, when in ((dumps[2 * i], "Before"), (dumps[2 * i + 1], "After")):
            if d["when"] != when or d["argument"] != arg or d["failed"]:
                raise BuildError(f"dump {2 * i + (when == 'After')}: {d['when']} {d['argument']}"
                                 f"{' Failed' if d['failed'] else ''}, expected {when} {arg}")
    return dumps[0]["module"] if k == 0 else dumps[2 * k - 1]["module"]


def signature(text: str, func: str) -> tuple[list[tuple[str, int, int]], list[tuple[str, int, int]], str]:
    """(argument types, result types, raw line) of func.func @func, from mlir-opt's printing."""
    lines = [l for l in text.splitlines() if "func.func" in l and f"@{func}(" in l]
    if len(lines) != 1:
        raise BuildError(f"{len(lines)} definitions of @{func}")
    line = lines[0]
    start = line.index(f"@{func}(") + len(func) + 2
    depth, i = 1, start
    while depth:
        depth += {"(": 1, ")": -1}.get(line[i], 0)
        i += 1
    args, rest = line[start:i - 1], line[i:]
    results = rest.split("{")[0].split("attributes")[0]
    shapes = lambda s: [(m[1], int(m[2]), int(m[3])) for m in _SHAPE.finditer(s)]
    return shapes(args), shapes(results) if "->" in results else [], line


# One variant


def build_variant(prep: Path, tools: dict, sdk: Path, *, endpoint: inputs.Endpoint, kernel: inputs.Kernel,
                  label: str, rendered: str, spec: str, stages: dict, llvm_pipelines: dict) -> dict:
    vid = endpoint.variant_id()
    vd = variant_dir(label, vid)
    (prep / vd).mkdir(parents=True)
    passes = inputs.module_passes(rendered)
    k = inputs.prefix_length(passes, spec, endpoint.boundary)
    stage_a = [spec if p == inputs.BUFFERIZE else p for p in stages["stage_a_bufferize"]]
    mlir_opt = str(tools["mlir-opt"].path)
    steps = [
        ("prefix", [mlir_opt, static.kernel_file(endpoint.kernel, label), pipeline_arg(passes[:k]),
                    "-o", f"{vd}/prefix.mlir"]),
        ("stage-a", [mlir_opt, f"{vd}/prefix.mlir", pipeline_arg(stage_a), "-o", f"{vd}/stage-a.mlir"]),
        ("stage-b", [mlir_opt, f"{vd}/stage-a.mlir", pipeline_arg(stages["stage_b_dealloc"]),
                     "-o", f"{vd}/stage-b.mlir"]),
        ("stage-c", [mlir_opt, f"{vd}/stage-b.mlir", pipeline_arg(stages["stage_c_lower"]),
                     "-o", f"{vd}/stage-c.mlir"]),
        ("translate", [str(tools["mlir-translate"].path), "--mlir-to-llvmir", f"{vd}/stage-c.mlir",
                       "-o", f"{vd}/kernel.ll"]),
    ]
    out = {"variant": vid, "size": label, "endpoint": {"kernel": endpoint.kernel, "pipeline": endpoint.pipeline_ref,
                                                         "boundary": endpoint.boundary},
           "prefix_passes": passes[:k], "invocations": {}, "llvm": {}, "files": {}}

    def run_steps(seq: list, where: str) -> bool:
        for name, argv in seq:
            proc = rundir.invoke(argv, prep)
            rundir.write(prep / where / f"{name}.stderr", proc.stderr)
            out["invocations"][f"{where}:{name}"] = {"argv": argv, "exit_code": proc.returncode}
            if proc.returncode != 0:
                out["error"] = f"{where}:{name} exited {proc.returncode}: {rundir.first_line(proc.stderr)}"
                return False
        return True

    if not run_steps(steps, vd):
        return out
    for f in ("prefix.mlir", "stage-a.mlir", "stage-b.mlir", "stage-c.mlir", "kernel.ll"):
        out["files"][f"{vd}/{f}"] = rundir.sha256_file(prep / vd / f)

    for lp, cfg in llvm_pipelines.items():
        ld = f"{vd}/{lp}"
        (prep / ld).mkdir()
        opt_argv = [str(tools["opt"].path), f"-passes={cfg['opt_passes']}", f"{vd}/kernel.ll", "-S", "-o", f"{ld}/opt.ll"]
        if "remarks_filter" in cfg:
            opt_argv += [f"-pass-remarks-output={ld}/remarks.yaml", f"-pass-remarks-filter={cfg['remarks_filter']}"]
        seq = [("opt", opt_argv),
               ("llc", [str(tools["llc"].path), *cfg["llc_flags"], "-filetype=obj", f"{ld}/opt.ll", "-o", f"{ld}/kernel.o"]),
               ("clang", [str(tools["clang"].path), "-shared", "-isysroot", str(sdk), f"-Wl,-install_name,{INSTALL_NAME}",
                          f"{ld}/kernel.o", "-o", f"{ld}/kernel.dylib"])]
        if not run_steps(seq, ld):
            return out
        out["llvm"][lp] = {"dylib": f"{ld}/kernel.dylib", "sha256": rundir.sha256_file(prep / ld / "kernel.dylib"),
                           "files": {f"{ld}/{f}": rundir.sha256_file(prep / ld / f) for f in ("opt.ll", "kernel.o")}}
    return out


def variant_json(v: dict, lp: str, llvm_pipelines: dict, layout: str, spec: str, signature_: dict) -> str:
    vd = variant_dir(v["size"], v["variant"])
    doc = {"schema": "anchoring.variant/v1", "variant": v["variant"], "size": v["size"], "endpoint": v["endpoint"],
           "layout": layout, "bufferize": spec, "prefix_passes": v["prefix_passes"],
           "llvm_pipeline": lp, "llvm_pipeline_config": llvm_pipelines[lp],
           "invocations": {k: x for k, x in v["invocations"].items()
                           if k.rsplit(":", 1)[0] in (vd, f"{vd}/{lp}")},
           "files": v["files"] | v["llvm"][lp]["files"], "dylib": v["llvm"][lp]["dylib"],
           "dylib_sha256": v["llvm"][lp]["sha256"], "signature": signature_}
    return json.dumps(doc, indent=2) + "\n"



# The whole build


def build(prep: Path, *, tools: dict, corpus: inputs.Corpus, kernels: dict, plans: list, staged: dict,
          spec: str, stages: dict, llvm_pipelines: dict, aa_manifest: str) -> dict:
    """Build into an existing prepared directory whose inputs are staged. Returns the build record:
    variants, manifests, checks."""
    sdk = sdk_for(tools["clang"].path)
    jobs = []
    for plan in plans:
        for size in plan.sizes:
            label = inputs.size_label(size)
            for e in plan.variants:
                jobs.append(dict(endpoint=e, kernel=kernels[e.kernel], label=label,
                                 rendered=staged["rendered"][e.pipeline.stem]))
    with ThreadPoolExecutor(WORKERS) as pool:
        built = list(pool.map(lambda j: build_variant(prep, tools, sdk, spec=spec, stages=stages,
                                                      llvm_pipelines=llvm_pipelines, **j), jobs))
    by_key = {(v["size"], v["variant"]): v for v in built}
    checks: dict[str, list[str]] = {f"B{i}": [] for i in range(1, 8)}

    # B1: exit codes, and the bufferization is the probe's.
    for v in built:
        if "error" in v:
            checks["B1"].append(f"{v['size']} {v['variant']}: {v['error']}")
    stage_a = [spec if p == inputs.BUFFERIZE else p for p in stages["stage_a_bufferize"]]
    if stage_a[0] != spec:
        checks["B1"].append("stage A does not start with the probe pipeline's bufferization")

    # B2: signatures.
    signatures = {}
    for v in built:
        if "error" in v:
            continue
        kern = kernels[v["endpoint"]["kernel"]]
        func = kern.symbol.removeprefix("_mlir_ciface_")
        vd = prep / variant_dir(v["size"], v["variant"])
        try:
            targs, tres, _ = signature((vd / "prefix.mlir").read_text(), func)
            margs, mres, line = signature((vd / "stage-a.mlir").read_text(), func)
            problems = []
            if [t for t, *_ in targs] != ["tensor"] * len(targs):
                problems.append("prefix arguments are not all tensors")
            if [(r, c) for _, r, c in targs] != [(r, c) for _, r, c in margs]:
                problems.append(f"stage A argument shapes {margs} differ from the kernel's {targs}")
            if not all(f"memref<{r}x{c}xf32>" in line for _, r, c in margs) or "strided" in line or "affine_map" in line:
                problems.append("stage A arguments are not identity-layout memrefs")
            out_arg = FAMILY_OUT.get(kern.family, -1)
            if mres and (len(mres) != 1 or not 0 <= out_arg < len(margs) or mres[0][1:] != margs[out_arg][1:]):
                problems.append(f"stage A returns {mres}; at most one buffer of the output's shape is allowed")
            if "bufferization.clone" in (vd / "stage-b.mlir").read_text():
                problems.append("stage B clones a buffer (completion.json, why_symbol_privatize)")
            ll = (vd / "kernel.ll").read_text()
            m = re.search(rf"define void @{re.escape(kern.symbol)}\(([^)]*)\)", ll)
            if not m or m[1].count("ptr") != len(margs) + len(mres):
                problems.append(f"kernel.ll: no C wrapper {kern.symbol} taking {len(margs) + len(mres)} pointers")
            if kern.family not in FAMILY_OUT or FAMILY_OUT[kern.family] >= len(margs):
                problems.append(f"family {kern.family}: no output argument among {len(margs)}")
            if problems:
                checks["B2"].append(f"{v['size']} {v['variant']}: " + "; ".join(problems))
            signatures[(v["size"], v["variant"])] = {
                "function": func, "symbol": kern.symbol, "family": kern.family,
                "args": [f"{r}x{c}" for _, r, c in margs], "ret": "none" if not mres else f"{mres[0][1]}x{mres[0][2]}",
                "out": FAMILY_OUT.get(kern.family, -1) if not mres else -1}
        except (BuildError, ValueError, OSError) as e:
            checks["B2"].append(f"{v['size']} {v['variant']}: {e}")

    # variant.json per LLVM pipeline.
    for v in built:
        sig = signatures.get((v["size"], v["variant"]))
        for lp in v["llvm"]:
            rundir.write(prep / variant_dir(v["size"], v["variant"]) / lp / "variant.json",
                         variant_json(v, lp, llvm_pipelines, inputs.LAYOUT, spec, sig))

    # B3: template at the attribution size == attribution kernel, after a stock round trip.
    mlir_opt = str(tools["mlir-opt"].path)
    roundtrip = {}
    for name in sorted({e.kernel for p in plans for e in p.variants}):
        kern = kernels[name]
        t_rel, attrib_rel = f"roundtrip/{name}.template.mlir", f"inputs/attribution-kernels/{kern.attribution_kernel.name}"
        rundir.write(prep / t_rel, inputs.instantiate(kern.template.read_text(), kern.attribution_size))
        if not (prep / attrib_rel).exists():
            rundir.copy(kern.attribution_kernel, prep / attrib_rel)
        outs = {}
        for which, src in (("template", t_rel), ("attribution", attrib_rel)):
            argv = [mlir_opt, src, "-o", f"roundtrip/{name}.{which}.out.mlir"]
            proc = rundir.invoke(argv, prep)
            outs[which] = {"argv": argv, "exit_code": proc.returncode,
                           "sha256": rundir.sha256_file(prep / f"roundtrip/{name}.{which}.out.mlir")}
        roundtrip[name] = outs
        if outs["template"]["exit_code"] or outs["attribution"]["exit_code"] or \
                outs["template"]["sha256"] != outs["attribution"]["sha256"]:
            checks["B3"].append(f"{name}: template at {kern.attribution_size} does not round-trip to "
                                f"{inputs.rel(kern.attribution_kernel)}")

    # B6: prefixes against a traced full run.
    traces = {}
    for (kname, pstem), endpoints in _group_endpoints(plans).items():
        rendered = staged["rendered"][pstem]
        passes = inputs.module_passes(rendered)
        for size in kernels[kname].sizes:
            label = inputs.size_label(size)
            t_rel = f"traces/{kname}.{pstem}.{label}.txt"
            argv = [mlir_opt, static.kernel_file(kname, label), f"--pass-pipeline={rendered}", *TRACE_FLAGS,
                    "-o", "/dev/null"]
            proc = rundir.invoke(argv, prep)
            rundir.write(prep / t_rel, proc.stderr)
            traces[t_rel] = {"argv": argv, "exit_code": proc.returncode}
            try:
                if proc.returncode:
                    raise BuildError(f"exit {proc.returncode}")
                dumps = parse_dumps(proc.stderr.decode())
                for e in endpoints:
                    v = by_key.get((label, e.variant_id()))
                    if not v or "error" in v:
                        continue
                    want = state_after(dumps, passes, inputs.prefix_length(passes, spec, e.boundary))
                    got = normalize((prep / variant_dir(label, e.variant_id()) / "prefix.mlir").read_text())
                    if got != want:
                        checks["B6"].append(f"{label} {e.variant_id()}: prefix output differs from {t_rel}")
            except BuildError as err:
                checks["B6"].append(f"{t_rel}: {err}")

    # B5: stated identities.
    spans = {s.id: s for s in corpus.spans}
    for s in corpus.spans:
        pairs = []
        if s.identical_to:
            o = spans[s.identical_to]
            pairs += [(s.reference, o.reference), (s.measured, o.measured)]
        if s.telescopes_into:
            chain = [spans[x] for x in s.telescopes_into]
            pairs.append((s.reference, chain[0].reference))
            pairs += [(a.measured, b.reference) for a, b in zip(chain, chain[1:])]
            pairs.append((chain[-1].measured, s.measured))
        for a, b in pairs:
            for size in kernels[a.kernel].sizes:
                label = inputs.size_label(size)
                va, vb = by_key.get((label, a.variant_id())), by_key.get((label, b.variant_id()))
                for lp in llvm_pipelines:
                    ha = va and va["llvm"].get(lp, {}).get("sha256")
                    hb = vb and vb["llvm"].get(lp, {}).get("sha256")
                    if not ha or ha != hb:
                        checks["B5"].append(f"{s.id} {label} {lp}: {a.variant_id()} and {b.variant_id()} "
                                            f"are not byte-identical dylibs")

    # Manifests, the A/A copies, B4.
    manifests, sums = [], {}
    for plan in plans:
        for size in plan.sizes:
            label = inputs.size_label(size)
            for lp in llvm_pipelines:
                lines, ok = [], True
                for e in plan.variants:
                    v, sig = by_key.get((label, e.variant_id())), signatures.get((label, e.variant_id()))
                    if not v or lp not in v["llvm"] or not sig:
                        ok = False
                        continue
                    lines.append(_variant_line(e.variant_id(), v["llvm"][lp]["dylib"], v["llvm"][lp]["sha256"], sig))
                    sums[v["llvm"][lp]["dylib"]] = v["llvm"][lp]["sha256"]
                if ok:
                    manifests.append(_write_manifest(prep, plan.name, label, lp, lines))
    for plan in plans:
        aa_vid = AA_VARIANTS.get(plan.name)
        if not aa_vid:
            continue
        for size in plan.sizes:
            label = inputs.size_label(size)
            v, sig = by_key.get((label, aa_vid)), signatures.get((label, aa_vid))
            for lp in llvm_pipelines:
                if not v or lp not in v["llvm"] or not sig:
                    continue
                lines = []
                for copy in ("a", "b"):
                    dst = f"aa/{label}/{lp}/{copy}/kernel.dylib"
                    rundir.copy(prep / v["llvm"][lp]["dylib"], prep / dst)
                    sums[dst] = rundir.sha256_file(prep / dst)
                    lines.append(_variant_line(f"aa.{copy}", dst, sums[dst], sig))
                manifests.append(_write_manifest(prep, aa_manifest, label, lp, lines))
    rundir.write(prep / "dylibs.SHA256SUMS", "".join(f"{h}  {p}\n" for p, h in sorted(sums.items())))

    bench = str(tools["anchor-bench"].path)
    check_runs = {}
    for m in manifests:
        cd = check_dir(m["manifest"], m["size"], m["llvm_pipeline"])
        argv = [bench, "check", "--manifest", m["file"], "--out", cd]
        proc = rundir.invoke(argv, prep)
        (prep / cd).mkdir(parents=True, exist_ok=True)
        rundir.write(prep / cd / "stdout.txt", proc.stdout)
        rundir.write(prep / cd / "stderr.txt", proc.stderr)
        results = dict(l.split(": ", 1) for l in proc.stdout.decode().splitlines() if ": " in l)
        check_runs[cd] = {"argv": argv, "exit_code": proc.returncode, "results": results}
        bad = [vid for vid in m["variants"] if results.get(vid) != "bit-exact"]
        if proc.returncode or bad:
            checks["B4"].append(f"{m['file']}: exit {proc.returncode}, not bit-exact: {bad or rundir.first_line(proc.stderr)}")

    # B7: each variant's symbol comes from its own file.
    for m in manifests:
        lines = (prep / m["file"]).read_text().splitlines()
        seen = {}
        for line in (l for l in lines if l.startswith("variant ")):
            _, vid, dylib, _, symbol, *_ = line.split()
            path = (prep / dylib).resolve()
            try:
                where = image_of(path, symbol)
            except OSError as e:
                checks["B7"].append(f"{m['file']} {vid}: {e}")
                continue
            if where != path:
                checks["B7"].append(f"{m['file']} {vid}: {symbol} resolves into {where}, not {path}")
            if where in seen:
                checks["B7"].append(f"{m['file']}: {vid} and {seen[where]} share an image")
            seen[where] = vid

    return {"sdk": {"path": str(sdk), "version": json.loads((sdk / "SDKSettings.json").read_text()).get("Version")},
            "variants": {f"{v['size']}/{v['variant']}": {k: v[k] for k in ("endpoint", "prefix_passes", "invocations")}
                         | {"error": v.get("error"), "dylibs": {lp: x["sha256"] for lp, x in v["llvm"].items()}}
                         for v in built},
            "roundtrip": roundtrip, "traces": traces, "manifests": manifests, "checks_runs": check_runs,
            "checks": {k: {"verdict": "FAIL" if f else "PASS", "failures": f} for k, f in checks.items()}}


class _DlInfo(ctypes.Structure):
    _fields_ = [("dli_fname", ctypes.c_char_p), ("dli_fbase", ctypes.c_void_p),
                ("dli_sname", ctypes.c_char_p), ("dli_saddr", ctypes.c_void_p)]


def image_of(dylib: Path, symbol: str) -> Path:
    """dlopen the dylib as anchor-bench does (RTLD_NOW | RTLD_LOCAL) and return the file dladdr
    says the symbol lives in."""
    lib = ctypes.CDLL(str(dylib), mode=os.RTLD_NOW | os.RTLD_LOCAL)
    addr = ctypes.cast(getattr(lib, symbol), ctypes.c_void_p).value
    info = _DlInfo()
    libc = ctypes.CDLL(None)
    if not libc.dladdr(ctypes.c_void_p(addr), ctypes.byref(info)):
        raise OSError(f"dladdr failed for {symbol}")
    return Path(info.dli_fname.decode()).resolve()


def _group_endpoints(plans: list) -> dict:
    out: dict[tuple[str, str], list] = {}
    for p in plans:
        for e in p.variants:
            out.setdefault((e.kernel, e.pipeline.stem), []).append(e)
    return out


def _variant_line(vid: str, dylib: str, sha: str, sig: dict) -> str:
    return (f"variant {vid} {dylib} {sha} {sig['symbol']} ret={sig['ret']} out={sig['out']} "
            f"args={','.join(sig['args'])} family={sig['family']}")


def _write_manifest(prep: Path, name: str, label: str, lp: str, lines: list[str]) -> dict:
    rel = manifest_file(name, label, lp)
    text = (f"anchor-bench-manifest 1\n# {name} at {label}, LLVM pipeline {lp}; written by measure.py prepare\n"
            f"seed {SEED}\n" + "".join(l + "\n" for l in lines))
    rundir.write(prep / rel, text)
    return {"manifest": name, "size": label, "llvm_pipeline": lp, "file": rel,
            "sha256": rundir.sha256_file(prep / rel), "variants": [l.split()[1] for l in lines]}
