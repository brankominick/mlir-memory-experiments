# Hardware Anchoring Sensitivity Report

Compares the registered per-cell 95% i.i.d. bootstrap against Holm-Bonferroni, full Bonferroni, block bootstrap (block size 6), and cache-regime breakdowns.

## Multiple-Testing & Autocorrelation Sensitivity (Scored Cells)

### `primary`

| Estimator | Mechanical `signal_rule` | Cache-Aware Reasoned |
|---|---|---|
| Registered 95% i.i.d. | 27/56 (48.2% all; 27/55 = 49.1% decisive; 1 inconclusive) | 36/56 (64.3% all; 36/55 = 65.5% decisive; 1 inconclusive) |
| Holm-Bonferroni (FWER 0.05) | 27/56 (48.2% all; 27/55 = 49.1% decisive; 1 inconclusive) | 36/56 (64.3% all; 36/55 = 65.5% decisive; 1 inconclusive) |
| Full Bonferroni (FWER 0.05) | 26/56 (46.4% all; 26/54 = 48.1% decisive; 2 inconclusive) | 35/56 (62.5% all; 35/54 = 64.8% decisive; 2 inconclusive) |
| Block bootstrap (b=6) | 26/56 (46.4% all; 26/54 = 48.1% decisive; 2 inconclusive) | 35/56 (62.5% all; 35/54 = 64.8% decisive; 2 inconclusive) |

#### Breakdown by Cache Regime (`primary`, strict)

| Regime | Mechanical `signal_rule` | Cache-Aware Reasoned |
|---|---|---|
| L1 | 5/8 (62.5% all; 5/8 = 62.5% decisive; 0 inconclusive) | 4/8 (50.0% all; 4/8 = 50.0% decisive; 0 inconclusive) |
| L2 | 9/22 (40.9% all; 9/22 = 40.9% decisive; 0 inconclusive) | 14/22 (63.6% all; 14/22 = 63.6% decisive; 0 inconclusive) |
| beyond-L2 | 13/26 (50.0% all; 13/25 = 52.0% decisive; 1 inconclusive) | 18/26 (69.2% all; 18/25 = 72.0% decisive; 1 inconclusive) |

### `secondary`

| Estimator | Mechanical `signal_rule` | Cache-Aware Reasoned |
|---|---|---|
| Registered 95% i.i.d. | 24/56 (42.9% all; 24/54 = 44.4% decisive; 2 inconclusive) | 35/56 (62.5% all; 35/54 = 64.8% decisive; 2 inconclusive) |
| Full Bonferroni (FWER 0.05) | 24/56 (42.9% all; 24/54 = 44.4% decisive; 2 inconclusive) | 35/56 (62.5% all; 35/54 = 64.8% decisive; 2 inconclusive) |
| Block bootstrap (b=6) | 24/56 (42.9% all; 24/53 = 45.3% decisive; 3 inconclusive) | 35/56 (62.5% all; 35/53 = 66.0% decisive; 3 inconclusive) |

#### Breakdown by Cache Regime (`secondary`, strict)

| Regime | Mechanical `signal_rule` | Cache-Aware Reasoned |
|---|---|---|
| L1 | 4/8 (50.0% all; 4/8 = 50.0% decisive; 0 inconclusive) | 5/8 (62.5% all; 5/8 = 62.5% decisive; 0 inconclusive) |
| L2 | 9/22 (40.9% all; 9/22 = 40.9% decisive; 0 inconclusive) | 14/22 (63.6% all; 14/22 = 63.6% decisive; 0 inconclusive) |
| beyond-L2 | 11/26 (42.3% all; 11/24 = 45.8% decisive; 2 inconclusive) | 16/26 (61.5% all; 16/24 = 66.7% decisive; 2 inconclusive) |

## Cells Differing Under Sensitivity Adjustments

| Pipeline | Span | Size | Measure | Registered | Holm | Bonferroni | Block (b=6) |
|---|---|---|---|---|---|---|---|
| `primary` | `k2_transpose_add-fold` | `ROWS4096_COLS6144` | `l1d_ld_miss` | `faster` | `faster` | `inconclusive` | `inconclusive` |
| `secondary` | `k3_elemwise_chain-fuse` | `ROWS384_COLS640` | `l1d_ld_miss` | `null` | `n/a` | `null` | `inconclusive` |

## Zero-Count Drop Audit

No scored cell dropped any round due to zero counter counts.
