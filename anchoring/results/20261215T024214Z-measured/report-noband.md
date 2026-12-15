# Hardware Anchoring Report (Exploratory: No Frequency Band)

- **Measured dir:** `anchoring/results/20261215T024214Z-measured`
- **REGISTRATION.md sha256:** `38e2fdac3eefc944b1b34f6ae62524f5152020861928bf0c10e7dae49307bd06`
- **All runs valid (R1–R7):** `True`
- **Provenance problems:** `0`
- **Low-count unmeasurable `l1d_ld_miss` keys (reported, not scored):** `6`

## Run Validity (R1–R7)

| Run | Valid | Failed Checks |
|---|---|---|
| `k1_matmul_transposed-M64_N96_K1024-primary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K1024-secondary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K128-primary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K128-secondary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K65536-primary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K65536-secondary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K8192-primary` | PASS | none |
| `k1_matmul_transposed-M64_N96_K8192-secondary` | PASS | none |
| `k2_transpose_add-ROWS2048_COLS3072-primary` | PASS | none |
| `k2_transpose_add-ROWS2048_COLS3072-secondary` | PASS | none |
| `k2_transpose_add-ROWS4096_COLS6144-primary` | PASS | none |
| `k2_transpose_add-ROWS4096_COLS6144-secondary` | PASS | none |
| `k2_transpose_add-ROWS512_COLS768-primary` | PASS | none |
| `k2_transpose_add-ROWS512_COLS768-secondary` | PASS | none |
| `k2_transpose_add-ROWS64_COLS96-primary` | PASS | none |
| `k2_transpose_add-ROWS64_COLS96-secondary` | PASS | none |
| `k3_elemwise_chain-ROWS1536_COLS2560-primary` | PASS | none |
| `k3_elemwise_chain-ROWS1536_COLS2560-secondary` | PASS | none |
| `k3_elemwise_chain-ROWS3072_COLS5120-primary` | PASS | none |
| `k3_elemwise_chain-ROWS3072_COLS5120-secondary` | PASS | none |
| `k3_elemwise_chain-ROWS384_COLS640-primary` | PASS | none |
| `k3_elemwise_chain-ROWS384_COLS640-secondary` | PASS | none |
| `k3_elemwise_chain-ROWS48_COLS80-primary` | PASS | none |
| `k3_elemwise_chain-ROWS48_COLS80-secondary` | PASS | none |

## Aggregate Summary (Scored Cells Only)

### LLVM Pipeline: `primary` (registered)

- **Mechanical `signal_rule`:** 27/56 (48.2% all; 27/55 = 49.1% decisive; 1 inconclusive)
- **Cache-aware reasoned:** 36/56 (64.3% all; 36/55 = 65.5% decisive; 1 inconclusive)

### LLVM Pipeline: `secondary` (exploratory `-O3`)

- **Mechanical `signal_rule`:** 24/56 (42.9% all; 24/54 = 44.4% decisive; 2 inconclusive)
- **Cache-aware reasoned:** 35/56 (62.5% all; 35/54 = 64.8% decisive; 2 inconclusive)

## Per-Cell Results: `primary`

| Span | Size | Regime | Measure | Scored | δ | Signal Pred | Reasoned Pred | Ratio | 95% CI | Outcome |
|---|---|---|---|---|---:|---|---|---:|---|---|
| `k1_matmul_transposed-pack` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 0.6896× | [0.6875, 0.6909] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `slower` | 5.2531× | [5.1113, 5.3584] | `unmeasurable-low-count` |
| `k1_matmul_transposed-pack` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.4103× | [0.4089, 0.4116] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0104× | [0.0103, 0.0105] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.3078× | [0.3076, 0.3080] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0075× | [0.0074, 0.0075] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.0831× | [0.0829, 0.0835] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0070× | [0.0069, 0.0071] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.0100× | [1.0074, 1.0116] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 1.0087× | [0.9871, 1.0359] | `unmeasurable-low-count` |
| `k1_matmul_transposed-tile` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 0.9664× | [0.9621, 0.9712] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 0.9446× | [0.9405, 0.9488] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 0.9996× | [0.9993, 1.0000] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 0.9993× | [0.9990, 0.9997] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 1.0412× | [1.0196, 1.0506] | `inconclusive` |
| `k1_matmul_transposed-tile` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 1.0105× | [1.0079, 1.0129] | `null` |
| `k1_matmul_transposed-contrast` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `slower` | `null` | 1.0338× | [1.0309, 1.0351] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `null` | 0.3960× | [0.3826, 0.4080] | `unmeasurable-low-count` |
| `k1_matmul_transposed-contrast` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.2661× | [1.2632, 1.2717] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.7653× | [1.7569, 1.7758] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.6726× | [1.6715, 1.6739] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.9364× | [1.9350, 1.9388] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 4.6569× | [4.6099, 4.7160] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.6830× | [1.6820, 1.6839] | `slower` |
| `k2_transpose_add-fold` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.4949× | [0.4939, 0.4957] | `faster` |
| `k2_transpose_add-fold` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.0664× | [0.0621, 0.0715] | `unmeasurable-low-count` |
| `k2_transpose_add-fold` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.6165× | [0.6150, 0.6173] | `faster` |
| `k2_transpose_add-fold` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 1.3484× | [1.3468, 1.3500] | `slower` |
| `k2_transpose_add-fold` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.8654× | [0.8612, 0.8700] | `faster` |
| `k2_transpose_add-fold` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 1.6102× | [1.5905, 1.6185] | `slower` |
| `k2_transpose_add-fold` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.9163× | [0.9072, 0.9214] | `faster` |
| `k2_transpose_add-fold` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9767× | [0.9765, 0.9775] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS48_COLS80` | L1 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.5168× | [0.5149, 0.5192] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS48_COLS80` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.1667× | [0.1606, 0.2318] | `unmeasurable-low-count` |
| `k3_elemwise_chain-fuse` | `ROWS384_COLS640` | L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.7571× | [0.7560, 0.7580] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS384_COLS640` | L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9861× | [0.9846, 0.9867] | `null` |
| `k3_elemwise_chain-fuse` | `ROWS1536_COLS2560` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.8055× | [0.8045, 0.8069] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS1536_COLS2560` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.8602× | [0.8589, 0.8621] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS3072_COLS5120` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 1.0968× | [1.0874, 1.1003] | `slower` |
| `k3_elemwise_chain-fuse` | `ROWS3072_COLS5120` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9774× | [0.9771, 0.9777] | `faster` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `null` | `slower` | 0.9609× | [0.9575, 0.9629] | `faster` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 5.9041× | [5.6086, 6.2335] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.3459× | [1.3427, 1.3499] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.3857× | [2.3822, 2.3907] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.1150× | [1.1125, 1.1188] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.4306× | [2.4300, 2.4311] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.0901× | [1.0886, 1.0914] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.5084× | [2.5064, 2.5110] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.5179× | [1.5147, 1.5201] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `slower` | 0.3688× | [0.3446, 0.3802] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.1231× | [1.1194, 1.1260] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 0.7841× | [0.7823, 0.7860] | `faster` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.1015× | [1.0983, 1.1063] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.0240× | [1.0235, 1.0245] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.1593× | [1.1580, 1.1600] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.1036× | [1.1026, 1.1043] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS64_COLS96` | L1 | `wall_ns` | no | 2.00% | `null` | `slower` | 0.9635× | [0.9626, 0.9652] | `faster` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 4.7885× | [4.5422, 4.9524] | `unmeasurable-low-count` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS512_COLS768` | L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.3475× | [1.3423, 1.3507] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.3780× | [2.3717, 2.3850] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.1151× | [1.1127, 1.1180] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.4291× | [2.4285, 2.4301] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.0904× | [1.0894, 1.0927] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.5082× | [2.5064, 2.5099] | `slower` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS64_COLS96` | L1 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.6561× | [0.6558, 0.6568] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.3912× | [0.3671, 0.4177] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS512_COLS768` | L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.5505× | [0.5491, 0.5514] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.4962× | [0.4951, 0.4986] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.2608× | [0.2602, 0.2617] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.6229× | [0.6225, 0.6237] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.2677× | [0.2668, 0.2681] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.6535× | [0.6533, 0.6537] | `faster` |
| `k2_transpose_add-order` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.0007× | [0.9999, 1.0013] | `null` |
| `k2_transpose_add-order` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `null` | 0.1173× | [0.1126, 0.1220] | `unmeasurable-low-count` |
| `k2_transpose_add-order` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 0.6182× | [0.6160, 0.6197] | `faster` |
| `k2_transpose_add-order` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.3897× | [0.3885, 0.3909] | `faster` |
| `k2_transpose_add-order` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.2884× | [0.2875, 0.2893] | `faster` |
| `k2_transpose_add-order` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.6385× | [0.6381, 0.6392] | `faster` |
| `k2_transpose_add-order` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.3105× | [0.3094, 0.3109] | `faster` |
| `k2_transpose_add-order` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.7204× | [0.7200, 0.7206] | `faster` |

## Per-Cell Results: `secondary`

| Span | Size | Regime | Measure | Scored | δ | Signal Pred | Reasoned Pred | Ratio | 95% CI | Outcome |
|---|---|---|---|---|---:|---|---|---:|---|---|
| `k1_matmul_transposed-pack` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 0.6502× | [0.6490, 0.6509] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `slower` | 4.9372× | [4.7954, 5.1481] | `unmeasurable-low-count` |
| `k1_matmul_transposed-pack` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.3882× | [0.3866, 0.3908] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0110× | [0.0109, 0.0111] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.2924× | [0.2923, 0.2925] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0078× | [0.0078, 0.0078] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.0798× | [0.0793, 0.0799] | `faster` |
| `k1_matmul_transposed-pack` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.0076× | [0.0074, 0.0076] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.0041× | [1.0032, 1.0050] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 1.0026× | [0.9841, 1.0263] | `unmeasurable-low-count` |
| `k1_matmul_transposed-tile` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 0.9649× | [0.9588, 0.9701] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 0.9402× | [0.9351, 0.9468] | `faster` |
| `k1_matmul_transposed-tile` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 1.0001× | [0.9999, 1.0003] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 0.9998× | [0.9997, 0.9999] | `null` |
| `k1_matmul_transposed-tile` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `faster` | 1.0222× | [0.9733, 1.0366] | `inconclusive` |
| `k1_matmul_transposed-tile` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `faster` | 1.0085× | [1.0050, 1.0100] | `null` |
| `k1_matmul_transposed-contrast` | `M64_N96_K128` | L1 | `wall_ns` | yes | 2.00% | `slower` | `null` | 1.0170× | [1.0157, 1.0177] | `null` |
| `k1_matmul_transposed-contrast` | `M64_N96_K128` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `null` | 0.4595× | [0.4412, 0.4756] | `unmeasurable-low-count` |
| `k1_matmul_transposed-contrast` | `M64_N96_K1024` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.2661× | [1.2612, 1.2689] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K1024` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.7783× | [1.7690, 1.7850] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K8192` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.6718× | [1.6714, 1.6721] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K8192` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.9362× | [1.9347, 1.9380] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K65536` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 4.6676× | [4.6419, 4.7086] | `slower` |
| `k1_matmul_transposed-contrast` | `M64_N96_K65536` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.6716× | [1.6705, 1.6724] | `slower` |
| `k2_transpose_add-fold` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.5365× | [0.5360, 0.5375] | `faster` |
| `k2_transpose_add-fold` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.0562× | [0.0532, 0.0599] | `unmeasurable-low-count` |
| `k2_transpose_add-fold` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.6180× | [0.6172, 0.6189] | `faster` |
| `k2_transpose_add-fold` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 1.3850× | [1.3841, 1.3867] | `slower` |
| `k2_transpose_add-fold` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.8433× | [0.8380, 0.8512] | `faster` |
| `k2_transpose_add-fold` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 1.5917× | [1.5741, 1.6026] | `slower` |
| `k2_transpose_add-fold` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.9125× | [0.9056, 0.9231] | `faster` |
| `k2_transpose_add-fold` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9824× | [0.9820, 0.9830] | `null` |
| `k3_elemwise_chain-fuse` | `ROWS48_COLS80` | L1 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.5386× | [0.5372, 0.5405] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS48_COLS80` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.0983× | [0.0928, 0.1020] | `unmeasurable-low-count` |
| `k3_elemwise_chain-fuse` | `ROWS384_COLS640` | L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.7587× | [0.7572, 0.7599] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS384_COLS640` | L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9876× | [0.9865, 0.9891] | `null` |
| `k3_elemwise_chain-fuse` | `ROWS1536_COLS2560` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 0.8045× | [0.8033, 0.8062] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS1536_COLS2560` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.8588× | [0.8576, 0.8621] | `faster` |
| `k3_elemwise_chain-fuse` | `ROWS3072_COLS5120` | beyond-L2 | `wall_ns` | yes | 2.00% | `faster` | `faster` | 1.1195× | [1.1107, 1.1242] | `slower` |
| `k3_elemwise_chain-fuse` | `ROWS3072_COLS5120` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `faster` | `faster` | 0.9745× | [0.9743, 0.9746] | `faster` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `null` | `slower` | 0.8894× | [0.8881, 0.8905] | `faster` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 3.7478× | [3.4987, 3.9372] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.3629× | [1.3616, 1.3655] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.4495× | [2.4451, 2.4541] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.1160× | [1.1139, 1.1188] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.4263× | [2.4244, 2.4487] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `null` | `null` | 1.0870× | [1.0863, 1.0880] | `slower` |
| `k2_transpose_add-tile-fuse.tile` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `null` | `null` | 2.4382× | [2.4362, 2.4399] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.3350× | [1.3333, 1.3362] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `slower` | 0.5146× | [0.4780, 0.5467] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.0633× | [1.0611, 1.0664] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 0.7939× | [0.7918, 0.7957] | `faster` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.0966× | [1.0955, 1.0987] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.0206× | [1.0192, 1.0231] | `inconclusive` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 1.1549× | [1.1540, 1.1557] | `slower` |
| `k2_transpose_add-tile-fuse.fuse` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `slower` | 1.1098× | [1.1089, 1.1108] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS64_COLS96` | L1 | `wall_ns` | no | 2.00% | `null` | `slower` | 0.8975× | [0.8955, 0.8987] | `faster` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `null` | `null` | 3.8919× | [3.7404, 4.0684] | `unmeasurable-low-count` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS512_COLS768` | L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.3643× | [1.3606, 1.3661] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.4451× | [2.4395, 2.4494] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.1152× | [1.1112, 1.1174] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.4253× | [2.4239, 2.4656] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | no | 2.00% | `null` | `null` | 1.0873× | [1.0867, 1.0880] | `slower` |
| `k2_transpose_add-fuse-tile.tile` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `null` | `null` | 2.4384× | [2.4369, 2.4401] | `slower` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS64_COLS96` | L1 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.5327× | [0.5323, 0.5331] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `faster` | `faster` | 0.3320× | [0.3147, 0.3572] | `unmeasurable-low-count` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS512_COLS768` | L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.5196× | [0.5182, 0.5208] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.5114× | [0.5098, 0.5130] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.2512× | [0.2504, 0.2518] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.6237× | [0.6222, 0.6247] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | no | 2.00% | `faster` | `faster` | 0.2597× | [0.2595, 0.2603] | `faster` |
| `k2_transpose_add-tile-fuse.cleanup` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | no | 2.00% | `faster` | `faster` | 0.6495× | [0.6493, 0.6495] | `faster` |
| `k2_transpose_add-order` | `ROWS64_COLS96` | L1 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 0.7129× | [0.7122, 0.7137] | `faster` |
| `k2_transpose_add-order` | `ROWS64_COLS96` | L1 | `l1d_ld_miss` | no (low-count) | low-count | `slower` | `null` | 0.1497× | [0.1456, 0.1541] | `unmeasurable-low-count` |
| `k2_transpose_add-order` | `ROWS512_COLS768` | L2 | `wall_ns` | yes | 2.00% | `slower` | `slower` | 0.5514× | [0.5508, 0.5523] | `faster` |
| `k2_transpose_add-order` | `ROWS512_COLS768` | L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.4078× | [0.4059, 0.4091] | `faster` |
| `k2_transpose_add-order` | `ROWS2048_COLS3072` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.2755× | [0.2744, 0.2763] | `faster` |
| `k2_transpose_add-order` | `ROWS2048_COLS3072` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.6366× | [0.6362, 0.6370] | `faster` |
| `k2_transpose_add-order` | `ROWS4096_COLS6144` | beyond-L2 | `wall_ns` | yes | 2.00% | `slower` | `faster` | 0.3003× | [0.2995, 0.3010] | `faster` |
| `k2_transpose_add-order` | `ROWS4096_COLS6144` | beyond-L2 | `l1d_ld_miss` | yes | 2.00% | `slower` | `faster` | 0.7210× | [0.7206, 0.7214] | `faster` |

