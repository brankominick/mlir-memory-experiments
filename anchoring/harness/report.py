"""Markdown report generators for scored hardware anchoring results.

Writes:
  - report.md              Strict registered R1-R7 report (primary + secondary)
  - report-noband.md       Exploratory sensitivity view without R3 frequency filtering
  - report-sensitivity.md  Holm-Bonferroni, full Bonferroni, block-bootstrap, zero-drop audit,
                           and mechanical signal_rule vs. cache-aware breakdown by cache regime
"""

from __future__ import annotations

import math
from pathlib import Path


def _fmt_ratio(x: float | None) -> str:
    return "n/a" if (x is None or math.isnan(x)) else f"{x:.4f}×"


def _fmt_ci(ci: list[float | None]) -> str:
    if any(v is None or math.isnan(v) for v in ci):
        return "[n/a, n/a]"
    return f"[{ci[0]:.4f}, {ci[1]:.4f}]"


def _fmt_tally(t: dict) -> str:
    return (
        f"{t['matches']}/{t['total']} ({100.0 * t['match_rate_all']:.1f}% all; "
        f"{t['matches']}/{t['decisive']} = {100.0 * t['match_rate_decisive']:.1f}% decisive; "
        f"{t['inconclusive']} inconclusive)"
    )


def render_primary_report(scores: dict, mode: str = "strict", title: str | None = None) -> str:
    heading = title or ("Hardware Anchoring Report (Strict: R1–R7)"
                        if mode == "strict" else "Hardware Anchoring Report (Exploratory: No Frequency Band)")
    pprobs = scores.get("provenance_problems") or []
    lines = [
        f"# {heading}",
        "",
        f"- **Measured dir:** `{scores['measured_dir']}`",
        f"- **REGISTRATION.md sha256:** `{scores['registration_sha256']}`",
        f"- **All runs valid (R1–R7):** `{scores['all_runs_valid']}`",
        f"- **Provenance problems:** `{len(pprobs)}`",
        f"- **Low-count unmeasurable `l1d_ld_miss` keys (reported, not scored):** `{len(scores.get('unmeasurable_keys', ())) }`",
        "",
    ]
    if pprobs:
        lines += ["## Provenance Problems", ""]
        for p in pprobs:
            lines.append(f"- {p}")
        lines.append("")
    lines += [
        "## Run Validity (R1–R7)",
        "",
        "| Run | Valid | Failed Checks |",
        "|---|---|---|",
    ]
    for rname, rc in sorted(scores["run_checks"].items()):
        lines.append(f"| `{rname}` | {'PASS' if rc['valid'] else 'FAIL'} | {', '.join(rc['failed']) or 'none'} |")

    lines += ["", "## Aggregate Summary (Scored Cells Only)", ""]
    for lp, summ in scores["summaries"].items():
        tag = "registered" if lp == "primary" else "exploratory `-O3`"
        lines.append(f"### LLVM Pipeline: `{lp}` ({tag})")
        lines.append("")
        lines.append(f"- **Mechanical `signal_rule`:** {_fmt_tally(summ[mode]['signal_rule'])}")
        lines.append(f"- **Cache-aware reasoned:** {_fmt_tally(summ[mode]['reasoned'])}")
        lines.append("")

    for lp in scores["summaries"]:
        lines += [
            f"## Per-Cell Results: `{lp}`",
            "",
            "| Span | Size | Regime | Measure | Scored | δ | Signal Pred | Reasoned Pred | Ratio | 95% CI | Outcome |",
            "|---|---|---|---|---|---:|---|---|---:|---|---|",
        ]
        for c in scores["cells"]:
            if c["llvm_pipeline"] != lp:
                continue
            st = c[mode]
            d_val = c["delta_rel"]
            d_str = "low-count" if c.get("unmeasurable") else (
                "n/a" if (d_val is None or math.isnan(d_val)) else f"{100.0 * d_val:.2f}%"
            )
            scored_str = "yes" if c["cell_scored"] else ("no (low-count)" if c.get("unmeasurable") else "no")
            lines.append(
                f"| `{c['span']}` | `{c['size']}` | {c['regime']} | `{c['measure']}` | "
                f"{scored_str} | {d_str} | `{c['pred_signal_rule']}` | "
                f"`{c['pred_reasoned']}` | {_fmt_ratio(st['ratio'])} | "
                f"{_fmt_ci(st['confidence_interval_ratio'])} | `{st['outcome']}` |"
            )
        lines.append("")
    return "\n".join(lines) + "\n"


def render_sensitivity_report(scores: dict) -> str:
    lines = [
        "# Hardware Anchoring Sensitivity Report",
        "",
        "Compares the registered per-cell 95% i.i.d. bootstrap against Holm-Bonferroni, full Bonferroni, "
        "block bootstrap (block size 6), and cache-regime breakdowns.",
        "",
        "## Multiple-Testing & Autocorrelation Sensitivity (Scored Cells)",
        "",
    ]
    for lp, summ in scores["summaries"].items():
        lines.append(f"### `{lp}`")
        lines.append("")
        lines.append("| Estimator | Mechanical `signal_rule` | Cache-Aware Reasoned |")
        lines.append("|---|---|---|")
        lines.append(f"| Registered 95% i.i.d. | {_fmt_tally(summ['strict']['signal_rule'])} | {_fmt_tally(summ['strict']['reasoned'])} |")
        if "holm" in summ:
            lines.append(f"| Holm-Bonferroni (FWER 0.05) | {_fmt_tally(summ['holm']['signal_rule'])} | {_fmt_tally(summ['holm']['reasoned'])} |")
        lines.append(f"| Full Bonferroni (FWER 0.05) | {_fmt_tally(summ['bonferroni']['signal_rule'])} | {_fmt_tally(summ['bonferroni']['reasoned'])} |")
        lines.append(f"| Block bootstrap (b=6) | {_fmt_tally(summ['block_bootstrap']['signal_rule'])} | {_fmt_tally(summ['block_bootstrap']['reasoned'])} |")
        lines.append("")
        lines.append(f"#### Breakdown by Cache Regime (`{lp}`, strict)")
        lines.append("")
        lines.append("| Regime | Mechanical `signal_rule` | Cache-Aware Reasoned |")
        lines.append("|---|---|---|")
        for regime in ("L1", "L2", "beyond-L2"):
            reg_s = summ["by_regime"][regime]
            lines.append(f"| {regime} | {_fmt_tally(reg_s['signal_rule'])} | {_fmt_tally(reg_s['reasoned'])} |")
        lines.append("")

    # Audit any cell where sensitivity estimators disagree or zero-count rounds were dropped.
    diffs = []
    zero_drops = []
    for c in scores["cells"]:
        if not c["cell_scored"]:
            continue
        st = c["strict"]
        if st["n_dropped_zero"] > 0:
            zero_drops.append(c)
        outcomes = {st["outcome"], st["bonferroni_outcome"], st["block_outcome"]}
        if "holm_outcome" in st:
            outcomes.add(st["holm_outcome"])
        if len(outcomes) > 1:
            diffs.append(c)

    lines += ["## Cells Differing Under Sensitivity Adjustments", ""]
    if not diffs:
        lines.append("None — all scored cells keep the same classification across i.i.d., Holm, Bonferroni, and block bootstrap.")
    else:
        lines += [
            "| Pipeline | Span | Size | Measure | Registered | Holm | Bonferroni | Block (b=6) |",
            "|---|---|---|---|---|---|---|---|",
        ]
        for c in diffs:
            st = c["strict"]
            lines.append(
                f"| `{c['llvm_pipeline']}` | `{c['span']}` | `{c['size']}` | `{c['measure']}` | "
                f"`{st['outcome']}` | `{st.get('holm_outcome', 'n/a')}` | `{st['bonferroni_outcome']}` | `{st['block_outcome']}` |"
            )

    lines += ["", "## Zero-Count Drop Audit", ""]
    if not zero_drops:
        lines.append("No scored cell dropped any round due to zero counter counts.")
    else:
        for c in zero_drops:
            lines.append(
                f"- `{c['llvm_pipeline']}` `{c['span']}` `{c['size']}` `{c['measure']}`: "
                f"{c['strict']['n_dropped_zero']} zero-count round(s) dropped"
            )
    return "\n".join(lines) + "\n"


def write_all(scores: dict, out_dir: Path) -> None:
    (out_dir / "report.md").write_text(render_primary_report(scores, mode="strict"))
    (out_dir / "report-noband.md").write_text(render_primary_report(scores, mode="noband"))
    (out_dir / "report-sensitivity.md").write_text(render_sensitivity_report(scores))
