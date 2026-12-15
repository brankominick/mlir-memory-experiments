"""Calibration analyzer for hardware anchoring.

Validates a completed `*-calibration/` directory:
  1. Verifies stride.csv is present and non-empty.
  2. Checks every A/A run (all 12 sizes x 2 LLVM pipelines) against R1-R7, checks 2nd/1st
     within-round slot bias lies inside [0.985, 1.015], and computes exact
     `delta_rel = max(0.02, expm1(1.5 * abs(median_log_ratio)))`.
  3. Verifies A/A 95% CIs lie inside +/-log(1 + delta_rel) (outcome == "null") and below the
     hard calibration cap (MAX_CALIBRATED_DELTA_REL).
  4. Verifies counters-rotate1, counters-user-only, and aa-align-offset-4096 diagnostics.
  5. Verifies the three negative fault controls (fault-blocked trips R6, fault-corrupt-output
     exits 3 / trips R1, fault-wrong-dylib exits 4).
  6. Merges any locked deltas from REGISTRATION.md with calibrated A/A deltas
     into `deltas.json` and writes `calibration-summary.json`.

Run from the repo root:
    python -m anchoring.harness.calibrate --calibration <dir> [--prepared <dir>] [--out <dir>]
"""

from __future__ import annotations

import argparse
from collections import defaultdict
import csv
import json
import math
from pathlib import Path
import statistics
import sys

from . import inputs, r_checks, registration, stats

SCHEMA = "anchoring.calibration/v1"
AA_ORDER_LO, AA_ORDER_HI = registration.PROTOCOL["aa_order_band"]
MIN_MEASURABLE_L1D_MISSES = registration.PROTOCOL["min_measurable_l1d_misses"]

MAX_CALIBRATED_DELTA_REL = {
    "wall_ns": 0.05,
    "l1d_ld_miss": 0.15
}

def _load_runs_tsv(path: Path) -> dict[str, int]:
    out = {}
    if not path.is_file():
        return out
    with open(path, newline="") as fh:
        for row in csv.DictReader(fh, delimiter="\t"):
            out[row["name"]] = int(row["exit_code"])
    return out


def slot_order_ratio(samples: list[dict], field: str, keep=r_checks.r3_keep) -> dict:
    """Median ratio of within-round 2nd-position / 1st-position values across rounds."""
    by_round: dict[int, list[dict]] = defaultdict(list)
    for s in samples:
        if keep(s):
            by_round[s["round"]].append(s)
    first_vals, second_vals, pair_ratios = [], [], []
    for rnd in sorted(by_round):
        row = sorted(by_round[rnd], key=lambda s: s["seq"])
        if len(row) != 2:
            continue
        v1, v2 = float(row[0][field]), float(row[1][field])
        if v1 > 0 and v2 > 0:
            first_vals.append(v1)
            second_vals.append(v2)
            pair_ratios.append(v2 / v1)
    if not pair_ratios:
        return {"n_pairs": 0, "median_ratio_2nd_over_1st": float("nan"), "within_band": False}
    med_ratio = statistics.median(pair_ratios)
    return {
        "n_pairs": len(pair_ratios),
        "median_1st": statistics.median(first_vals),
        "median_2nd": statistics.median(second_vals),
        "median_ratio_2nd_over_1st": med_ratio,
        "within_band": AA_ORDER_LO <= med_ratio <= AA_ORDER_HI,
    }


def analyze_aa_run(
    run_dir: Path,
    size: str,
    llvm_pipeline: str,
    measures: tuple[str, ...],
    *,
    prepared_manifest: dict | None = None,
    dylib_sums: dict[str, str] | None = None,
    locked_deltas: dict[str, float] | None = None,
    require_prepared: bool = False,
) -> dict:
    rc = r_checks.check_run(run_dir, prepared_manifest=prepared_manifest,
                            dylib_sums=dylib_sums, require_prepared=require_prepared)
    samples = stats.load_records(run_dir / "samples.csv") if (run_dir /
    "samples.csv").is_file() else []
    metrics = {}
    for m in measures:
        ratios, d_filt, d_zero = stats.paired_log_ratios_detailed(
            samples, "aa.a", "aa.b", field=m, keep=r_checks.r3_keep
        )
        kept_vals = [float(s[m]) for s in samples if r_checks.r3_keep(s)]
        median_count = statistics.median(kept_vals) if kept_vals else 0.0
        bias_log = abs(statistics.median(ratios)) if ratios else float("nan")
        raw_delta_rel = stats.delta_rel_from_bias_log(bias_log) if ratios else float("nan")
        cap = MAX_CALIBRATED_DELTA_REL.get(m, 0.05)
        order = slot_order_ratio(samples, m)

        # Only route strictly positive low-count L1 runs to unmeasurable-low-count;
        # median_count <= 0 indicates a broken/zeroed counter and must fail calibration.
        if m == "l1d_ld_miss" and 0.0 < median_count < MIN_MEASURABLE_L1D_MISSES:
            summary = stats.summarize(
                ratios, sorted(d_filt + d_zero), cap, dropped_zero=d_zero
            ) if ratios else {"outcome": "inconclusive", "delta_rel": float("nan")}
            metrics[m] = {
                "measurable": False,
                "unmeasurable_reason": f"median l1d_ld_miss {median_count:.1f} < {MIN_MEASURABLE_L1D_MISSES}",
                "median_count": median_count,
                "bias_log": bias_log,
                "delta_rel": float("nan"),
                "eval_delta_rel": float("nan"),
                "delta_cap": cap,
                "within_delta_cap": True,
                "summary": summary,
                "order_check": order,
                "pass_equivalence": True,
                "pass_order": True,
            }
            continue

        within_cap = (not math.isnan(raw_delta_rel)) and (raw_delta_rel <= cap)

        key = f"{size}/{llvm_pipeline}/{m}"
        if locked_deltas and key in locked_deltas:
            eval_delta = locked_deltas[key]
        else:
            eval_delta = min(raw_delta_rel, cap) if not math.isnan(raw_delta_rel) else float("nan")

        summary = stats.summarize(
            ratios, sorted(d_filt + d_zero), eval_delta, dropped_zero=d_zero
        ) if ratios else {"outcome": "inconclusive", "delta_rel": float("nan")}
        metrics[m] = {
            "measurable": True,
            "unmeasurable_reason": None,
            "median_count": median_count,
            "bias_log": bias_log,
            "delta_rel": raw_delta_rel,
            "eval_delta_rel": eval_delta,
            "delta_cap": cap,
            "within_delta_cap": within_cap,
            "summary": summary,
            "order_check": order,
            "pass_equivalence": within_cap and summary.get("outcome") == "null",
            "pass_order": bool(order["within_band"]),
        }
    return {
        "run": run_dir.name,
        "size": size,
        "llvm_pipeline": llvm_pipeline,
        "r_checks": rc,
        "metrics": metrics,
        "passed": rc["valid"] and all(
            entry["within_delta_cap"] and entry["pass_equivalence"] and
            entry["pass_order"]
            for entry in metrics.values()
        ),
    }


def _sanitize_json(obj):
    if isinstance(obj, float):
        return None if (math.isnan(obj) or math.isinf(obj)) else obj
    if isinstance(obj, dict):
        return {k: _sanitize_json(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_sanitize_json(v) for v in obj]
    return obj


def analyze_calibration(
    cal_dir: Path,
    prepared_dir: Path | None = None,
    *,
    allow_reg_mismatch: bool = False,
    allow_dirty: bool = False,
) -> dict:
    reg = registration.load()
    corpus = inputs.load_corpus()
    kernels = inputs.load_kernels()
    llvm_pipelines = inputs.load_llvm_pipelines()

    require_prepared = prepared_dir is not None
    prepared_manifest = None
    if prepared_dir and (prepared_dir / "MANIFEST.json").is_file():
        prepared_manifest = json.loads((prepared_dir / "MANIFEST.json").read_text())
    dylib_sums = r_checks.load_dylib_sums(prepared_dir)

    runs_tsv = _load_runs_tsv(cal_dir / "runs.tsv")
    problems: list[str] = []

    if require_prepared and (prepared_manifest is None or dylib_sums is None):
        problems.append(f"--prepared directory {prepared_dir} missing MANIFEST.json or dylibs.SHA256SUMS")

    if reg.sha256 != registration.REGISTRATION_SHA256:
        problems.append(
            f"REGISTRATION.md sha256 {reg.sha256} != pinned {registration.REGISTRATION_SHA256}"
        )
    if prepared_manifest is not None:
        prep_reg = (prepared_manifest.get("registration") or {}).get("sha256")
        if prep_reg and prep_reg != reg.sha256 and not allow_reg_mismatch:
            problems.append(
                f"prepared MANIFEST registration sha256 {prep_reg} != current {reg.sha256}"
            )
        if not allow_dirty:
            dirty_repos = [
                name for name, info in sorted((prepared_manifest.get("repos") or {}).items())
                if isinstance(info, dict) and info.get("dirty")
            ]
            if dirty_repos:
                problems.append(f"prepared MANIFEST records dirty repo(s): {', '.join(dirty_repos)}")

    # 1. Gatetest and stride
    if (cal_dir / "runs.tsv").is_file() and runs_tsv.get("gatetest") != 0:
        problems.append(f"gatetest exited with code {runs_tsv.get('gatetest')!r} (expected 0)")
    stride_csv = cal_dir / "stride" / "stride.csv"
    stride_rows = sum(1 for _ in open(stride_csv)) - 1 if stride_csv.is_file() else 0
    if stride_rows <= 0:
        problems.append("stride/stride.csv missing or empty")

    # 2. All 12 A/A sizes x 2 pipelines
    all_sizes = []
    for kname in ("k1_matmul_transposed", "k2_transpose_add", "k3_elemwise_chain"):
        for sz in kernels[kname].sizes:
            all_sizes.append(inputs.size_label(sz))

    reg_deltas = registration.delta_table(reg)
    calibrated_deltas: dict[str, float] = {}
    merged_deltas: dict[str, float] = dict(reg_deltas)
    unmeasurable_keys: list[str] = []
    aa_reports = []

    for label in all_sizes:
        for lp in llvm_pipelines:
            name = f"aa-{label}-{lp}"
            rdir = cal_dir / name
            if not rdir.is_dir():
                problems.append(f"missing A/A directory {name}")
                continue
            rep = analyze_aa_run(
                rdir, label, lp, corpus.measures,
                prepared_manifest=prepared_manifest, dylib_sums=dylib_sums,
                locked_deltas=reg_deltas, require_prepared=require_prepared,
            )
            aa_reports.append(rep)
            if not rep["r_checks"]["valid"]:
                problems.append(f"{name}: failed R-checks {rep['r_checks']['failed']}")
            for m, entry in rep["metrics"].items():
                key = f"{label}/{lp}/{m}"
                if not entry.get("measurable", True):
                    unmeasurable_keys.append(key)
                    continue
                if not math.isnan(entry["delta_rel"]) and entry["within_delta_cap"]:
                    calibrated_deltas[key] = round(entry["delta_rel"], 6)
                    if key not in merged_deltas:
                        merged_deltas[key] = round(entry["delta_rel"], 6)
                if not entry["pass_order"]:
                    problems.append(
                        f"{name} {m}: 2nd/1st slot ratio {entry['order_check']['median_ratio_2nd_over_1st']:.4f} "
                        f"outside [{AA_ORDER_LO}, {AA_ORDER_HI}]"
                    )
                if not entry["pass_equivalence"]:
                    problems.append(f"{name} {m}: A/A equivalence outcome is {entry['summary'].get('outcome')!r}")
                if not entry["within_delta_cap"]:
                    problems.append(
                        f"{name} {m}: A/A bias exceeds cap "
                        f"(raw delta_rel={entry['delta_rel']:.4f} > {entry['delta_cap']:.4f}, "
                        f"ratio={entry['summary'].get('ratio', float('nan')):.4f})"
                    )

    # 3. Counter and alignment diagnostics (reported and gated for R-validity)
    diagnostics = {}
    for diag in ("counters-rotate1", "counters-user-only", "aa-align-offset-4096"):
        ddir = cal_dir / diag
        if not ddir.is_dir():
            problems.append(f"missing diagnostic directory {diag}")
            continue
        drep = analyze_aa_run(
            ddir, "M64_N96_K1024", "primary", corpus.measures,
            prepared_manifest=prepared_manifest, dylib_sums=dylib_sums,
            require_prepared=require_prepared,
        )
        diagnostics[diag] = drep
        if not drep["r_checks"]["valid"]:
            problems.append(f"diagnostic {diag}: failed R-checks {drep['r_checks']['failed']}")

    # 4. Negative controls (each fault MUST trip its exact check/exit code on a real run)
    faults = {}
    fb_dir = cal_dir / "fault-blocked"
    if fb_dir.is_dir() and (fb_dir / "header.json").is_file():
        fb_rc = r_checks.check_run(
            fb_dir, prepared_manifest=prepared_manifest, dylib_sums=dylib_sums, allow_fault=True
        )
        tripped = fb_rc["failed"] == ["R6"]
        faults["fault-blocked"] = {"expected": "only R6 FAIL", "failed": fb_rc["failed"], "tripped": tripped}
        if not tripped:
            problems.append(f"fault-blocked did NOT trip only R6 (failed={fb_rc['failed']})")
    else:
        problems.append("missing fault-blocked negative control or header.json")

    fc_dir = cal_dir / "fault-corrupt-output"
    if fc_dir.is_dir() and (fc_dir / "header.json").is_file():
        fc_hdr = json.loads((fc_dir / "header.json").read_text())
        fc_rc = r_checks.check_run(
            fc_dir, prepared_manifest=prepared_manifest, dylib_sums=dylib_sums, allow_fault=True
        )
        rc_exit = runs_tsv.get("fault-corrupt-output")
        no_samples = not (fc_dir / "samples.csv").exists()
        tripped = (
            "R1" in fc_rc["failed"]
            and fc_hdr.get("status") == "correctness-failed"
            and no_samples
            and rc_exit == 3
        )
        faults["fault-corrupt-output"] = {
            "expected": "R1 FAIL, correctness-failed, no samples, exit 3",
            "status": fc_hdr.get("status"), "no_samples": no_samples,
            "failed": fc_rc["failed"], "exit_code": rc_exit, "tripped": tripped,
        }
        if not tripped:
            problems.append("fault-corrupt-output did NOT trip R1 / correctness-failed / exit 3")
    else:
        problems.append("missing fault-corrupt-output negative control or header.json")

    fw_exit = runs_tsv.get("fault-wrong-dylib")
    fw_tripped = fw_exit == 4 and not (cal_dir / "fault-wrong-dylib" / "samples.csv").exists()
    faults["fault-wrong-dylib"] = {"expected": "exit 4, no samples", "exit_code": fw_exit, "tripped": fw_tripped}
    if not fw_tripped:
        problems.append(f"fault-wrong-dylib did NOT exit 4 cleanly (got {fw_exit!r})")

    return {
        "schema": SCHEMA,
        "calibration_dir": str(cal_dir),
        "stride_rows": stride_rows,
        "passed": len(problems) == 0,
        "problems": problems,
        "aa": aa_reports,
        "diagnostics": diagnostics,
        "faults": faults,
        "calibrated_deltas": calibrated_deltas,
        "merged_deltas": merged_deltas,
        "unmeasurable_keys": sorted(unmeasurable_keys),
    }


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--calibration", type=Path, required=True, help="path to <ts>-calibration directory")
    ap.add_argument("--prepared", type=Path, default=None, help="path to <ts>-prepared directory")
    ap.add_argument("--out", type=Path, default=None, help="directory to write calibration-summary.json & deltas.json")
    ap.add_argument("--allow-reg-mismatch", action="store_true",
                    help="dev-only: allow prepared/MANIFEST.json registration sha256 to differ from current REGISTRATION.md")
    ap.add_argument("--allow-dirty", action="store_true",
                    help="dev-only: allow prepared/MANIFEST.json with dirty git repos")
    args = ap.parse_args()

    res = analyze_calibration(
        args.calibration, args.prepared,
        allow_reg_mismatch=args.allow_reg_mismatch, allow_dirty=args.allow_dirty,
    )
    out_dir = args.out or args.calibration
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "calibration-summary.json").write_text(
        json.dumps(_sanitize_json(res), indent=2, allow_nan=False) + "\n"
    )
    reg = registration.load()
    (out_dir / "deltas.json").write_text(json.dumps(_sanitize_json({
        "schema": "anchoring.deltas/v1",
        "passed": res["passed"],
        "registration_sha256": reg.sha256,
        "source_calibration": args.calibration.name,
        "registered_keys": sorted(registration.delta_table(reg)),
        "unmeasurable_keys": res["unmeasurable_keys"],
        "deltas": res["merged_deltas"] if res["passed"] else {},
    }), indent=2, allow_nan=False) + "\n")
    print(f"calibrate: {'PASS' if res['passed'] else 'FAIL'} ({len(res['problems'])} problem(s), "
          f"{len(res['unmeasurable_keys'])} low-count unmeasurable) -> {out_dir}")
    for p in res["problems"]:
        print(f"  problem: {p}")
    return 0 if res["passed"] else 1


if __name__ == "__main__":
    sys.exit(main())
