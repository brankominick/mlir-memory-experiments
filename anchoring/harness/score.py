"""Score measured hardware anchoring runs against REGISTRATION.md.

Enforces R1-R7 validity gates (invalid runs are reported in full and never scored),
requires every scored cell to have a registered or calibrated delta (never borrowing
silently), and scores both the mechanical signal rule and cache-aware reasoned
predictions across primary (registered) and secondary (-O3, exploratory) arms.

Run from the repo root:
    python -m anchoring.harness.score --measured <dir> --deltas <deltas.json> [--prepared <dir>] [--out <dir>]
"""

from __future__ import annotations

import argparse
import csv
import json
import math
from pathlib import Path
import sys

from . import inputs, r_checks, registration, report, stats

SCHEMA = "anchoring.scores/v1"
MEASURE_TO_REG = {"wall_ns": "runtime", "l1d_ld_miss": "l1d_ld_miss"}

# Working-set cache regimes on Apple M3 P-core (L1D 128 KiB, L2 16 MiB).
SIZE_REGIME = {
    "M64_N96_K128": "L1",
    "M64_N96_K1024": "L2",
    "M64_N96_K8192": "L2",
    "M64_N96_K65536": "beyond-L2",
    "ROWS64_COLS96": "L1",
    "ROWS512_COLS768": "L2",
    "ROWS2048_COLS3072": "beyond-L2",
    "ROWS4096_COLS6144": "beyond-L2",
    "ROWS48_COLS80": "L1",
    "ROWS384_COLS640": "L2",
    "ROWS1536_COLS2560": "beyond-L2",
    "ROWS3072_COLS5120": "beyond-L2",
}


def _sanitize_json(obj):
    if isinstance(obj, float):
        return None if (math.isnan(obj) or math.isinf(obj)) else obj
    if isinstance(obj, dict):
        return {k: _sanitize_json(v) for k, v in obj.items()}
    if isinstance(obj, (list, tuple)):
        return [_sanitize_json(v) for v in obj]
    return obj


def load_deltas(
    deltas_path: Path | None,
    reg: registration.Registration,
    *,
    allow_reg_mismatch: bool = False,
) -> dict[str, float]:
    reg_deltas = registration.delta_table(reg)
    if deltas_path is None:
        return dict(reg_deltas)
    doc = json.loads(deltas_path.read_text())
    if doc.get("passed") is False:
        raise ValueError(f"{deltas_path}: calibration did not pass (passed=false); refusing to load deltas")
    delta_reg = doc.get("registration_sha256")
    if delta_reg and delta_reg != reg.sha256 and not allow_reg_mismatch:
        raise ValueError(
            f"{deltas_path}: registration_sha256 {delta_reg} != current {reg.sha256}"
        )
    merged = dict(doc["deltas"] if "deltas" in doc else doc)
    # Never allow a calibrated file to silently override locked REGISTRATION.md deltas.
    for key, val in reg_deltas.items():
        merged[key] = val
    return merged


def load_unmeasurable_keys(deltas_path: Path | None) -> set[str]:
    if deltas_path is None:
        return set()
    doc = json.loads(deltas_path.read_text())
    return set(doc.get("unmeasurable_keys", ()))


def _classify_cell(
        samples: list[dict],
        ref_vid: str,
        meas_vid: str,
        measure: str,
        delta_rel: float | None,
        *,
        keep,
        unmeasurable: bool = False,
    ) -> dict:
        ratios, d_filt, d_zero = stats.paired_log_ratios_detailed(
            samples, ref_vid, meas_vid, field=measure, keep=keep
        )
        all_dropped = sorted(d_filt + d_zero)
        eval_delta = 0.02 if (unmeasurable or delta_rel is None or math.isnan(delta_rel)) else delta_rel
        primary = stats.summarize(ratios, all_dropped, eval_delta, dropped_zero=d_zero)
        block_ci = stats.block_bootstrap_median_ci(ratios, block_size=6, level=stats.CI_LEVEL)
        if unmeasurable:
            return {
                **primary,
                "delta": None,
                "delta_rel": None,
                "outcome": "unmeasurable-low-count",
                "n_dropped_filter": len(d_filt),
                "n_dropped_zero": len(d_zero),
                "bonferroni_ci_level": stats.CI_LEVEL,
                "bonferroni_ci_log": list(primary["confidence_interval_log"]),
                "bonferroni_outcome": "unmeasurable-low-count",
                "block_ci_log": list(block_ci),
                "block_outcome": "unmeasurable-low-count",
            }
        return {
            **primary,
            "n_dropped_filter": len(d_filt),
            "n_dropped_zero": len(d_zero),
            "bonferroni_ci_level": stats.CI_LEVEL,
            "bonferroni_ci_log": list(primary["confidence_interval_log"]),
            "bonferroni_outcome": primary["outcome"],
            "block_ci_log": list(block_ci),
            "block_outcome": stats.classify(block_ci, eval_delta),
        }


def _apply_holm_bonferroni(
        cells: list[dict],
        samples_by_run: dict[str, list[dict]],
        *,
        fwer_resamples: int = stats.FWER_BOOTSTRAP_RESAMPLES,
    ) -> None:
        """Apply unified FWER controls (Bonferroni + step-down Holm-Bonferroni) using a single 100k bootstrap pass."""
        alpha = 1.0 - stats.CI_LEVEL
        pipelines = sorted({c["llvm_pipeline"] for c in cells})
        for lp in pipelines:
            scored = [c for c in cells if c["cell_scored"] and c["llvm_pipeline"] == lp]
            m = len(scored)
            if m == 0:
                continue

            bonf_level = 1.0 - alpha / m
            prepared = []
            for cell in scored:
                ratios, _, _ = stats.paired_log_ratios_detailed(
                    samples_by_run[cell["run"]], cell["ref_variant"], cell["meas_variant"],
                    field=cell["measure"], keep=r_checks.r3_keep,
                )
                medians = stats.bootstrap_medians(ratios, resamples=fwer_resamples)
                bonf_ci = stats.ci_from_medians(medians, bonf_level)
                cell["strict"]["bonferroni_ci_level"] = bonf_level
                cell["strict"]["bonferroni_ci_log"] = list(bonf_ci)
                cell["strict"]["bonferroni_outcome"] = stats.classify(bonf_ci, cell["delta_rel"])
                if lp == "primary":
                    pval, _ = stats.decisive_bootstrap_pvalue(medians, cell["delta_rel"])
                    prepared.append((pval, medians, cell))

            if lp != "primary":
                continue

            # Sort ascending by decisive p-value (strongest statistical evidence first).
            prepared.sort(key=lambda item: item[0])

            stopped = False
            for rank, (pval, medians, cell) in enumerate(prepared):
                alpha_k = alpha / (m - rank)
                level_k = 1.0 - alpha_k
                ci_k = stats.ci_from_medians(medians, level_k)
                outcome_k = stats.classify(ci_k, cell["delta_rel"])
                if stopped or pval > alpha_k or outcome_k == "inconclusive":
                    stopped = True
                    outcome_k = "inconclusive"
                cell["strict"]["holm_rank"] = rank + 1
                cell["strict"]["holm_pvalue"] = pval
                cell["strict"]["holm_ci_level"] = level_k
                cell["strict"]["holm_ci_log"] = list(ci_k)
                cell["strict"]["holm_outcome"] = outcome_k


def _tally(cells: list[dict], pred_key: str, outcome_field: str = "outcome", mode: str = "strict") -> dict:
    total = matches = mismatches = inconclusive = 0
    for c in cells:
        total += 1
        got = c[mode][outcome_field]
        want = c[pred_key]
        if got == "inconclusive":
            inconclusive += 1
        elif got == want:
            matches += 1
        else:
            mismatches += 1
    decisive = matches + mismatches
    return {
        "total": total,
        "decisive": decisive,
        "matches": matches,
        "mismatches": mismatches,
        "inconclusive": inconclusive,
        "match_rate_all": (matches / total) if total else 0.0,
        "match_rate_decisive": (matches / decisive) if decisive else 0.0,
    }


def score_measured(
    measured_dir: Path,
    *,
    deltas_path: Path | None = None,
    prepared_dir: Path | None = None,
    reg: registration.Registration | None = None,
    allow_reg_mismatch: bool = False,
    allow_dirty: bool = False,
) -> dict:
    explicit_reg = reg is not None
    reg = registration.load() if reg is None else reg
    corpus = inputs.load_corpus()
    kernels = inputs.load_kernels()
    llvm_pipelines = inputs.load_llvm_pipelines()
    deltas = load_deltas(deltas_path, reg, allow_reg_mismatch=allow_reg_mismatch)
    unmeasurable_keys = load_unmeasurable_keys(deltas_path)

    require_prepared = prepared_dir is not None
    prepared_manifest = None
    if prepared_dir and (prepared_dir / "MANIFEST.json").is_file():
        prepared_manifest = json.loads((prepared_dir / "MANIFEST.json").read_text())
    dylib_sums = r_checks.load_dylib_sums(prepared_dir)

    provenance_problems: list[str] = []
    if require_prepared and (prepared_manifest is None or dylib_sums is None):
        provenance_problems.append(
            f"--prepared directory {prepared_dir} missing MANIFEST.json or dylibs.SHA256SUMS"
        )
    if not explicit_reg and reg.sha256 != registration.REGISTRATION_SHA256:
        provenance_problems.append(
            f"REGISTRATION.md sha256 {reg.sha256} != pinned {registration.REGISTRATION_SHA256}"
        )
    if prepared_manifest is not None:
        prep_reg = (prepared_manifest.get("registration") or {}).get("sha256")
        if prep_reg and prep_reg != reg.sha256 and not allow_reg_mismatch:
            provenance_problems.append(
                f"prepared MANIFEST registration sha256 {prep_reg} != current {reg.sha256}"
            )
        if not allow_dirty:
            dirty_repos = [
                name for name, info in sorted((prepared_manifest.get("repos") or {}).items())
                if isinstance(info, dict) and info.get("dirty")
            ]
            if dirty_repos:
                provenance_problems.append(
                    f"prepared MANIFEST records dirty repo(s): {', '.join(dirty_repos)}"
                )

    reg_spans = {s.id: {c.size: c for c in s.cells} for s in reg.spans}
    sig_rows = {(r.span, r.size): r for r in reg.signal_rows}

    # Check every expected manifest run directory with R1-R7.
    run_checks: dict[str, dict] = {}
    samples_by_run: dict[str, list[dict]] = {}
    for m_name, klist in corpus.manifests.items():
        sizes = kernels[klist[0]].sizes
        for sz in sizes:
            label = inputs.size_label(sz)
            for lp in llvm_pipelines:
                rname = f"{m_name}-{label}-{lp}"
                rdir = measured_dir / rname
                if not rdir.is_dir():
                    run_checks[rname] = {
                        "run": rname, "valid": False, "failed": ["MISSING"],
                        "checks": [{"check": "MISSING", "verdict": "FAIL",
                                    "evidence": [], "failures": [f"missing directory {rname}"]}],
                    }
                    samples_by_run[rname] = []
                    continue
                run_checks[rname] = r_checks.check_run(
                    rdir, prepared_manifest=prepared_manifest, dylib_sums=dylib_sums,
                    require_prepared=require_prepared,
                )
                samples_by_run[rname] = (
                    stats.load_records(rdir / "samples.csv") if (rdir / "samples.csv").is_file() else []
                )

    cells: list[dict] = []
    missing_deltas: list[str] = []
    for span in corpus.spans:
        for sz in kernels[span.reference.kernel].sizes:
            label = inputs.size_label(sz)
            reg_cell = reg_spans[span.id][label]
            sig_row = sig_rows[(span.id, label)]
            for lp in llvm_pipelines:
                rname = f"{span.manifest}-{label}-{lp}"
                r_valid = run_checks[rname]["valid"]
                samples = samples_by_run[rname]
                for measure in corpus.measures:
                    dkey = f"{label}/{lp}/{measure}"
                    unmeasurable = dkey in unmeasurable_keys
                    delta_rel = deltas.get(dkey)
                    if unmeasurable:
                        delta_rel = None
                    elif delta_rel is None:
                        missing_deltas.append(dkey)
                        delta_rel = None
                    reg_attr = MEASURE_TO_REG[measure]
                    pred_reasoned = getattr(reg_cell, reg_attr)
                    pred_signal = getattr(sig_row, reg_attr)
                    # Invalid runs and low-count unmeasurable cells are reported, never scored.
                    has_delta = delta_rel is not None and not math.isnan(delta_rel)
                    cell_scored = bool(span.scored and r_valid and not unmeasurable and has_delta)
                    ref_vid = span.reference.variant_id()
                    meas_vid = span.measured.variant_id()
                    if samples and (has_delta or unmeasurable):
                        strict_res = _classify_cell(
                            samples, ref_vid, meas_vid, measure, delta_rel,
                            keep=r_checks.r3_keep, unmeasurable=unmeasurable,
                        )
                        noband_res = _classify_cell(
                            samples, ref_vid, meas_vid, measure, delta_rel,
                            keep=lambda _: True, unmeasurable=unmeasurable,
                        )
                    else:
                        empty = {
                            "n_rounds": 0, "n_dropped": 0, "n_dropped_filter": 0, "n_dropped_zero": 0,
                            "median_log_ratio": None, "ratio": None,
                            "confidence_interval_log": [None, None],
                            "confidence_interval_ratio": [None, None],
                            "delta": delta_rel, "delta_rel": delta_rel, "ci_level": stats.CI_LEVEL,
                            "outcome": "unmeasurable-low-count" if unmeasurable else "inconclusive",
                            "bonferroni_ci_level": stats.CI_LEVEL,
                            "bonferroni_ci_log": [None, None],
                            "bonferroni_outcome": "unmeasurable-low-count" if unmeasurable else "inconclusive",
                            "block_ci_log": [None, None],
                            "block_outcome": "unmeasurable-low-count" if unmeasurable else "inconclusive",
                        }
                        strict_res, noband_res = dict(empty), dict(empty)

                    cells.append({
                        "span": span.id,
                        "manifest": span.manifest,
                        "size": label,
                        "regime": SIZE_REGIME.get(label, "unknown"),
                        "llvm_pipeline": lp,
                        "measure": measure,
                        "run": rname,
                        "run_valid": r_valid,
                        "span_scored": span.scored,
                        "unmeasurable": unmeasurable,
                        "cell_scored": cell_scored,
                        "ref_variant": ref_vid,
                        "meas_variant": meas_vid,
                        "delta_rel": delta_rel,
                        "pred_signal_rule": pred_signal,
                        "pred_reasoned": pred_reasoned,
                        "strict": strict_res,
                        "noband": noband_res,
                    })

    _apply_holm_bonferroni(cells, samples_by_run)

    # Aggregate summaries per LLVM pipeline and cache regime (scored cells only!).
    summaries: dict[str, dict] = {}
    for lp in llvm_pipelines:
        lp_scored = [c for c in cells if c["llvm_pipeline"] == lp and c["cell_scored"]]
        by_regime = {}
        for regime in ("L1", "L2", "beyond-L2"):
            rcells = [c for c in lp_scored if c["regime"] == regime]
            by_regime[regime] = {
                "signal_rule": _tally(rcells, "pred_signal_rule"),
                "reasoned": _tally(rcells, "pred_reasoned"),
            }
        summaries[lp] = {
            "strict": {
                "signal_rule": _tally(lp_scored, "pred_signal_rule", "outcome", "strict"),
                "reasoned": _tally(lp_scored, "pred_reasoned", "outcome", "strict"),
            },
            "noband": {
                "signal_rule": _tally(lp_scored, "pred_signal_rule", "outcome", "noband"),
                "reasoned": _tally(lp_scored, "pred_reasoned", "outcome", "noband"),
            },
            "bonferroni": {
                "signal_rule": _tally(lp_scored, "pred_signal_rule", "bonferroni_outcome", "strict"),
                "reasoned": _tally(lp_scored, "pred_reasoned", "bonferroni_outcome", "strict"),
            },
            "block_bootstrap": {
                "signal_rule": _tally(lp_scored, "pred_signal_rule", "block_outcome", "strict"),
                "reasoned": _tally(lp_scored, "pred_reasoned", "block_outcome", "strict"),
            },
            "by_regime": by_regime,
        }
        if lp == "primary":
            summaries[lp]["holm"] = {
                "signal_rule": _tally(lp_scored, "pred_signal_rule", "holm_outcome", "strict"),
                "reasoned": _tally(lp_scored, "pred_reasoned", "holm_outcome", "strict"),
            }

    return {
        "schema": SCHEMA,
        "measured_dir": str(measured_dir),
        "registration_sha256": reg.sha256,
        "repos": (prepared_manifest.get("repos") if prepared_manifest else None),
        "all_runs_valid": all(v["valid"] for v in run_checks.values()),
        "provenance_problems": provenance_problems,
        "missing_deltas": sorted(set(missing_deltas)),
        "unmeasurable_keys": sorted(unmeasurable_keys),
        "run_checks": run_checks,
        "summaries": summaries,
        "cells": cells,
    }


def write_scores_csv(scores: dict, path: Path) -> None:
    fields = [
        "span", "size", "regime", "llvm_pipeline", "measure", "run_valid", "unmeasurable", "cell_scored",
        "delta_rel", "pred_signal_rule", "pred_reasoned",
        "ratio", "ci_lo", "ci_hi", "outcome", "noband_outcome",
        "holm_outcome", "bonferroni_outcome", "block_outcome",
        "n_rounds", "n_dropped_filter", "n_dropped_zero",
    ]
    with open(path, "w", newline="") as fh:
        w = csv.DictWriter(fh, fieldnames=fields)
        w.writeheader()
        for c in scores["cells"]:
            st = c["strict"]
            w.writerow({
                "span": c["span"],
                "size": c["size"],
                "regime": c["regime"],
                "llvm_pipeline": c["llvm_pipeline"],
                "measure": c["measure"],
                "run_valid": c["run_valid"],
                "unmeasurable": c["unmeasurable"],
                "cell_scored": c["cell_scored"],
                "delta_rel": c["delta_rel"],
                "pred_signal_rule": c["pred_signal_rule"],
                "pred_reasoned": c["pred_reasoned"],
                "ratio": st["ratio"],
                "ci_lo": st["confidence_interval_ratio"][0],
                "ci_hi": st["confidence_interval_ratio"][1],
                "outcome": st["outcome"],
                "noband_outcome": c["noband"]["outcome"],
                "holm_outcome": st.get("holm_outcome", ""),
                "bonferroni_outcome": st["bonferroni_outcome"],
                "block_outcome": st["block_outcome"],
                "n_rounds": st["n_rounds"],
                "n_dropped_filter": st["n_dropped_filter"],
                "n_dropped_zero": st["n_dropped_zero"],
            })


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--measured", type=Path, required=True, help="path to <ts>-measured directory")
    ap.add_argument("--deltas", type=Path, required=True, help="path to deltas.json from calibrate.py")
    ap.add_argument("--prepared", type=Path, default=None, help="path to <ts>-prepared directory")
    ap.add_argument("--out", type=Path, default=None, help="output directory (default: --measured)")
    ap.add_argument("--allow-reg-mismatch", action="store_true",
                    help="dev-only: allow prepared/MANIFEST.json registration sha256 to differ from current REGISTRATION.md")
    ap.add_argument("--allow-dirty", action="store_true",
                    help="dev-only: allow prepared/MANIFEST.json with dirty git repos")
    args = ap.parse_args()

    scores = score_measured(
        args.measured, deltas_path=args.deltas, prepared_dir=args.prepared,
        allow_reg_mismatch=args.allow_reg_mismatch, allow_dirty=args.allow_dirty,
    )
    out_dir = args.out or args.measured
    out_dir.mkdir(parents=True, exist_ok=True)
    (out_dir / "scores.json").write_text(
        json.dumps(_sanitize_json(scores), indent=2, allow_nan=False) + "\n"
    )
    write_scores_csv(scores, out_dir / "scores.csv")
    report.write_all(scores, out_dir)
    pprobs = scores.get("provenance_problems") or []
    print(f"score: all_runs_valid={scores['all_runs_valid']}, missing_deltas={len(scores['missing_deltas'])}, "
          f"provenance_problems={len(pprobs)} -> {out_dir}")
    for p in pprobs:
        print(f"  provenance problem: {p}")
    return 0 if scores["all_runs_valid"] and not scores["missing_deltas"] and not pprobs else 1


if __name__ == "__main__":
    sys.exit(main())
