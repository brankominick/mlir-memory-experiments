// sha256.h - SHA-256 (FIPS 180-4) for anchor-bench.
//
// The driver hashes each kernel dylib before dlopen and compares it with the manifest, hashes its
// own executable for the run header, and hashes the input buffers before and after a run.
// `anchor-bench selftest-sha FILE` prints sha256_file(FILE), so the implementation can be checked
// against `shasum -a 256`.

#pragma once

#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <string>

namespace anchor {

class Sha256 {
public:
    Sha256() = default;

    void update(const uint8_t* data, size_t n) {
        bytes_ += n;
        while (n > 0) {
            size_t take = 64 - fill_;
            if (take > n) take = n;
            for (size_t i = 0; i < take; ++i) block_[fill_ + i] = data[i];
            fill_ += take;
            data += take;
            n -= take;
            if (fill_ == 64) {
                compress(h_, block_);
                fill_ = 0;
            }
        }
    }

    // Digest of everything passed to update() so far, as 64 lowercase hex digits. Pads a copy of
    // the state, so it can be called more than once and update() may continue afterwards.
    std::string hex() const {
        uint32_t h[8];
        for (int i = 0; i < 8; ++i) h[i] = h_[i];
        uint8_t block[64];
        for (size_t i = 0; i < fill_; ++i) block[i] = block_[i];
        size_t fill = fill_;
        block[fill++] = 0x80;
        if (fill > 56) {
            while (fill < 64) block[fill++] = 0;
            compress(h, block);
            fill = 0;
        }
        while (fill < 56) block[fill++] = 0;
        const uint64_t bits = bytes_ * 8;
        for (int i = 0; i < 8; ++i) block[56 + i] = static_cast<uint8_t>(bits >> (56 - 8 * i));
        compress(h, block);
        static const char digits[] = "0123456789abcdef";
        std::string out(64, '0');
        for (int i = 0; i < 8; ++i)
            for (int j = 0; j < 8; ++j) out[i * 8 + j] = digits[(h[i] >> (28 - 4 * j)) & 0xf];
        return out;
    }

private:
    static uint32_t rotr(uint32_t x, int n) { return (x >> n) | (x << (32 - n)); }

    static void compress(uint32_t h[8], const uint8_t block[64]) {
        static const uint32_t k[64] = {
            0x428a2f98, 0x71374491, 0xb5c0fbcf, 0xe9b5dba5, 0x3956c25b, 0x59f111f1, 0x923f82a4, 0xab1c5ed5,
            0xd807aa98, 0x12835b01, 0x243185be, 0x550c7dc3, 0x72be5d74, 0x80deb1fe, 0x9bdc06a7, 0xc19bf174,
            0xe49b69c1, 0xefbe4786, 0x0fc19dc6, 0x240ca1cc, 0x2de92c6f, 0x4a7484aa, 0x5cb0a9dc, 0x76f988da,
            0x983e5152, 0xa831c66d, 0xb00327c8, 0xbf597fc7, 0xc6e00bf3, 0xd5a79147, 0x06ca6351, 0x14292967,
            0x27b70a85, 0x2e1b2138, 0x4d2c6dfc, 0x53380d13, 0x650a7354, 0x766a0abb, 0x81c2c92e, 0x92722c85,
            0xa2bfe8a1, 0xa81a664b, 0xc24b8b70, 0xc76c51a3, 0xd192e819, 0xd6990624, 0xf40e3585, 0x106aa070,
            0x19a4c116, 0x1e376c08, 0x2748774c, 0x34b0bcb5, 0x391c0cb3, 0x4ed8aa4a, 0x5b9cca4f, 0x682e6ff3,
            0x748f82ee, 0x78a5636f, 0x84c87814, 0x8cc70208, 0x90befffa, 0xa4506ceb, 0xbef9a3f7, 0xc67178f2};
        uint32_t w[64];
        for (int i = 0; i < 16; ++i)
            w[i] = (uint32_t(block[4 * i]) << 24) | (uint32_t(block[4 * i + 1]) << 16) |
                   (uint32_t(block[4 * i + 2]) << 8) | uint32_t(block[4 * i + 3]);
        for (int i = 16; i < 64; ++i) {
            uint32_t s0 = rotr(w[i - 15], 7) ^ rotr(w[i - 15], 18) ^ (w[i - 15] >> 3);
            uint32_t s1 = rotr(w[i - 2], 17) ^ rotr(w[i - 2], 19) ^ (w[i - 2] >> 10);
            w[i] = w[i - 16] + s0 + w[i - 7] + s1;
        }
        uint32_t a = h[0], b = h[1], c = h[2], d = h[3], e = h[4], f = h[5], g = h[6], hh = h[7];
        for (int i = 0; i < 64; ++i) {
            uint32_t s1 = rotr(e, 6) ^ rotr(e, 11) ^ rotr(e, 25);
            uint32_t ch = (e & f) ^ (~e & g);
            uint32_t t1 = hh + s1 + ch + k[i] + w[i];
            uint32_t s0 = rotr(a, 2) ^ rotr(a, 13) ^ rotr(a, 22);
            uint32_t maj = (a & b) ^ (a & c) ^ (b & c);
            uint32_t t2 = s0 + maj;
            hh = g; g = f; f = e; e = d + t1;
            d = c; c = b; b = a; a = t1 + t2;
        }
        h[0] += a; h[1] += b; h[2] += c; h[3] += d; h[4] += e; h[5] += f; h[6] += g; h[7] += hh;
    }

    uint32_t h_[8] = {0x6a09e667, 0xbb67ae85, 0x3c6ef372, 0xa54ff53a,
                      0x510e527f, 0x9b05688c, 0x1f83d9ab, 0x5be0cd19};
    uint8_t  block_[64] = {};
    size_t   fill_ = 0;
    uint64_t bytes_ = 0;
};

// Hex digest of a file's contents, or "" if it cannot be opened or read.
inline std::string sha256_file(const std::string& path) {
    if (path.empty()) return "";
    std::FILE* f = std::fopen(path.c_str(), "rb");
    if (!f) return "";
    Sha256 h;
    uint8_t buf[1 << 16];
    size_t n;
    while ((n = std::fread(buf, 1, sizeof buf, f)) > 0) h.update(buf, n);
    const bool failed = std::ferror(f) != 0;
    std::fclose(f);
    return failed ? "" : h.hex();
}

}  // namespace anchor
