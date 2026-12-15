// reference.h - kernel families and their plain C++ reference implementations.
//
// A family is the computation a kernel performs, independent of how a pipeline transformed it.
// Every variant of a family must produce the reference's result bit for bit before the driver
// times it.
//
// Why bit-exact comparison is sound: the driver fills every argument with small integers in
// {-2, ..., 2} stored as f32. Each family's results and intermediate values are integers whose
// magnitude is at most exact_bound(). Below 2^24 every such integer is exactly representable in
// f32, so every addition and multiplication is exact and the result does not depend on the
// order of operations, on loop transformations, or on fused multiply-add. The driver refuses a
// variant whose bound reaches 2^24. The reference still applies the operations in the IR's
// order, because a single exact operation can still yield -0.0f (for example (+0) * (-2)), and
// the comparison is bitwise.
//
// Argument order and roles match the kernels' function arguments. `dps_out` is the argument the
// kernel writes (its `outs` operand); the driver restores it from a pristine copy before every
// call, because matmul accumulates into it.

#pragma once

#include <cstdint>
#include <cstring>
#include <string>
#include <vector>

namespace anchor {

struct Shape {
    int64_t r = 0, c = 0;
    int64_t n() const { return r * c; }
};

struct Family {
    const char* name;
    int nargs;
    int dps_out;
    const char* what;
};

inline const Family* family(const std::string& name) {
    static const Family table[] = {
        {"matmul_plain", 3, 2,
         "C[m][n] = C0[m][n] + sum_k A[m][k] * B[k][n]; args A:MxK, B:KxN, C:MxN (k ascending)"},
        {"matmul_t", 3, 2,
         "C[m][n] = C0[m][n] + sum_k At[k][m] * B[k][n]; args At:KxM, B:KxN, C:MxN (k ascending)"},
        {"transpose_add", 3, 2,
         "C[i][j] = A[j][i] + B[i][j]; args A:CxR, B:RxC, C:RxC (C0 not read)"},
        {"chain", 4, 3,
         "D[i][j] = (A[j][i] + B[i][j]) * C[i][j]; args A:CxR, B:RxC, C:RxC, D:RxC (D0 not read)"},
    };
    for (const Family& f : table)
        if (name == f.name) return &f;
    return nullptr;
}

inline std::string shape_str(const Shape& s) { return std::to_string(s.r) + "x" + std::to_string(s.c); }

// "" if the shapes fit the family, otherwise what is wrong.
inline std::string check_shapes(const std::string& fam, const std::vector<Shape>& s) {
    const Family* f = family(fam);
    if (!f) return "unknown family " + fam;
    if (static_cast<int>(s.size()) != f->nargs) return "family " + fam + " takes " + std::to_string(f->nargs) + " args";
    for (const Shape& x : s)
        if (x.r <= 0 || x.c <= 0) return "non-positive dimension in " + shape_str(x);
    auto bad = [&](const char* rule) {
        std::string m = fam + " shapes violate " + rule + ":";
        for (const Shape& x : s) m += " " + shape_str(x);
        return m;
    };
    if (fam == "matmul_plain") {
        // A:MxK, B:KxN, C:MxN
        if (s[0].c != s[1].r || s[2].r != s[0].r || s[2].c != s[1].c) return bad("A:MxK B:KxN C:MxN");
    } else if (fam == "matmul_t") {
        // At:KxM, B:KxN, C:MxN
        if (s[0].r != s[1].r || s[2].r != s[0].c || s[2].c != s[1].c) return bad("At:KxM B:KxN C:MxN");
    } else {
        // A:CxR, then RxC for every other argument
        for (size_t i = 1; i < s.size(); ++i)
            if (s[i].r != s[0].c || s[i].c != s[0].r) return bad("A:CxR, others RxC");
    }
    return "";
}

// Largest magnitude any result or intermediate value can reach, for inputs in {-2, ..., 2}.
// Shapes must already pass check_shapes.
inline int64_t exact_bound(const std::string& fam, const std::vector<Shape>& s) {
    if (fam == "matmul_plain") return 2 + 4 * s[0].c;   // |C0| + K * |a * b|
    if (fam == "matmul_t") return 2 + 4 * s[0].r;       // K is At's row count
    if (fam == "transpose_add") return 4;               // |a + b|
    if (fam == "chain") return 8;           // |(a + b) * c|
    return INT64_MAX;
}

// Writes the family's expected result (the dps_out argument after one call) into `out`,
// row-major. `args` holds the inputs as the kernel receives them, dps_out included.
inline void reference(const std::string& fam, const std::vector<const float*>& args,
                      const std::vector<Shape>& s, std::vector<float>& out) {
    const Family* f = family(fam);
    const Shape& o = s[f->dps_out];
    out.assign(args[f->dps_out], args[f->dps_out] + o.n());
    if (fam == "matmul_plain" || fam == "matmul_t") {
        const bool t = fam == "matmul_t";
        const int64_t M = o.r, N = o.c, K = t ? s[0].r : s[0].c;
        const float* a = args[0];
        const float* b = args[1];
        for (int64_t m = 0; m < M; ++m)
            for (int64_t n = 0; n < N; ++n) {
                float acc = out[m * N + n];
                for (int64_t k = 0; k < K; ++k) {
                    const float av = t ? a[k * M + m] : a[m * K + k];
                    acc = acc + av * b[k * N + n];
                }
                out[m * N + n] = acc;
            }
    } else if (fam == "transpose_add" || fam == "chain") {
        const int64_t R = o.r, C = o.c;
        const float* a = args[0];
        const float* b = args[1];
        const float* c = fam == "chain" ? args[2] : nullptr;
        for (int64_t i = 0; i < R; ++i)
            for (int64_t j = 0; j < C; ++j) {
                float v = a[j * R + i] + b[i * C + j];
                if (c) v = v * c[i * C + j];
                out[i * C + j] = v;
            }
    }
}

}  // namespace anchor
