# mlir-memory-experiments

Pre-registered compiler per-pass memory-attribution and hardware anchoring experiments built on [`mlir-memattr`](deps/mlir-memattr) and [`hw-counters`](deps/hw-counters).

## Repository Layout

- `deps/mlir-memattr` (git submodule): MLIR static contiguity instrument (`prediction-opt`), per-pass attribution observer (`attrib-opt`), outcome pipeline specification (`pipeline/options.yaml`), and instrument validation suite.
- `deps/hw-counters` (git submodule): C++17 hardware performance counter library (`MacosKpcBackend`, `PapiBackend`, `NullBackend`, `Timer`).
- `bench/`: `anchor-bench` C++17 driver linking `hw_counters::hw_counters` (and including only `CRunnerUtils.h` for the MLIR C-wrapper memref descriptor ABI—linking nothing from MLIR or `mlir-memattr`). Verifies bit-exact `f32` outputs (`reference.h`) and dylib SHA-256 digests (`sha256.h`) before timing.
- `attribution/`: Per-pass attribution experiment (`corpus.json`, kernels, pipelines, Transform library, `registration/REGISTRATION.md`, and V1–V7 verification + scoring harness).
- `anchoring/`: Hardware anchoring experiment (`corpus.json`, `config/`, parameterized kernel templates, pipelines, Transform library, unified `registration/REGISTRATION.md`, build/prepare harness `measure.py`, calibration analyzer `calibrate.py`, canonical R1–R7 checks `r_checks.py`, and scoring/reporting pipeline `score.py` / `report.py`).
- `toolpaths.py`: Layered path, LLVM-pin (`4434dabb69916856b824f68a64b029c67175e532`), and 3-repo git provenance resolver.
- `reproduce.sh`: One-command non-sudo build, test, and static verification script.
- `LIMITATIONS.md`: External validity and experimental scope

## Prerequisites

1. **Pinned LLVM/MLIR (`llvmorg-22.1.0`, commit `4434dabb69916856b824f68a64b029c67175e532`)** built with assertions enabled:
   ```bash
   git clone https://github.com/llvm/llvm-project.git
   git -C llvm-project checkout 4434dabb69916856b824f68a64b029c67175e532
   cmake -G Ninja -S llvm-project/llvm -B llvm-project/build \
     -DLLVM_ENABLE_PROJECTS=mlir \
     -DLLVM_TARGETS_TO_BUILD=host \
     -DCMAKE_BUILD_TYPE=Release \
     -DLLVM_ENABLE_ASSERTIONS=ON
   ninja -C llvm-project/build mlir-opt mlir-translate opt llc FileCheck
   ```
2. **Environment variables** (optional if using default `$HOME/dev/llvm-project`):
   - `LLVM_SRC_DIR` (default: `$HOME/dev/llvm-project`)
   - `LLVM_BUILD` (default: `$HOME/dev/llvm-project/build`)
   - `INSTRUMENT_BUILD` (default: `<repo>/deps/mlir-memattr/build`)
   - `BENCH_BUILD` (default: `<repo>/bench/build`)
   - `ANCHOR_CLANG` (default: resolved via `xcrun --find clang`)
3. **Python 3.11+**, CMake ≥ 3.21, Ninja, and Xcode toolchain (on macOS for linking kernel `.dylib`s and `kperf` hardware measurement).

## Quick Verification (No `sudo` Required)

From a fresh recursive clone:

```bash
git clone --recurse-submodules https://github.com/brankominick/mlir-memory-experiments.git
cd mlir-memory-experiments

# Create Python environment (installs PyYAML==6.0.2 and deps/mlir-memattr's `pipeline` package)
python3 -m venv .venv
.venv/bin/pip install -r requirements.txt

# Build all C++ tools, run CTest/lit/unittest suites, and verify per-pass attribution & anchoring static deltas:
./reproduce.sh --verify
```

## Full Hardware Calibration & Registered Measurement (macOS Apple Silicon, Requires `sudo`)

Hardware PMU counters on macOS (`kperf.framework`) require root privileges. Run from a **foreground terminal**, on **AC power**, with **Low Power Mode off** and the machine cool/idle:

```bash
# 1. Verify registration gate and build all variants + B1-B7 checks (no sudo; requires clean git trees)
.venv/bin/python -m anchoring.harness.measure gate
.venv/bin/python -m anchoring.harness.measure prepare

# Note the generated <TS>-prepared directory printed by `prepare`:
# 2. Run calibration (gatetest, stride, 24 A/A manifests covering all 12 sizes, diagnostics, 3 fault controls)
sudo bash anchoring/results/<TS>-prepared/calibrate.sh

# 3. Validate calibration (R1-R7, 2nd/1st slot ratio within [0.985, 1.015], A/A CIs, fault controls)
#    and freeze deltas.json before measuring:
.venv/bin/python -m anchoring.harness.calibrate \
  --calibration anchoring/results/<TS>-calibration \
  --prepared anchoring/results/<TS>-prepared

# 4. Let the machine cool, then run the registered measurement:
sudo bash anchoring/results/<TS>-prepared/measure.sh

# 5. Enforce R1-R7 and generate strict, no-band, and sensitivity reports:
.venv/bin/python -m anchoring.harness.score \
  --measured anchoring/results/<TS>-measured \
  --deltas anchoring/results/<TS>-calibration/deltas.json \
  --prepared anchoring/results/<TS>-prepared
```

## Pre-Registration Integrity

Verify locked SHA-256 digests once pre-registrations are finalized:

```bash
(cd attribution/registration && shasum -a 256 -c <<< "bf2a5c22f89f4e342b3741e18323c14d1bf38ae14ab8e97d4b54914ec76fd113  REGISTRATION.md")
(cd anchoring/registration && shasum -a 256 -c <<< "38e2fdac3eefc944b1b34f6ae62524f5152020861928bf0c10e7dae49307bd06  REGISTRATION.md")
```

## Authorship & Tooling Disclosure

This research stack (`hw-counters`, `mlir-memattr`, `mlir-memory-experiments`) was conceived, designed, implemented, executed on hardware, and verified by Brian Kominick while enrolled in an M.S. program at West Chester University. Large language model (LLM) coding assistants were used during development to assist with implementation and debugging, terminology and code refactoring, lit/unit test validation, documentation review, and peer-review-style critique. All research questions, architecture, experimental designs, pre-registration decisions, hardware runs, interpretations, and conclusions remain the author's own work and responsibility.