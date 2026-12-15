"""Automated cache-aware predictor parameterized directly from `stride.csv` and `attrib-opt` metrics.

Replaces hand-authored per-kernel heuristics with a machine-calibrated analytical memory model:
  1. `MachineProfile.from_stride_csv(path)` infers L1D and L2 capacity boundaries from pointer-chase
     latency jumps (`op == "chase"`) and extracts per-regime contiguous (`stride == 4`) vs. strided
     (`stride >= 128`) access latencies and L1D load-miss rates from `op == "load"` rows.
  2. `predict_span(profile, ref, meas, working_set_bytes)` evaluates an analytical memory-cost
     estimate on each boundary using `attrib-opt` static/probe deltas (`noncontig_volume`,
     `contig_volume`, `intermediate_bytes`, `num_buffer_alloc`) and returns directional calls
     (`faster`, `slower`, or `null`) for both `runtime` and `l1d_ld_miss`.
"""

from __future__ import annotations

from collections import defaultdict
import csv
from dataclasses import dataclass
from pathlib import Path
import statistics

REGIMES = ("L1", "L2", "beyond-L2")
DEFAULT_DEADBAND = 0.02
DEFAULT_ALLOC_NS = 500.0        # conservative malloc/free overhead per buffer allocation (ns)
ELEM_BYTES = 4                  # f32 corpus element size


@dataclass(frozen=True)
class MachineProfile:
    l1d_bytes: int
    l2_bytes: int
    stream_ns: dict[str, float]             # regime -> ns / contiguous load
    strided_ns: dict[str, float]            # regime -> ns / strided (>=128 B) load
    stream_miss_rate: dict[str, float]      # regime -> l1d_ld_miss / contiguous load
    strided_miss_rate: dict[str, float]     # regime -> l1d_ld_miss / strided load
    alloc_ns: float = DEFAULT_ALLOC_NS

    def regime_for(self, working_set_bytes: int) -> str:
        if working_set_bytes <= self.l1d_bytes:
            return "L1"
        if working_set_bytes <= self.l2_bytes:
            return "L2"
        return "beyond-L2"

    @classmethod
    def from_stride_csv(cls, path: Path, *, alloc_ns: float = DEFAULT_ALLOC_NS) -> MachineProfile:
        chase_ns_by_fp: dict[int, list[float]] = defaultdict(list)
        load_rows: list[dict] = []
        with open(path, newline="") as fh:
            for row in csv.DictReader(fh):
                op = row["op"]
                fp = int(row["footprint_bytes"])
                st = int(row["stride_bytes"])
                accesses = int(row["accesses"])
                if accesses <= 0:
                    continue
                ns_per = float(row["wall_ns"]) / accesses
                miss_per = float(row["l1d_ld_miss"]) / accesses if int(row.get("counters", 0)) else 0.0
                if op == "chase":
                    chase_ns_by_fp[fp].append(ns_per)
                elif op == "load":
                    load_rows.append({
                        "fp": fp, "stride": st, "ns_per": ns_per, "miss_per": miss_per,
                    })

        if not chase_ns_by_fp or not load_rows:
            raise ValueError(f"{path}: missing chase or load calibration rows")

        chase_med = {fp: statistics.median(vals) for fp, vals in sorted(chase_ns_by_fp.items())}
        min_chase = min(chase_med.values())
        fps = sorted(chase_med)

        # L1D boundary: largest footprint staying within 1.5x of minimum pointer-chase latency.
        l1_candidates = [fp for fp in fps if chase_med[fp] <= 1.5 * min_chase]
        l1d_bytes = max(l1_candidates) if l1_candidates else fps[0]

        # L2 boundary: largest footprint staying within 12x of minimum pointer-chase latency.
        l2_candidates = [fp for fp in fps if chase_med[fp] <= 12.0 * min_chase]
        l2_bytes = max(l2_candidates) if l2_candidates else max(l1d_bytes, fps[-1])

        def _regime(fp: int) -> str:
            if fp <= l1d_bytes:
                return "L1"
            if fp <= l2_bytes:
                return "L2"
            return "beyond-L2"

        stream_ns_buckets: dict[str, list[float]] = defaultdict(list)
        strided_ns_buckets: dict[str, list[float]] = defaultdict(list)
        stream_miss_buckets: dict[str, list[float]] = defaultdict(list)
        strided_miss_buckets: dict[str, list[float]] = defaultdict(list)

        for r in load_rows:
            reg = _regime(r["fp"])
            if r["stride"] == 4:
                stream_ns_buckets[reg].append(r["ns_per"])
                stream_miss_buckets[reg].append(r["miss_per"])
            elif r["stride"] >= 128:
                strided_ns_buckets[reg].append(r["ns_per"])
                strided_miss_buckets[reg].append(r["miss_per"])

        def _fill(buckets: dict[str, list[float]], fallback: float) -> dict[str, float]:
            out = {}
            last = fallback
            for reg in REGIMES:
                if buckets[reg]:
                    last = statistics.median(buckets[reg])
                out[reg] = last
            return out

        stream_ns = _fill(stream_ns_buckets, 0.25)
        strided_ns = _fill(strided_ns_buckets, stream_ns["L1"])
        stream_miss = _fill(stream_miss_buckets, 0.0)
        strided_miss = _fill(strided_miss_buckets, 0.0)

        return cls(
            l1d_bytes=l1d_bytes,
            l2_bytes=l2_bytes,
            stream_ns=stream_ns,
            strided_ns=strided_ns,
            stream_miss_rate=stream_miss,
            strided_miss_rate=strided_miss,
            alloc_ns=alloc_ns,
        )


@dataclass(frozen=True)
class BoundaryMetrics:
    noncontig_volume: int
    contig_volume: int
    intermediate_bytes: int
    num_buffer_alloc: int

    @classmethod
    def from_attrib_state(cls, state: dict) -> BoundaryMetrics:
        s = state["summary"]
        p = state["probe_result"]
        if p.get("status") != "ok":
            raise ValueError(f"probe status {p.get('status')!r} is not 'ok'")
        return cls(
            noncontig_volume=int(s["noncontig_volume"]),
            contig_volume=int(s["contig_volume"]),
            intermediate_bytes=int(s["intermediate_bytes"]),
            num_buffer_alloc=int(p["num_buffer_alloc"]),
        )


def boundary_costs(profile: MachineProfile, m: BoundaryMetrics, regime: str) -> tuple[float, float]:
    """Return (estimated_time_ns, estimated_l1d_ld_misses) for one executable boundary.

    Note: `attrib-opt`'s `contig_volume` already accounts for contiguous writes and reads
    of materialized intermediates, so we do not add `intermediate_bytes` on top of
    `contig_volume` (avoiding double-counting). Both strided latency and strided miss rate
    are clamped to be at least the contiguous stream rate in the same regime so L1 noise
    cannot invert strided accesses into appearing cheaper than contiguous streams.
    """
    s_ns = profile.stream_ns[regime]
    nc_ns = max(s_ns, profile.strided_ns[regime])
    s_miss = profile.stream_miss_rate[regime]
    nc_miss = max(s_miss, profile.strided_miss_rate[regime])
    time_ns = (
        m.noncontig_volume * nc_ns
        + m.contig_volume * s_ns
        + m.num_buffer_alloc * profile.alloc_ns
    )
    l1d_misses = (
        m.noncontig_volume * nc_miss
        + m.contig_volume * s_miss
    )
    return time_ns, l1d_misses


def _direction(rel_delta: float, deadband: float) -> str:
    if rel_delta < -deadband:
        return "faster"
    if rel_delta > deadband:
        return "slower"
    return "null"


def predict_span(
    profile: MachineProfile,
    ref: BoundaryMetrics,
    meas: BoundaryMetrics,
    working_set_bytes: int,
    *,
    deadband: float = DEFAULT_DEADBAND,
) -> dict:
    """Predict directional runtime and L1D-load-miss effects for a (ref -> meas) span."""
    regime = profile.regime_for(working_set_bytes)
    ref_t, ref_m = boundary_costs(profile, ref, regime)
    meas_t, meas_m = boundary_costs(profile, meas, regime)
    rel_t = (meas_t - ref_t) / max(ref_t, 1.0)
    rel_m = (meas_m - ref_m) / max(ref_m, 1.0)
    return {
        "regime": regime,
        "runtime": _direction(rel_t, deadband),
        "l1d_ld_miss": _direction(rel_m, deadband),
        "rel_time": rel_t,
        "rel_l1d": rel_m,
    }
