#!/bin/bash
# Hardware anchoring calibration and negative controls.
# Written by `measure.py prepare`; this directory is sealed, so the script cannot drift from it.
#
# Run it yourself (it needs root for the hardware counters), from a foreground terminal, on AC power,
# with Low Power Mode off and nothing else running:
#     sudo bash anchoring/results/20261215T024214Z-prepared/calibrate.sh
# Output goes to 20261215T024214Z-calibration/ next to this directory; it must exist and be empty. Files written as root are
# handed back to you when the script exits.
set -u

die() { echo "calibrate: $*" >&2; exit 2; }
[ "$(id -u)" -eq 0 ] || die "run with sudo (hardware counters need root)"
[ -n "${SUDO_UID:-}" ] && [ -n "${SUDO_GID:-}" ] || die "run with sudo from your own account (SUDO_UID unset)"
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE" || die "cannot cd to $HERE"
BENCH=/Users/brian/dev/mlir-memory-experiments/bench/build/anchor-bench
BENCH_SHA256=e109500d2aa5ee3e576308ac86158d238ddb9f505958f00e557966d08cd12ffc
OUT=../20261215T024214Z-calibration

got=$(shasum -a 256 "$BENCH" | cut -d' ' -f1)
[ "$got" = "$BENCH_SHA256" ] || die "anchor-bench changed since prepare (sha256 $got, prepared $BENCH_SHA256)"
shasum -a 256 -c dylibs.SHA256SUMS --quiet || die "a dylib changed since prepare"
[ -d "$OUT" ] || die "$OUT does not exist"
[ -z "$(ls -A "$OUT")" ] || die "$OUT is not empty: use a fresh prepare"

LOCKDIR=/tmp/anchor-bench-run.lock
mkdir "$LOCKDIR" 2>/dev/null || die "another anchor-bench script is running ($LOCKDIR exists)"
cleanup() {
    rmdir "$LOCKDIR" 2>/dev/null || true
    chown -R "$SUDO_UID:$SUDO_GID" "$OUT"
}
trap cleanup EXIT
exec > >(tee -a "$OUT/calibrate.log") 2>&1
caffeinate -i -w $$ &
printf 'prepared\t%s\nmanifest_sha256\t%s\nstarted_utc\t%s\n' "$(basename "$HERE")" \
    "$(shasum -a 256 MANIFEST.json | cut -d' ' -f1)" "$(date -u +%Y%m%dT%H%M%SZ)" > "$OUT/PREPARED.tsv"
printf 'name\texit_code\tfinished_utc\targv\n' > "$OUT/runs.tsv"

step() {  # step NAME ARGV... : run, log the exit code, never stop
    local name=$1; shift
    echo "== $name: $*"
    "$@"
    local rc=$?
    printf '%s\t%s\t%s\t%s\n' "$name" "$rc" "$(date -u +%Y%m%dT%H%M%SZ)" "$*" >> "$OUT/runs.tsv"
    echo "== $name: exit $rc"
    return $rc
}

step coreprobe "$BENCH" coreprobe
step gatetest "$BENCH" gatetest --thermal-gate 3.70 --gate-ramp-ms 150 || die "gatetest failed: let the machine cool, check power and Low Power Mode, then rerun"
step stride "$BENCH" stride --out "$OUT"/stride --reps 3

# A/A across all 12 sizes (k1_matmul_transposed, k2_transpose_add, k3_elemwise_chain) x 2 LLVM
# pipelines: two byte-identical copies loaded as separate images under the registered procedure.
step aa-M64_N96_K128-primary "$BENCH" run --manifest manifests/aa-M64_N96_K128-primary.txt --out "$OUT"/aa-M64_N96_K128-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K128-secondary "$BENCH" run --manifest manifests/aa-M64_N96_K128-secondary.txt --out "$OUT"/aa-M64_N96_K128-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K1024-primary "$BENCH" run --manifest manifests/aa-M64_N96_K1024-primary.txt --out "$OUT"/aa-M64_N96_K1024-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K1024-secondary "$BENCH" run --manifest manifests/aa-M64_N96_K1024-secondary.txt --out "$OUT"/aa-M64_N96_K1024-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K8192-primary "$BENCH" run --manifest manifests/aa-M64_N96_K8192-primary.txt --out "$OUT"/aa-M64_N96_K8192-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K8192-secondary "$BENCH" run --manifest manifests/aa-M64_N96_K8192-secondary.txt --out "$OUT"/aa-M64_N96_K8192-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K65536-primary "$BENCH" run --manifest manifests/aa-M64_N96_K65536-primary.txt --out "$OUT"/aa-M64_N96_K65536-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-M64_N96_K65536-secondary "$BENCH" run --manifest manifests/aa-M64_N96_K65536-secondary.txt --out "$OUT"/aa-M64_N96_K65536-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS64_COLS96-primary "$BENCH" run --manifest manifests/aa-ROWS64_COLS96-primary.txt --out "$OUT"/aa-ROWS64_COLS96-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 200
step aa-ROWS64_COLS96-secondary "$BENCH" run --manifest manifests/aa-ROWS64_COLS96-secondary.txt --out "$OUT"/aa-ROWS64_COLS96-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 200
step aa-ROWS512_COLS768-primary "$BENCH" run --manifest manifests/aa-ROWS512_COLS768-primary.txt --out "$OUT"/aa-ROWS512_COLS768-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS512_COLS768-secondary "$BENCH" run --manifest manifests/aa-ROWS512_COLS768-secondary.txt --out "$OUT"/aa-ROWS512_COLS768-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS2048_COLS3072-primary "$BENCH" run --manifest manifests/aa-ROWS2048_COLS3072-primary.txt --out "$OUT"/aa-ROWS2048_COLS3072-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS2048_COLS3072-secondary "$BENCH" run --manifest manifests/aa-ROWS2048_COLS3072-secondary.txt --out "$OUT"/aa-ROWS2048_COLS3072-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS4096_COLS6144-primary "$BENCH" run --manifest manifests/aa-ROWS4096_COLS6144-primary.txt --out "$OUT"/aa-ROWS4096_COLS6144-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS4096_COLS6144-secondary "$BENCH" run --manifest manifests/aa-ROWS4096_COLS6144-secondary.txt --out "$OUT"/aa-ROWS4096_COLS6144-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS48_COLS80-primary "$BENCH" run --manifest manifests/aa-ROWS48_COLS80-primary.txt --out "$OUT"/aa-ROWS48_COLS80-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 250
step aa-ROWS48_COLS80-secondary "$BENCH" run --manifest manifests/aa-ROWS48_COLS80-secondary.txt --out "$OUT"/aa-ROWS48_COLS80-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 250
step aa-ROWS384_COLS640-primary "$BENCH" run --manifest manifests/aa-ROWS384_COLS640-primary.txt --out "$OUT"/aa-ROWS384_COLS640-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS384_COLS640-secondary "$BENCH" run --manifest manifests/aa-ROWS384_COLS640-secondary.txt --out "$OUT"/aa-ROWS384_COLS640-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS1536_COLS2560-primary "$BENCH" run --manifest manifests/aa-ROWS1536_COLS2560-primary.txt --out "$OUT"/aa-ROWS1536_COLS2560-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS1536_COLS2560-secondary "$BENCH" run --manifest manifests/aa-ROWS1536_COLS2560-secondary.txt --out "$OUT"/aa-ROWS1536_COLS2560-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS3072_COLS5120-primary "$BENCH" run --manifest manifests/aa-ROWS3072_COLS5120-primary.txt --out "$OUT"/aa-ROWS3072_COLS5120-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step aa-ROWS3072_COLS5120-secondary "$BENCH" run --manifest manifests/aa-ROWS3072_COLS5120-secondary.txt --out "$OUT"/aa-ROWS3072_COLS5120-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120

# Counter and alignment diagnostics on K1024 A/A:
step counters-rotate1 "$BENCH" run --manifest manifests/aa-M64_N96_K1024-primary.txt --out "$OUT"/counters-rotate1 --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --kpc-rotate 1
step counters-user-only "$BENCH" run --manifest manifests/aa-M64_N96_K1024-primary.txt --out "$OUT"/counters-user-only --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --kpc-user-only
step aa-align-offset-4096 "$BENCH" run --manifest manifests/aa-M64_N96_K1024-primary.txt --out "$OUT"/aa-align-offset-4096 --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --align-offset-bytes 4096

# Negative controls for the run checks: each fault must make its check fail.
#   blocked         schedule is variant-major, not interleaved (R6); a full timed run
#   corrupt-output  first variant's output is perturbed: correctness fails, nothing timed (R1); exit 3
#   wrong-dylib     first variant's expected sha256 is wrong: refused before loading (R4); exit 4
step fault-blocked "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K128-primary.txt --out "$OUT"/fault-blocked --rounds 30 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --fault blocked
step fault-corrupt-output "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K128-primary.txt --out "$OUT"/fault-corrupt-output --rounds 30 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --fault corrupt-output
step fault-wrong-dylib "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K128-primary.txt --out "$OUT"/fault-wrong-dylib --rounds 30 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --fault wrong-dylib

step coreprobe-end "$BENCH" coreprobe
echo "calibrate: done; exit codes in $OUT/runs.tsv (faults: blocked 0, corrupt-output 3, wrong-dylib 4 expected)"
