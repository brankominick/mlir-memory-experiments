"""Stats for pipeline results.

All variants are run every round to ensure comparable machine state,
so results are compared by round. A logarithmic ratio is used to normalize
results for comparison across rounds.

Outcomes are based on comparison to a bootstrapped 95% confidence interval on the median log ratio.
Confidence band = log(1 + delta_rel).
Valid outcomes:
    faster          CI below -band
    slower          CI above +band
    null            CI within (-band, +band)
    inconclusive    else (on band edge)
"""

from __future__ import annotations

import bisect
from collections import defaultdict
import csv
import math
import pathlib
import random
import statistics

BOOTSTRAP_RESAMPLES = 10_000
BOOTSTRAP_SEED = 20261004
CI_LEVEL = 0.95
MIN_DELTA_REL = 0.02
FWER_BOOTSTRAP_RESAMPLES = 100_000


def load_records(path: pathlib.Path) -> list[dict]:
    rows = []
    with open(path, newline="") as file:
        for r in csv.DictReader(file):
            rows.append({k: (r[k] if k == "variant" else int(r[k])) for k in r})
    return rows


def get_records_by_round(records: list[dict], field: str) -> dict[int, dict[str, float]]:
    result: dict[int, dict[str, float]] = defaultdict(dict)
    for rec in records:
        rnd = rec["round"]
        variant = rec["variant"]
        if variant in result[rnd]:
            raise ValueError(f"duplicate sample: round {rnd}, variant {variant!r}")
        result[rnd][variant] = float(rec[field])
    return result


def paired_log_ratios_detailed(
    records: list[dict],
    reference: str,
    measured: str,
    field: str = "wall_ns",
    keep=lambda r: True,
) -> tuple[list[float], list[int], list[int]]:
    """Return (log_ratios, dropped_filtered_rounds, dropped_zero_rounds).

    Separates rounds excluded by `keep` (e.g., R3 frequency floor) from rounds where
    either variant recorded a zero/non-positive value so zero counts are never silently hidden.
    """
    all_by_round = get_records_by_round(records, field)
    kept_by_round = get_records_by_round([rec for rec in records if keep(rec)], field)
    ratios, dropped_filter, dropped_zero = [], [], []
    for rnd in sorted(all_by_round):
        v = kept_by_round.get(rnd, {})
        if reference not in v or measured not in v:
            dropped_filter.append(rnd)
        elif v[reference] > 0 and v[measured] > 0:
            ratios.append(math.log(v[measured] / v[reference]))
        else:
            dropped_zero.append(rnd)
    return ratios, dropped_filter, dropped_zero


def paired_log_ratios(
    records: list[dict],
    reference: str,
    measured: str,
    field: str = "wall_ns",
    keep=lambda r: True,
) -> tuple[list[float], list[int]]:
    """Reports per-round log(measured / reference) and all dropped rounds."""
    ratios, dropped_filter, dropped_zero = paired_log_ratios_detailed(
        records, reference, measured, field=field, keep=keep
    )
    return ratios, sorted(dropped_filter + dropped_zero)


def quantile(ratios: list[float], q: float) -> float:
    xs_sorted = sorted(ratios)
    if not xs_sorted:
        return float("nan")
    pos = q * (len(xs_sorted) - 1)
    lo, hi = math.floor(pos), math.ceil(pos)
    return xs_sorted[lo] + (xs_sorted[hi] - xs_sorted[lo]) * (pos - lo)


def bootstrap_median_ci(
    ratios: list[float],
    level: float = CI_LEVEL,
    resamples: int = BOOTSTRAP_RESAMPLES,
    seed: int = BOOTSTRAP_SEED,
) -> tuple[float, float]:
    """Registered percentile bootstrap CI of the median (i.i.d. resamples)."""
    if not ratios:
        return float("nan"), float("nan")
    rng = random.Random(seed)
    n = len(ratios)
    medians = sorted(statistics.median(rng.choices(ratios, k=n)) for _ in range(resamples))
    tail = (1.0 - level) / 2.0
    return quantile(medians, tail), quantile(medians, 1.0 - tail)

def bootstrap_medians(
        ratios: list[float],
        resamples: int = FWER_BOOTSTRAP_RESAMPLES,
        seed: int = BOOTSTRAP_SEED,
    ) -> list[float]:
        """Return sorted bootstrap medians (reusable across FWER CI levels and
        p-values)."""
        if not ratios:
            return []
        rng = random.Random(seed)
        n = len(ratios)
        mid = n // 2
        odd = (n % 2) == 1
        out = []
        for _ in range(resamples):
            draw = rng.choices(ratios, k=n)
            draw.sort()
            out.append(draw[mid] if odd else 0.5 * (draw[mid - 1] + draw[mid]))
        out.sort()
        return out


def ci_from_medians(medians: list[float], level: float) -> tuple[float, float]:
    """Two-sided percentile CI from pre-sorted bootstrap medians."""
    if not medians:
        return float("nan"), float("nan")
    tail = (1.0 - level) / 2.0
    return quantile(medians, tail), quantile(medians, 1.0 - tail)


def decisive_bootstrap_pvalue(medians: list[float], delta_rel: float) -> tuple[float, str]:
    """Smallest two-sided alpha at which the bootstrap CI makes a decisive call
    ('faster', 'slower', or 'null') relative to +/-log(1 + delta_rel).

    Uses Davison & Hinkley's finite-sample (1 + count) / (B + 1) bound.
    Returns (p_value, candidate_outcome).
    """
    if not medians or math.isnan(delta_rel):
        return 1.0, "inconclusive"
    B = len(medians)
    band = math.log1p(delta_rel)

    # faster: true median < -band -> tail violation is medians >= -band
    n_ge_neg = B - bisect.bisect_left(medians, -band)
    p_faster = min(1.0, 2.0 * (1 + n_ge_neg) / (B + 1))

    # slower: true median > +band -> tail violation is medians <= +band
    n_le_pos = bisect.bisect_right(medians, band)
    p_slower = min(1.0, 2.0 * (1 + n_le_pos) / (B + 1))

    # null (TOST equivalence inside [-band, +band]): worst of both boundaries
    n_lt_neg = bisect.bisect_left(medians, -band)
    n_gt_pos = B - bisect.bisect_right(medians, band)
    p_null = min(1.0, 2.0 * (1 + max(n_lt_neg, n_gt_pos)) / (B + 1))

    return min(
        (p_faster, "faster"),
        (p_slower, "slower"),
        (p_null, "null"),
        key=lambda x: x[0],
    )

def block_bootstrap_median_ci(
    ratios: list[float],
    block_size: int = 6,
    level: float = CI_LEVEL,
    resamples: int = BOOTSTRAP_RESAMPLES,
    seed: int = BOOTSTRAP_SEED,
) -> tuple[float, float]:
    """Exploratory circular block-bootstrap CI of the median (autocorrelation sensitivity)."""
    if not ratios:
        return float("nan"), float("nan")
    n = len(ratios)
    b = max(1, min(block_size, n))
    rng = random.Random(seed)
    n_blocks = (n + b - 1) // b
    medians = []
    for _ in range(resamples):
        sample = []
        for _ in range(n_blocks):
            start = rng.randrange(n)
            for offset in range(b):
                sample.append(ratios[(start + offset) % n])
                if len(sample) == n:
                    break
        medians.append(statistics.median(sample))
    medians.sort()
    tail = (1.0 - level) / 2.0
    return quantile(medians, tail), quantile(medians, 1.0 - tail)


def delta_rel_from_bias_log(bias_log: float, floor_rel: float = MIN_DELTA_REL) -> float:
    """Exact unit conversion from log-ratio bias to relative delta.

    Guarantees log(1 + delta_rel) == max(log(1 + floor_rel), 1.5 * abs(bias_log)).
    """
    return max(floor_rel, math.expm1(1.5 * abs(bias_log)))


def classify(ci_log: tuple[float, float], delta_rel: float) -> str:
    lo, hi = ci_log
    band_log = math.log1p(delta_rel)
    if math.isnan(lo) or math.isnan(hi):
        return "inconclusive"
    if hi < -band_log:
        return "faster"
    if lo > band_log:
        return "slower"
    if -band_log <= lo and hi <= band_log:
        return "null"
    return "inconclusive"


def summarize(
    ratios: list[float],
    dropped: list[int],
    delta_rel: float,
    *,
    level: float = CI_LEVEL,
    dropped_zero: list[int] | None = None,
) -> dict:
    ci_log = bootstrap_median_ci(ratios, level=level)
    median_log = statistics.median(ratios) if ratios else float("nan")
    out = {
        "n_rounds": len(ratios),
        "n_dropped": len(dropped),
        "median_log_ratio": median_log,
        "ratio": math.exp(median_log) if ratios else float("nan"),
        "confidence_interval_log": list(ci_log),
        "confidence_interval_ratio": [math.exp(c) for c in ci_log],
        "delta": delta_rel,
        "delta_rel": delta_rel,
        "ci_level": level,
        "outcome": classify(ci_log, delta_rel),
    }
    if dropped_zero is not None:
        out["n_dropped_zero"] = len(dropped_zero)
    return out


def ghz(sample: dict) -> float:
    if sample.get("counters") and sample["wall_ns"] > 0:
        return sample["cycles"] / sample["wall_ns"]
    return float("nan")
