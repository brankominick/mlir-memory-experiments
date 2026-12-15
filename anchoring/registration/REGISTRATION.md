# Hardware Anchoring — Pre-Registration

Single unified pre-registration for the Hardware Anchoring experiment. Defines the
measurement protocol parameters, thermal and validity gates (`R1`–`R7`), statistical
decision rule, tile-fuse ordering static sign expectations, mechanical `signal_rule`
table, and cache-aware directional predictions (`faster`, `slower`, or `null`) for
all 10 spans across all 4 sizes per kernel family.

Equivalence bands (`delta`) are deferred to A/A calibration (`anchoring/harness/calibrate.py`)
across all 12 sizes × 2 LLVM pipelines (`primary` and `secondary`), subject to the
hard calibration ceiling (`MAX_CALIBRATED_DELTA_REL`: 5% `wall_ns`, 15% `l1d_ld_miss`),
within-round slot-order check (`[0.985, 1.015]`), and the low-count measurability floor
(`min_measurable_l1d_misses = 50,000` median L1D load misses per sample; sizes below this
floor report `l1d_ld_miss` transparently as `unmeasurable-low-count` and are not scored
on `l1d_ld_miss`, while `wall_ns` remains scored across all 12 sizes).

## parameters

- rounds: 126
- warmup: 8
- band_ghz: 3.589,4.050
- thermal_gate_ghz: 3.70
- gate_ramp_ms: 150
- gate_max_wait_round_s: 120
- gate_max_wait_run_s: 900
- flush_mb: 32
- settle_ms: 15
- r3_min_call_ns: 100000
- r3_min_ghz: 3.589
- r3_max_excluded: 0.05
- r7_max_timeouts: 0.05
- r2_minflt_zero_frac: 0.98
- min_measurable_l1d_misses: 50000
- aa_order_band: [0.985, 1.015]
- reps_per_sample: {"ROWS64_COLS96": 200, "ROWS48_COLS80": 250}
- delta_formula: max(0.02, expm1(1.5 * abs(median_log_ratio)))
- delta: {}
- primary_opt_passes: function(sroa,early-cse,instcombine,simplifycfg,loop-simplify,lcssa,loop(loop-rotate),loop-mssa(licm),loop(indvars))
- signal_rule: vote (sgn dnoncontig + sgn dintermediate_bytes + sgn dnum_buffer_alloc; >0 slower, <0 faster, 0 null)
- decision_rule: median per-round paired log-ratio, bootstrap 95% CI (10,000 resamples, seed 20261004); faster if CI < -log(1+delta), slower if CI > +log(1+delta), null if CI inside, else inconclusive

## basis

Protocol rationale for every measurement, validity, and statistical decision above (all finalized
during tool validation prior to official sealed runs):

- **Interleaved balanced Latin-square schedule & `rounds: 126`:** `126 = lcm(2, 6, 9) × 7` divides
  cleanly across all three manifest sizes (`2`, `6`, `9` variants), ensuring every variant appears
  in every within-round slot an exact equal number of times while pairing reference and measured
  variants within each round to cancel slow thermal or OS drift.
- **`warmup: 8`:** Mirrors the full timed call (32 MiB cache flush + `reps_per_sample` executions)
  for 8 rounds before round 0 so code pages, branch predictors, and allocator magazines stabilize
  prior to timing.
- **Thermal gate (`thermal_gate_ghz: 3.70`, `gate_ramp_ms: 150`, `gate_max_wait_round_s: 120`, `gate_max_wait_run_s: 900`, `r7_max_timeouts: 0.05`):**
  The fanless Apple M3 (`Mac15,12`) holds ~3.78–4.05 GHz for ~2.5 min of sustained load before
  throttling toward ~3.0 GHz. Post-sleep DVFS ramp reaches plateau (~4.03 GHz) by 120 ms, so the
  gate spins for 150 ms after a sleep before re-checking frequency; runs where >5% of rounds time
  out fail R7 and are never scored.
- **Pre-call state equalization (`flush_mb: 32`, `settle_ms: 15`):** Every variant slot (not only
  slot 0) performs a 32 MiB cache flush (exceeding the M3's 16 MiB shared L2) followed by a uniform
  15 ms DVFS settle spin so slot 0 does not inherit a residual turbo boost from the thermal gate.
- **Frequency floor (`r3_min_call_ns: 100000`, `r3_min_ghz: 3.589`, `r3_max_excluded: 0.05`):**
  Below 100 µs, `cycles / wall_ns` has high quantization noise, so R3 evaluates frequency only on
  calls >= 100 µs against a 3.589 GHz floor (5% below nominal sustained P-core clock). Runs with
  >= 5% excluded eligible samples fail R3 and are never scored.
- **Page-fault & live-counter gate (`r2_minflt_zero_frac: 0.98`, `dead_cfg == 0`):** Argument and
  flush buffers are `mlock()`ed. On macOS ARM64, `libmalloc` maintains per-CPU medium magazines for
  kernel-internal `memref.alloc` blocks in `(128 KiB, 8 MiB]` (`ROWS384_COLS640` = 960 KiB,
  `ROWS512_COLS768` = 1.5 MiB); because macOS does not support hard P-core pinning, migrating across
  the M3's 4 P-cores can incur up to 4 cold-magazine fills out of 252 samples (`248/252 = 0.9841`),
  which does not affect the median estimator. Setting `r2_minflt_zero_frac = 0.98` permits per-core
  magazine fills while still rejecting any unpinned buffer or systematic page-fault storm. R2 also
  fails if configurable PMCs read all-zero while `counters == 1`.
- **Short-kernel batching (`reps_per_sample`: `ROWS64_COLS96: 200`, `ROWS48_COLS80: 250`):**
  Overwrite-only L1-resident kernels run in ~2–5 µs per call, below reliable timer/counter
  granularity; batching lifts sample duration above ~500 µs while keeping kernels L1-resident.
  Accumulating matmul kernels are never batched.
- **Low-count `l1d_ld_miss` measurability floor (`min_measurable_l1d_misses: 50000`):** On
  L1-resident workloads (<= 128 KiB), total `l1d_ld_miss` counts are 3k–22k (21–112 misses/call,
  <0.2% miss rate), where 5–10 background or allocator-coloring misses cause 25–36% A/A drift
  between byte-identical `dlopen` images. By contrast, all L2 and beyond-L2 sizes produce
  >= 375,000 misses/sample (a 17× separation gap) with 0.9979–1.0007 A/A agreement. Sizes below
  50,000 median misses report `l1d_ld_miss` transparently as `unmeasurable-low-count` (not scored)
  while `wall_ns` remains scored at all 12 sizes.
- **Calibration equivalence & slot-order gates (`delta_formula`, `aa_order_band: [0.985, 1.015]`, hard cap 5% `wall_ns` / 15% `l1d_ld_miss`):**
  Exact log-to-relative conversion `max(0.02, expm1(1.5 * |median_log_ratio|))` sets the
  equivalence deadband `+/-log(1 + delta_rel)` with a 2% floor and hard cap (preventing circular
  self-passing via unbounded band inflation). Within-round 2nd/1st slot ratios must stay within
  `[0.985, 1.015]`—strictly tighter than the 2% equivalence floor while avoiding 0.1% random-sampling
  false alarms across 42 simultaneous A/A slot checks.
- **LLVM pipelines (`primary` vs. `secondary`):** `primary` strips MLIR address-arithmetic overhead
  without vectorization, unrolling, interchange, or loop-idiom replacement so executed loop order
  matches MLIR's static `indexing_maps` (high internal validity). `secondary` (`default<O3>`) is
  always built, measured, and reported alongside `primary` to expose external-validity interactions.
- **Statistical decision rule & sensitivity suite:** Primary scoring uses the median paired
  log-ratio with a 10,000-resample 95% percentile bootstrap CI (seed `20261004`). Sensitivity
  reporting adds 100,000-resample Holm-Bonferroni (ranked by decisive bootstrap p-value), full
  Bonferroni, circular block bootstrap (`b = 6`), and no-frequency-band views.

## tile-fuse-ordering

Static per-step sign expectations derived from MLIR pass source (reported, not a gate):

| step | Δ noncontig_volume | Δ intermediate_bytes | Δ num_buffer_alloc |
|---|---|---|---|
| tile-fuse:tile_add | 0 | 0 | 0 |
| tile-fuse:fuse_transpose | 0 | - | - |
| fuse-tile:fuse_transpose | 0 | 0 | 0 |
| fuse-tile:tile_add | 0 | 0 | 0 |

## k1_matmul_transposed-pack

Reference: k1_matmul_transposed before:linalg-block-pack-matmul; measured: k1_matmul_transposed end (attribution/pipelines/pack.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| M64_N96_K128 | slower | slower | Unpacked operands (104 KiB) fit in 128 KiB L1D; packing adds 4 allocs and 128 KiB of pack/unpack copies that push working set over L1D. |
| M64_N96_K1024 | faster | faster | Eliminates 12.4M L2-strided accesses while pack/unpack traffic (688 KiB) is amortized across 64x96 reuse. |
| M64_N96_K8192 | faster | faster | Eliminates 99.4M L2-strided accesses; packed inner matmul walks contiguous L1 tiles. |
| M64_N96_K65536 | faster | faster | Eliminates 794.8M beyond-L2 strided accesses; 40 MiB pack overhead is dominated by inner-loop locality win. |

## k1_matmul_transposed-tile

Reference: k1_matmul_transposed before:transform-interpreter:tile_matmul; measured: k1_matmul_transposed after:transform-interpreter:tile_matmul (attribution/pipelines/tile.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| M64_N96_K128 | null | null | All operands fit in L1D; 16x24 M/N tiling adds minimal loop/tile-copy overhead at K=128. |
| M64_N96_K1024 | faster | faster | 16x24 M/N tiling keeps 24-column B panel (96 KiB) and 16-row At panel (64 KiB) resident in L1/L2 across tile reuse. |
| M64_N96_K8192 | faster | faster | B panel (768 KiB) and At panel (512 KiB) stay inside 16 MiB L2 instead of streaming full B per m-row. |
| M64_N96_K65536 | faster | faster | Untiled B (24 MiB) spills 16 MiB L2 on every m-row; 16x24 tiling keeps 6 MiB B panel + 4 MiB At panel inside L2. |

## k1_matmul_transposed-contrast

Reference: matmul_plain end; measured: k1_matmul_transposed end (anchoring/pipelines/baseline.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| M64_N96_K128 | null | null | All operands (104 KiB) fit in 128 KiB L1D; L1D absorbs stride-64 LHS reads without penalty. |
| M64_N96_K1024 | slower | slower | Strided LHS (coeff 64) adds 6.29M non-contiguous accesses in L2 regime. |
| M64_N96_K8192 | slower | slower | Strided LHS adds 50.3M non-contiguous accesses in L2 regime. |
| M64_N96_K65536 | slower | slower | Strided LHS adds 402.7M beyond-L2 non-contiguous accesses with identical FLOP count. |

## k2_transpose_add-fold

Reference: k2_transpose_add before:linalg-fold-into-elementwise; measured: k2_transpose_add after:linalg-fold-into-elementwise (attribution/pipelines/fold-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | faster | faster | Eliminates materialized 24 KiB intermediate write/read pass and 1 buffer allocation. |
| ROWS512_COLS768 | faster | faster | Eliminates 1.5 MiB L2 intermediate buffer allocation and full read/write pass. |
| ROWS2048_COLS3072 | faster | faster | Eliminates 24 MiB beyond-L2 intermediate DRAM traffic and allocation. |
| ROWS4096_COLS6144 | faster | faster | Eliminates 96 MiB beyond-L2 intermediate DRAM traffic and allocation. |

## k3_elemwise_chain-fuse

Reference: k3_elemwise_chain before:linalg-fuse-elementwise-ops; measured: k3_elemwise_chain after:linalg-fuse-elementwise-ops (attribution/pipelines/fold-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS48_COLS80 | faster | faster | Eliminates stage-1 15 KiB intermediate store and stage-2 load pass inside L1. |
| ROWS384_COLS640 | faster | faster | Eliminates 960 KiB L2 intermediate write/read pass. |
| ROWS1536_COLS2560 | faster | faster | Eliminates 15 MiB intermediate buffer traffic across L2/DRAM boundary. |
| ROWS3072_COLS5120 | faster | faster | Eliminates 60 MiB beyond-L2 intermediate DRAM write/read traffic. |

## k2_transpose_add-tile-fuse.tile

Reference: k2_transpose_add before:transform-interpreter:tile_add; measured: k2_transpose_add after:transform-interpreter:tile_add (anchoring/pipelines/tile-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | slower | null | Tiling a streaming L1 elementwise add adds loop and 32x32 tile-copy overhead with no reuse gain. |
| ROWS512_COLS768 | null | null | Streaming L2 elementwise add bandwidth dominates small tiling loop overhead. |
| ROWS2048_COLS3072 | null | null | Beyond-L2 streaming bandwidth dominates tiling loop overhead. |
| ROWS4096_COLS6144 | null | null | Beyond-L2 streaming bandwidth dominates tiling loop overhead. |

## k2_transpose_add-tile-fuse.fuse

Reference: k2_transpose_add after:transform-interpreter:tile_add; measured: k2_transpose_add after:transform-interpreter:fuse_transpose (anchoring/pipelines/tile-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | slower | slower | Pre-canonicalize state runs both the dead full transpose and the fused tiled transpose plus per-tile privatization alloc. |
| ROWS512_COLS768 | slower | slower | Double transpose work plus per-tile privatization allocation inside loop. |
| ROWS2048_COLS3072 | slower | slower | Double transpose work over 24 MiB plus per-tile privatization allocation. |
| ROWS4096_COLS6144 | slower | slower | Double transpose work over 96 MiB plus per-tile privatization allocation. |

## k2_transpose_add-fuse-tile.tile

Unscored (byte-identical to `k2_transpose_add-tile-fuse.tile`). Reference: k2_transpose_add before:transform-interpreter:tile_add; measured: k2_transpose_add after:transform-interpreter:tile_add (anchoring/pipelines/fuse-tile.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | slower | null | Unscored (byte-identical to k2_transpose_add-tile-fuse.tile). |
| ROWS512_COLS768 | null | null | Unscored (byte-identical to k2_transpose_add-tile-fuse.tile). |
| ROWS2048_COLS3072 | null | null | Unscored (byte-identical to k2_transpose_add-tile-fuse.tile). |
| ROWS4096_COLS6144 | null | null | Unscored (byte-identical to k2_transpose_add-tile-fuse.tile). |

## k2_transpose_add-tile-fuse.cleanup

Unscored (telescoping companion to `k2_transpose_add-order`). Reference: k2_transpose_add after:transform-interpreter:fuse_transpose; measured: k2_transpose_add end (anchoring/pipelines/tile-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | faster | faster | Unscored (canonicalize deletes the dead full transpose left by fuse_into_containing_op). |
| ROWS512_COLS768 | faster | faster | Unscored (canonicalize deletes the dead full transpose). |
| ROWS2048_COLS3072 | faster | faster | Unscored (canonicalize deletes the dead full transpose). |
| ROWS4096_COLS6144 | faster | faster | Unscored (canonicalize deletes the dead full transpose). |

## k2_transpose_add-order

Reference: k2_transpose_add end (anchoring/pipelines/fuse-tile.pipeline); measured: k2_transpose_add end (anchoring/pipelines/tile-fuse.pipeline).

| size | runtime | l1d_ld_miss | reasoning |
|---|---|---|---|
| ROWS64_COLS96 | slower | null | Unfused 24 KiB intermediate already fits in L1D; fused order adds per-tile 4 KiB privatized alloc/free overhead. |
| ROWS512_COLS768 | slower | faster | Per-tile privatization overhead competes with L2-resident 1.5 MiB intermediate while 4 KiB tile handoff cuts L1D load misses. |
| ROWS2048_COLS3072 | faster | faster | Fused 4 KiB L1-resident tile handoff avoids streaming 24 MiB intermediate through DRAM. |
| ROWS4096_COLS6144 | faster | faster | Fused 4 KiB L1-resident tile handoff avoids streaming 96 MiB intermediate through DRAM. |

## signal-rule

signal_rule.py sha256: 4c799b490eb3474a6c8e72cfc959357e8c580edd1471be759675f9709d18fc5a
stats.py sha256: c4f3f3afd741874231debeb1892c56b52979ca9513935dd7c74b153fac004046

| span | size | Δ noncontig_volume | Δ intermediate_bytes | Δ num_buffer_alloc | vote | runtime | l1d_ld_miss |
|---|---|---|---|---|---|---|---|
| k1_matmul_transposed-pack | M64_N96_K128 | -1,552,384 | +131,072 | +4 | +1 | slower | slower |
| k1_matmul_transposed-pack | M64_N96_K1024 | -12,419,072 | +704,512 | +4 | +1 | slower | slower |
| k1_matmul_transposed-pack | M64_N96_K8192 | -99,352,576 | +5,292,032 | +4 | +1 | slower | slower |
| k1_matmul_transposed-pack | M64_N96_K65536 | -794,820,608 | +41,992,192 | +4 | +1 | slower | slower |
| k1_matmul_transposed-tile | M64_N96_K128 | 0 | 0 | 0 | 0 | null | null |
| k1_matmul_transposed-tile | M64_N96_K1024 | 0 | 0 | 0 | 0 | null | null |
| k1_matmul_transposed-tile | M64_N96_K8192 | 0 | 0 | 0 | 0 | null | null |
| k1_matmul_transposed-tile | M64_N96_K65536 | 0 | 0 | 0 | 0 | null | null |
| k1_matmul_transposed-contrast | M64_N96_K128 | +786,432 | 0 | 0 | +1 | slower | slower |
| k1_matmul_transposed-contrast | M64_N96_K1024 | +6,291,456 | 0 | 0 | +1 | slower | slower |
| k1_matmul_transposed-contrast | M64_N96_K8192 | +50,331,648 | 0 | 0 | +1 | slower | slower |
| k1_matmul_transposed-contrast | M64_N96_K65536 | +402,653,184 | 0 | 0 | +1 | slower | slower |
| k2_transpose_add-fold | ROWS64_COLS96 | 0 | -24,576 | -1 | -2 | faster | faster |
| k2_transpose_add-fold | ROWS512_COLS768 | 0 | -1,572,864 | -1 | -2 | faster | faster |
| k2_transpose_add-fold | ROWS2048_COLS3072 | 0 | -25,165,824 | -1 | -2 | faster | faster |
| k2_transpose_add-fold | ROWS4096_COLS6144 | 0 | -100,663,296 | -1 | -2 | faster | faster |
| k3_elemwise_chain-fuse | ROWS48_COLS80 | 0 | -15,360 | 0 | -1 | faster | faster |
| k3_elemwise_chain-fuse | ROWS384_COLS640 | 0 | -983,040 | 0 | -1 | faster | faster |
| k3_elemwise_chain-fuse | ROWS1536_COLS2560 | 0 | -15,728,640 | 0 | -1 | faster | faster |
| k3_elemwise_chain-fuse | ROWS3072_COLS5120 | 0 | -62,914,560 | 0 | -1 | faster | faster |
| k2_transpose_add-tile-fuse.tile | ROWS64_COLS96 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-tile-fuse.tile | ROWS512_COLS768 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-tile-fuse.tile | ROWS2048_COLS3072 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-tile-fuse.tile | ROWS4096_COLS6144 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-tile-fuse.fuse | ROWS64_COLS96 | +6,144 | 0 | +1 | +2 | slower | slower |
| k2_transpose_add-tile-fuse.fuse | ROWS512_COLS768 | +393,216 | 0 | +1 | +2 | slower | slower |
| k2_transpose_add-tile-fuse.fuse | ROWS2048_COLS3072 | +6,291,456 | 0 | +1 | +2 | slower | slower |
| k2_transpose_add-tile-fuse.fuse | ROWS4096_COLS6144 | +25,165,824 | 0 | +1 | +2 | slower | slower |
| k2_transpose_add-fuse-tile.tile | ROWS64_COLS96 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-fuse-tile.tile | ROWS512_COLS768 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-fuse-tile.tile | ROWS2048_COLS3072 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-fuse-tile.tile | ROWS4096_COLS6144 | 0 | 0 | 0 | 0 | null | null |
| k2_transpose_add-tile-fuse.cleanup | ROWS64_COLS96 | -6,144 | 0 | 0 | -1 | faster | faster |
| k2_transpose_add-tile-fuse.cleanup | ROWS512_COLS768 | -393,216 | 0 | 0 | -1 | faster | faster |
| k2_transpose_add-tile-fuse.cleanup | ROWS2048_COLS3072 | -6,291,456 | 0 | 0 | -1 | faster | faster |
| k2_transpose_add-tile-fuse.cleanup | ROWS4096_COLS6144 | -25,165,824 | 0 | 0 | -1 | faster | faster |
| k2_transpose_add-order | ROWS64_COLS96 | 0 | 0 | +1 | +1 | slower | slower |
| k2_transpose_add-order | ROWS512_COLS768 | 0 | 0 | +1 | +1 | slower | slower |
| k2_transpose_add-order | ROWS2048_COLS3072 | 0 | 0 | +1 | +1 | slower | slower |
| k2_transpose_add-order | ROWS4096_COLS6144 | 0 | 0 | +1 | +1 | slower | slower |
