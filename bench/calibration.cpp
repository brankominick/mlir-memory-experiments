// calibration.cpp - the memory-access loops `anchor-bench stride` and the core probe time.
//
// They sit in their own translation unit so the driver cannot inline them into its timing code:
// the loop that runs is the loop written here. An empty asm statement that clobbers memory ends
// each pass, so the compiler can neither drop a pass whose stores a later pass overwrites nor
// compute one pass and reuse it. Within a pass it may still vectorize, as it would for any
// contiguous loop.

#include <cstddef>
#include <cstdint>

namespace anchor {

namespace {
inline void end_of_pass(const void* p) { asm volatile("" : : "r"(p) : "memory"); }
}  // namespace

// Reads every one of the n words once per pass, column by column: words start, start + stride,
// start + 2 * stride, ..., for start = 0 .. stride - 1. stride_words = 1 is a sequential scan.
// Returns the sum so the loads stay live.
uint64_t column_scan_load(const uint32_t* buf, size_t n, size_t stride_words, size_t passes) {
    uint64_t sum = 0;
    for (size_t p = 0; p < passes; ++p) {
        for (size_t start = 0; start < stride_words; ++start)
            for (size_t i = start; i < n; i += stride_words) sum += buf[i];
        end_of_pass(buf);
    }
    return sum;
}

// The same access order as column_scan_load, storing instead of loading.
void column_scan_store(uint32_t* buf, size_t n, size_t stride_words, size_t passes) {
    for (size_t p = 0; p < passes; ++p) {
        for (size_t start = 0; start < stride_words; ++start)
            for (size_t i = start; i < n; i += stride_words) buf[i] = static_cast<uint32_t>(i + p);
        end_of_pass(buf);
    }
}

// Follows next[] for `steps` dependent loads, starting at word index `start`. Each load's
// address depends on the previous load, so the time per step is the load latency.
uint64_t chase(const uint64_t* next, uint64_t start, size_t steps) {
    uint64_t p = start;
    for (size_t s = 0; s < steps; ++s) p = next[p];
    return p;
}

}  // namespace anchor
