#!/bin/bash
# Registered hardware anchoring measurement (REGISTRATION.md).
# Written by `measure.py prepare`; this directory is sealed, so the script cannot drift from it.
#
# Run it yourself (it needs root for the hardware counters), from a foreground terminal, on AC power,
# with Low Power Mode off and nothing else running:
#     sudo bash anchoring/results/20261215T024214Z-prepared/measure.sh
# Output goes to 20261215T024214Z-measured/ next to this directory; it must exist and be empty. Files written as root are
# handed back to you when the script exits.
set -u

die() { echo "measure: $*" >&2; exit 2; }
[ "$(id -u)" -eq 0 ] || die "run with sudo (hardware counters need root)"
[ -n "${SUDO_UID:-}" ] && [ -n "${SUDO_GID:-}" ] || die "run with sudo from your own account (SUDO_UID unset)"
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE" || die "cannot cd to $HERE"
BENCH=/Users/brian/dev/mlir-memory-experiments/bench/build/anchor-bench
BENCH_SHA256=e109500d2aa5ee3e576308ac86158d238ddb9f505958f00e557966d08cd12ffc
OUT=../20261215T024214Z-measured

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
exec > >(tee -a "$OUT/measure.log") 2>&1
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

# Thermal gate check: exercises immediate and post-sleep ramp; abort if it cannot pass.
step gatetest "$BENCH" gatetest --thermal-gate 3.70 --gate-ramp-ms 150 || die "gatetest failed: let the machine cool, check power and Low Power Mode, then rerun"

step k1_matmul_transposed-M64_N96_K128-primary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K128-primary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K128-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K1024-primary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K1024-primary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K1024-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K8192-primary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K8192-primary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K8192-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K65536-primary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K65536-primary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K65536-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS64_COLS96-primary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS64_COLS96-primary.txt --out "$OUT"/k2_transpose_add-ROWS64_COLS96-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 200
step k2_transpose_add-ROWS512_COLS768-primary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS512_COLS768-primary.txt --out "$OUT"/k2_transpose_add-ROWS512_COLS768-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS2048_COLS3072-primary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS2048_COLS3072-primary.txt --out "$OUT"/k2_transpose_add-ROWS2048_COLS3072-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS4096_COLS6144-primary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS4096_COLS6144-primary.txt --out "$OUT"/k2_transpose_add-ROWS4096_COLS6144-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS48_COLS80-primary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS48_COLS80-primary.txt --out "$OUT"/k3_elemwise_chain-ROWS48_COLS80-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 250
step k3_elemwise_chain-ROWS384_COLS640-primary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS384_COLS640-primary.txt --out "$OUT"/k3_elemwise_chain-ROWS384_COLS640-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS1536_COLS2560-primary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS1536_COLS2560-primary.txt --out "$OUT"/k3_elemwise_chain-ROWS1536_COLS2560-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS3072_COLS5120-primary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS3072_COLS5120-primary.txt --out "$OUT"/k3_elemwise_chain-ROWS3072_COLS5120-primary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K128-secondary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K128-secondary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K128-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K1024-secondary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K1024-secondary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K1024-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K8192-secondary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K8192-secondary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K8192-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k1_matmul_transposed-M64_N96_K65536-secondary "$BENCH" run --manifest manifests/k1_matmul_transposed-M64_N96_K65536-secondary.txt --out "$OUT"/k1_matmul_transposed-M64_N96_K65536-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS64_COLS96-secondary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS64_COLS96-secondary.txt --out "$OUT"/k2_transpose_add-ROWS64_COLS96-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 200
step k2_transpose_add-ROWS512_COLS768-secondary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS512_COLS768-secondary.txt --out "$OUT"/k2_transpose_add-ROWS512_COLS768-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS2048_COLS3072-secondary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS2048_COLS3072-secondary.txt --out "$OUT"/k2_transpose_add-ROWS2048_COLS3072-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k2_transpose_add-ROWS4096_COLS6144-secondary "$BENCH" run --manifest manifests/k2_transpose_add-ROWS4096_COLS6144-secondary.txt --out "$OUT"/k2_transpose_add-ROWS4096_COLS6144-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS48_COLS80-secondary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS48_COLS80-secondary.txt --out "$OUT"/k3_elemwise_chain-ROWS48_COLS80-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120 --reps-per-sample 250
step k3_elemwise_chain-ROWS384_COLS640-secondary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS384_COLS640-secondary.txt --out "$OUT"/k3_elemwise_chain-ROWS384_COLS640-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS1536_COLS2560-secondary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS1536_COLS2560-secondary.txt --out "$OUT"/k3_elemwise_chain-ROWS1536_COLS2560-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120
step k3_elemwise_chain-ROWS3072_COLS5120-secondary "$BENCH" run --manifest manifests/k3_elemwise_chain-ROWS3072_COLS5120-secondary.txt --out "$OUT"/k3_elemwise_chain-ROWS3072_COLS5120-secondary --rounds 126 --warmup 8 --thermal-gate 3.70 --gate-ramp-ms 150 --flush-mb 32 --settle-ms 15 --gate-max-wait-s 120

step coreprobe-end "$BENCH" coreprobe
echo "measure: done; exit codes in $OUT/runs.tsv"
