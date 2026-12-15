"""Run validity checks

Measure and calibration run directories (<run_dir>/{header.json,samples.csv,gate.csv})
are checked for validity against the following rules before any cell is scored.

  R1  Correctness & inputs: status == "complete", all variants bit-exact, inputs_unchanged
  R2  Completeness & counters: exact rounds * nv samples, counters == 1, live configurable PMCs, minflt == 0 on >= 98%
  R3  Frequency floor: < 5% of eligible (wall_ns >= 100_000) samples below 3.589 GHz
  R4  Binary integrity: driver and every dylib SHA-256 match prepared/MANIFEST.json
  R5  Core placement: core_probe.start and core_probe.end verdicts == "performance"
  R6  Schedule: interleaved header schedule and every round executes all nv variants contiguously
  R7  Thermal gate: active == true and timeouts / rounds <= 0.05
"""

from __future__ import annotations

from dataclasses import dataclass, field
import json
import math
from pathlib import Path

from . import registration, stats

R3_MIN_CALL_NS = registration.PROTOCOL["r3_min_call_ns"]
R3_MIN_GHZ = registration.PROTOCOL["r3_min_ghz"]
R3_MAX_EXCLUDED = registration.PROTOCOL["r3_max_excluded"]
R7_MAX_TIMEOUTS = registration.PROTOCOL["r7_max_timeouts"]
R2_MINFLT_ZERO_FRAC = registration.PROTOCOL["r2_minflt_zero_frac"]
R2_PER_VARIANT_MINFLT_ZERO_FRAC = 0.95
INTERLEAVED_SCHEDULES = frozenset({"interleaved-balanced-latin", "interleaved-seeded-shuffle"})
ALLOWED_BENCH_SCHEMAS = frozenset({"anchor-bench/v1"})


@dataclass
class CheckResult:
    check: str
    passed: bool
    evidence: list[str] = field(default_factory=list)
    failures: list[str] = field(default_factory=list)

    def to_json(self) -> dict:
        return {
            "check": self.check,
            "verdict": "PASS" if self.passed else "FAIL",
            "evidence": self.evidence,
            "failures": self.failures,
        }


def r3_keep(sample: dict) -> bool:
    """True if sample passes the R3 frequency floor (or is below the 100 us eligibility floor)."""
    if sample.get("wall_ns", 0) < R3_MIN_CALL_NS:
        return True
    f = stats.ghz(sample)
    return not math.isnan(f) and f >= R3_MIN_GHZ


def _check_r1(header: dict) -> CheckResult:
    fails, ev = [], []
    status = header.get("status")
    ev.append(f"status={status!r}, inputs_unchanged={header.get('inputs_unchanged')!r}")
    if status != "complete":
        fails.append(f"status is {status!r}, expected 'complete'")
    if header.get("inputs_unchanged") is not True:
        fails.append("inputs_unchanged is not true")
    variants = header.get("variants") or []
    if not variants:
        fails.append("no variants in header")
    for v in variants:
        if v.get("correctness") != "bit-exact":
            fails.append(f"variant {v.get('id')}: correctness is {v.get('correctness')!r}")
    return CheckResult("R1", not fails, ev, fails)


def _check_r2(header: dict, samples: list[dict]) -> CheckResult:
    fails, ev = [], []
    rounds = int(header.get("rounds", 0))
    nv = len(header.get("variants") or [])
    expected = rounds * nv
    ev.append(f"samples={len(samples)}, expected={expected} ({rounds} rounds x {nv} variants)")
    if expected <= 0 or len(samples) != expected:
        fails.append(f"sample count {len(samples)} != {expected}")
    bad_ctrs = sum(1 for s in samples if s.get("counters") != 1)
    if bad_ctrs:
        fails.append(f"{bad_ctrs} sample(s) had counters != 1")
    if samples:
        cfg_fields = ("l1d_ld_miss", "l1d_st_miss", "l1d_tlb_miss",
                      "papi_l1_dcm", "papi_l2_dcm", "papi_l3_tcm")
        dead_cfg = sum(1 for s in samples
                       if s.get("counters") == 1
                       and all(s.get(f, 0) == 0 for f in cfg_fields))
        dead_l1d = sum(1 for s in samples
                       if s.get("counters") == 1
                       and s.get("l1d_ld_miss", 0) == 0
                       and s.get("papi_l1_dcm", 0) == 0)
        ev.append(f"dead_cfg={dead_cfg}/{len(samples)}, dead_l1d={dead_l1d}/{len(samples)}")
        if dead_cfg:
            fails.append(f"{dead_cfg} sample(s) had all configurable miss counters == 0 despite counters == 1")
        elif dead_l1d:
            fails.append(f"{dead_l1d} sample(s) had l1d_ld_miss == 0 (and papi_l1_dcm == 0) despite counters == 1")
        zero_flt = sum(1 for s in samples if s.get("minflt", 0) == 0)
        frac = zero_flt / len(samples)
        ev.append(f"minflt==0 on {zero_flt}/{len(samples)} ({frac:.4f})")
        if frac < R2_MINFLT_ZERO_FRAC:
            fails.append(f"minflt==0 fraction {frac:.4f} < {R2_MINFLT_ZERO_FRAC}")
        by_v: dict[str, list[int]] = {}
        for s in samples:
            by_v.setdefault(s.get("variant", ""), []).append(int(s.get("minflt", 0)))
        for vid, flts in sorted(by_v.items()):
            vfrac = sum(1 for x in flts if x == 0) / len(flts)
            if vfrac < R2_PER_VARIANT_MINFLT_ZERO_FRAC:
                fails.append(
                    f"variant {vid}: minflt==0 fraction {vfrac:.4f} < {R2_PER_VARIANT_MINFLT_ZERO_FRAC}"
                )
    return CheckResult("R2", not fails, ev, fails)


def _check_r3(samples: list[dict]) -> CheckResult:
    fails, ev = [], []
    eligible = [s for s in samples if s.get("wall_ns", 0) >= R3_MIN_CALL_NS]
    if not eligible:
        ev.append("0 eligible samples (wall_ns >= 100000)")
        return CheckResult("R3", True, ev, fails)
    excluded = [s for s in eligible if not r3_keep(s)]
    frac = len(excluded) / len(eligible)
    ev.append(f"excluded {len(excluded)}/{len(eligible)} ({frac:.4f}) below {R3_MIN_GHZ} GHz")
    if frac >= R3_MAX_EXCLUDED:
        fails.append(f"excluded fraction {frac:.4f} >= {R3_MAX_EXCLUDED}")
    return CheckResult("R3", not fails, ev, fails)


def _check_r4(
    header: dict,
    prepared_manifest: dict | None,
    dylib_sums: dict[str, str] | None,
    *,
    allow_fault: bool = False,
    require_prepared: bool = False,
) -> CheckResult:
    fails, ev = [], []
    schema = header.get("schema")
    if schema not in ALLOWED_BENCH_SCHEMAS:
        fails.append(f"unsupported header schema {schema!r}")
    if not allow_fault and header.get("fault"):
        fails.append(f"header records fault={header.get('fault')!r}")
    if header.get("mlock_ok") is False:
        fails.append("header.mlock_ok is false")
    if require_prepared and (prepared_manifest is None or dylib_sums is None):
        fails.append("missing prepared_manifest or dylibs.SHA256SUMS for R4 verification")
    driver_sha = (header.get("driver") or {}).get("sha256")
    if prepared_manifest:
        want_driver = ((prepared_manifest.get("tools") or {}).get("anchor-bench") or {}).get("sha256")
        ev.append(f"driver sha256={driver_sha}")
        if want_driver and driver_sha != want_driver:
            fails.append(f"driver sha256 {driver_sha} != prepared {want_driver}")
        proto = prepared_manifest.get("parameters") or prepared_manifest.get("protocol") or {}
        for hkey, pkey in (("rounds", "rounds"), ("warmup", "warmup"),
                           ("flush_mb", "flush_mb"), ("settle_ms", "settle_ms"),
                           ("gate_ramp_ms", "gate_ramp_ms")):
            if allow_fault and hkey == "rounds":
                continue
            if hkey in header and pkey in proto and header[hkey] != proto[pkey]:
                fails.append(f"header.{hkey}={header[hkey]} != protocol.{pkey}={proto[pkey]}")
        tg_min = (header.get("thermal_gate") or {}).get("min_ghz")
        if tg_min is not None and "thermal_gate_ghz" in proto and abs(float(tg_min) - float(proto["thermal_gate_ghz"])) > 1e-6:
            fails.append(f"header.thermal_gate.min_ghz={tg_min} != protocol {proto['thermal_gate_ghz']}")
    if dylib_sums is not None:
        for v in header.get("variants") or []:
            rel = v.get("dylib", "")
            got = v.get("sha256")
            want = dylib_sums.get(rel)
            if want is None:
                fails.append(f"variant {v.get('id')} dylib {rel!r} not in dylibs.SHA256SUMS")
            elif got != want:
                fails.append(f"variant {v.get('id')} sha256 {got} != prepared {want}")
        ev.append(f"verified {len(header.get('variants') or [])} variant dylib hash(es)")
    return CheckResult("R4", not fails, ev, fails)


def _check_r5(header: dict) -> CheckResult:
    fails, ev = [], []
    cp = header.get("core_probe") or {}
    for end in ("start", "end"):
        verdict = (cp.get(end) or {}).get("verdict")
        ev.append(f"{end}={verdict!r}")
        if verdict != "performance":
            fails.append(f"core_probe.{end}.verdict is {verdict!r}, expected 'performance'")
    return CheckResult("R5", not fails, ev, fails)


def _check_r6(header: dict, samples: list[dict]) -> CheckResult:
    fails, ev = [], []
    sched = header.get("schedule")
    ev.append(f"schedule={sched!r}")
    if sched not in INTERLEAVED_SCHEDULES:
        fails.append(f"schedule {sched!r} is not an interleaved schedule")
    nv = len(header.get("variants") or [])
    if nv > 0 and samples:
        ordered = sorted(samples, key=lambda s: s["seq"])
        for block_start in range(0, len(ordered), nv):
            chunk = ordered[block_start : block_start + nv]
            rounds = {s["round"] for s in chunk}
            variants = {s["variant"] for s in chunk}
            if len(rounds) != 1 or len(variants) != nv:
                fails.append(
                    f"non-interleaved block at seq {block_start}: rounds={sorted(rounds)}, "
                    f"unique_variants={len(variants)} (expected {nv})"
                )
                break
    return CheckResult("R6", not fails, ev, fails)


def _check_r7(header: dict) -> CheckResult:
    fails, ev = [], []
    tg = header.get("thermal_gate") or {}
    active = tg.get("active")
    timeouts = int(tg.get("timeouts", 0))
    rounds = int(header.get("rounds", 0))
    ev.append(f"active={active!r}, timeouts={timeouts}/{rounds}")
    if active is not True:
        fails.append("thermal_gate.active is not true")
    if rounds <= 0:
        fails.append("rounds <= 0")
    elif timeouts / rounds > R7_MAX_TIMEOUTS:
        fails.append(f"thermal gate timeout rate {timeouts}/{rounds} ({timeouts / rounds:.4f}) > {R7_MAX_TIMEOUTS}")
    return CheckResult("R7", not fails, ev, fails)


def load_dylib_sums(prepared_dir: Path | None) -> dict[str, str] | None:
    if prepared_dir is None:
        return None
    p = prepared_dir / "dylibs.SHA256SUMS"
    if not p.is_file():
        return None
    out = {}
    for line in p.read_text().splitlines():
        if line.strip():
            sha, rel = line.split("  ", 1)
            out[rel] = sha
    return out


def check_run(
    run_dir: Path,
    *,
    prepared_manifest: dict | None = None,
    dylib_sums: dict[str, str] | None = None,
    header_override: dict | None = None,
    samples_override: list[dict] | None = None,
    allow_fault: bool = False,
    require_prepared: bool = False,
) -> dict:
    """Evaluate R1-R7 on a single run directory (or in-memory overrides for negative controls)."""
    header_path = run_dir / "header.json"
    samples_path = run_dir / "samples.csv"
    header = header_override if header_override is not None else (
        json.loads(header_path.read_text()) if header_path.is_file() else {}
    )
    samples = samples_override if samples_override is not None else (
        stats.load_records(samples_path) if samples_path.is_file() else []
    )
    results = [
        _check_r1(header),
        _check_r2(header, samples),
        _check_r3(samples),
        _check_r4(header, prepared_manifest, dylib_sums,
                  allow_fault=allow_fault, require_prepared=require_prepared),
        _check_r5(header),
        _check_r6(header, samples),
        _check_r7(header),
    ]
    return {
        "run": run_dir.name,
        "valid": all(r.passed for r in results),
        "failed": [r.check for r in results if not r.passed],
        "checks": [r.to_json() for r in results],
    }
