# Bench Provenance

`anchor-bench` (`bench/driver.cpp`, `bench/calibration.cpp`, `bench/reference.h`, `bench/sha256.h`)
loads compiled MLIR kernel dylibs, checks bit-exact correctness against `reference.h`, and times
them using hardware counters from the pinned `deps/hw-counters` submodule (`hw_counters::hw_counters`).

## Structural Separation

- **No MLIR / `mlir-memattr` linkage:** `anchor-bench` includes only `mlir/ExecutionEngine/CRunnerUtils.h`
  for the `StridedMemRefType<float, 2>` ABI struct layout. It links nothing from LLVM/MLIR or
  `mlir-memattr`, preserving strict structural separation between prediction and measurement.
- **Counter layer provenance:** Replaces earlier vendored copies (`CHANGES.diff`) with the standalone
  [`hw-counters`](../deps/hw-counters) submodule, whose commit SHA is recorded in every run
  `MANIFEST.json` alongside `anchor-bench`'s own binary SHA-256.
- **Correctness reference:** `reference.h` computes exact integer-domain `f32` outputs (inputs drawn
  from `{-2, -1, 0, 1, 2}` so every intermediate sum is exactly representable in IEEE-754 `f32`).
- **Dylib integrity:** `sha256.h` verifies every dylib's SHA-256 before `dlopen`, tested against
  Python `hashlib` via `anchor-bench selftest-sha` (`anchoring/harness/tests/test_bench.py`).
