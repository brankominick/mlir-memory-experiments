#!/usr/bin/env bash
# Non-sudo build, test, and static verification entry point for mlir-memory-experiments.
#
# Usage:
#   ./reproduce.sh --verify [--allow-dirty]   Build all C++ targets, run all unit/lit/validation
#                                             tests, and verify attribution & anchoring static deltas.
#   ./reproduce.sh --prepare [--allow-dirty]  Run anchoring.harness.measure prepare (writes sudo
#                                             calibrate.sh & measure.sh under anchoring/results/).
set -euo pipefail

ROOT="$(cd "$(dirname "$0")" && pwd)"
LLVM_BUILD="${LLVM_BUILD:-$HOME/dev/llvm-project/build}"
LLVM_SRC_DIR="${LLVM_SRC_DIR:-$HOME/dev/llvm-project}"
INSTRUMENT_BUILD="${INSTRUMENT_BUILD:-$ROOT/deps/mlir-memattr/build}"
BENCH_BUILD="${BENCH_BUILD:-$ROOT/bench/build}"
PY="$ROOT/.venv/bin/python"

MODE=""
ALLOW_DIRTY=""
for arg in "$@"; do
    case "$arg" in
        --verify) MODE="verify" ;;
        --prepare) MODE="prepare" ;;
        --allow-dirty) ALLOW_DIRTY="--allow-dirty" ;;
        *) echo "usage: $0 --verify|--prepare [--allow-dirty]" >&2; exit 2 ;;
    esac
done
[ -n "$MODE" ] || { echo "usage: $0 --verify|--prepare [--allow-dirty]" >&2; exit 2; }
[ -x "$PY" ] || { echo "missing $PY (create .venv and run pip install -r requirements.txt)" >&2; exit 2; }

echo "== 1. Build & test hw-counters submodule"
cmake -G Ninja -S "$ROOT/deps/hw-counters" -B "$ROOT/deps/hw-counters/build" -DHW_COUNTERS_BUILD_TESTS=ON
ninja -C "$ROOT/deps/hw-counters/build"
ctest --test-dir "$ROOT/deps/hw-counters/build" -LE privileged --output-on-failure

echo "== 2. Build & test mlir-memattr submodule"
cmake -G Ninja -S "$ROOT/deps/mlir-memattr/src" -B "$INSTRUMENT_BUILD" \
    -DMLIR_DIR="$LLVM_BUILD/lib/cmake/mlir" \
    -DLLVM_DIR="$LLVM_BUILD/lib/cmake/llvm"
ninja -C "$INSTRUMENT_BUILD"
ninja -C "$INSTRUMENT_BUILD" check-instrument

echo "== 3. Build anchor-bench against pinned deps/hw-counters"
cmake -G Ninja -S "$ROOT/bench" -B "$BENCH_BUILD" \
    -DMLIR_INCLUDE_DIR="$LLVM_SRC_DIR/mlir/include"
ninja -C "$BENCH_BUILD"

echo "== 4. Verify toolpaths & LLVM pin"
cd "$ROOT"
"$PY" -m toolpaths

echo "== 5. Run Python unit tests across mlir-memattr, attribution, and anchoring"
(cd "$ROOT/deps/mlir-memattr" && "$PY" -m unittest discover -s pipeline/tests -t .)
(cd "$ROOT/deps/mlir-memattr" && "$PY" -m unittest discover -s validation/harness/tests -t .)
"$PY" -m unittest discover -s attribution/harness/tests -t .
"$PY" -m unittest discover -s anchoring/harness/tests -t .

echo "== 6. Verify attribution & anchoring registration SHA-256 digests"
sha256_check() {
    if command -v shasum >/dev/null 2>&1; then
        shasum -a 256 -c
    else
        sha256sum -c
    fi
}
(cd "$ROOT/attribution/registration" && sha256_check <<< "bf2a5c22f89f4e342b3741e18323c14d1bf38ae14ab8e97d4b54914ec76fd113  REGISTRATION.md")
(cd "$ROOT/anchoring/registration" && sha256_check <<< "38e2fdac3eefc944b1b34f6ae62524f5152020861928bf0c10e7dae49307bd06  REGISTRATION.md")

if [ "$MODE" = "verify" ]; then
    TMP_OUT="$(mktemp -d "${TMPDIR:-/tmp}/mlir-memexp-verify.XXXXXX")"
    trap 'chmod -R u+w "$TMP_OUT" 2>/dev/null || true; rm -rf "$TMP_OUT"' EXIT

    echo "== 7. Run mlir-memattr instrument validation batch (16 checks + 16 negative controls)"
    (cd "$ROOT/deps/mlir-memattr" && "$PY" -m validation.harness.run $ALLOW_DIRTY --results "$TMP_OUT/val")

    echo "== 8. Run per-pass attribution validation + registered combinations"
    "$PY" -m attribution.harness.run $ALLOW_DIRTY --results "$TMP_OUT/attrib"

    echo "== 9. Verify hardware anchoring gate & static signal-rule deltas"
    "$PY" -m anchoring.harness.measure gate
    "$PY" -m anchoring.harness.measure static $ALLOW_DIRTY --results "$TMP_OUT/static"

    echo "reproduce.sh --verify: ALL CHECKS PASSED"
else
    echo "== 7. Prepare hardware anchoring build (B1-B7) and generate calibrate.sh / measure.sh"
    "$PY" -m anchoring.harness.measure gate
    "$PY" -m anchoring.harness.measure prepare $ALLOW_DIRTY
fi
