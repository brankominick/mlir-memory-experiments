"""The batch report: validation verdicts, then the registered predictions scored.

Scoring reads the predictions from the verbatim registration (registration.py maps its
terms) and the measurements from each registered run's records.jsonl. A cell's measured
value is the sign of the record's delta for that measure. For the probe measures it is
"n/a" when the delta is null, which attrib-opt writes when the probe is not "ok" on one
side of the boundary or both: the registration's meaning of n/a. A cell is a hit when the
prediction equals the measured sign.

Validity is separate from accuracy. The batch is VALID when every clean validation run
passed V1-V7 with every negative control tripped, every fault and configuration control
tripped its designated check, every registered run passed V1-V7, and every registered pass
was found exactly once. A wrong prediction never makes a batch invalid.

Two further sections are reported but not scored: the ordering pairs (the registration's
preamble expects a null ordering effect; that is not a table cell), and the exploratory
boundaries (passes with no prediction).
"""

from __future__ import annotations

from collections import defaultdict
from itertools import combinations
import json
from pathlib import Path

from . import artifacts as a
from . import checks, registration

R = registration


def sign(value: int) -> str:
    return "+" if value > 0 else "-" if value < 0 else "0"


def _measured(rec: dict, m: R.Measure) -> tuple[str, int | None]:
    delta = rec["delta"][m.source]
    if delta is None:
        return R.NOT_MEASURABLE, None
    return sign(delta[m.field]), delta[m.field]


def _ok_records(run_dir: Path) -> list[dict]:
    _, records = a.read_records((run_dir / a.RECORDS).read_text())
    return [r for r in records if isinstance(r, dict) and set(r) == checks.RECORD_KEYS and r["status"] == "ok"]


def score(records: list[dict], section: R.Section) -> dict:
    by_key = defaultdict(list)
    for rec in records:
        by_key[a.pass_key(rec)].append(rec)
    rows, errors = [], []
    for row in section.rows:
        found = by_key.get(row.pass_key, [])
        if len(found) != 1:
            errors.append(f"{row.pass_key}: {len(found)} records, expected exactly 1")
            continue
        rec = found[0]
        cells = []
        for m in R.MEASURES:
            measured, value = _measured(rec, m)
            predicted = row.cells[m.field]
            cells.append({"measure": m.column, "field": m.field, "predicted": predicted, "measured": measured,
                          "value": value, "hit": predicted == measured})
        rows.append({"pass": row.pass_key, "seq": rec["seq"],
                     "probe_status": {s: rec[s]["probe_result"]["status"] for s in ("before", "after")},
                     "cells": cells})
    registered = {row.pass_key for row in section.rows}
    exploratory = []
    for rec in records:
        key = a.pass_key(rec)
        if key in registered:
            continue
        exploratory.append({"pass": key, "seq": rec["seq"],
                            **{m.field: _measured(rec, m)[1] for m in R.MEASURES},
                            "probe_status": {s: rec[s]["probe_result"]["status"] for s in ("before", "after")}})
    return {"rows": rows, "errors": errors, "exploratory": exploratory}


def _tally(scored: list[dict]) -> dict:
    def _empty():
        return {"hits": 0, "cells": 0, "directional_hits": 0, "directional_cells": 0,
                "na_hits": 0, "na_cells": 0}

    t = {m.field: _empty() for m in R.MEASURES}
    for s in scored:
        for row in s["score"]["rows"]:
            for c in row["cells"]:
                bucket = t[c["field"]]
                bucket["cells"] += 1
                bucket["hits"] += int(c["hit"])
                if c["predicted"] == R.NOT_MEASURABLE:
                    bucket["na_cells"] += 1
                    bucket["na_hits"] += int(c["hit"])
                else:
                    bucket["directional_cells"] += 1
                    bucket["directional_hits"] += int(c["hit"])
    t["all"] = {
        k: sum(v[k] for v in t.values())
        for k in ("hits", "cells", "directional_hits", "directional_cells", "na_hits", "na_cells")
    }
    return t


def _end_state(records: list[dict], keys: set[str]) -> dict | None:
    matching = [r for r in records if a.pass_key(r) in keys]
    if not matching:
        return None
    last = max(matching, key=lambda r: r["seq"])
    after = last["after"]
    probe = after["probe_result"]
    return {"after_pass": a.pass_key(last),
            **{v: after["summary"][v] for v in (*checks.VOLUMES, "linalg_tensor_ops")},
            "probe_status": probe["status"],
            **{f: probe.get(f) for f in ("num_buffer_alloc", "num_tensor_out_of_place")}}


def ordering(scored: list[dict], combos: list) -> list[dict]:
    """Pairs of registered combinations on the same kernel whose registered passes are the
    same set in a different order."""
    by_id = {s["combo"]: s for s in scored}
    out = []
    for c1, c2 in combinations(combos, 2):
        if c1.kernel != c2.kernel or sorted(c1.registered) != sorted(c2.registered) or c1.registered == c2.registered:
            continue
        if c1.id not in by_id or c2.id not in by_id:
            continue
        entry = {"pair": [c1.id, c2.id], "passes": sorted(c1.registered)}
        for c in (c1, c2):
            s = by_id[c.id]
            cum = {}
            for m in R.MEASURES:
                vals = [cell["value"] for row in s["score"]["rows"] for cell in row["cells"] if cell["field"] == m.field]
                cum[m.field] = None if any(v is None for v in vals) else sum(vals)
            entry[c.id] = {"cumulative_delta": cum, "end_state": _end_state(s["records"], set(c.registered))}
        a1, a2 = entry[c1.id], entry[c2.id]
        entry["same_cumulative_delta"] = a1["cumulative_delta"] == a2["cumulative_delta"]
        e1, e2 = a1["end_state"], a2["end_state"]
        entry["same_end_state"] = (
            e1 is not None and e2 is not None
            and {k: v for k, v in e1.items() if k != "after_pass"}
                == {k: v for k, v in e2.items() if k != "after_pass"}
        )
        out.append(entry)
    return out


def _fmt(v) -> str:
    return "null" if v is None else f"{v:+,}" if isinstance(v, int) and v else str(v)


def _markdown(doc: dict) -> str:
    L = [f"# Attribution report {doc['timestamp']}", "",
         f"**Batch: {'VALID' if doc['valid'] else 'INVALID'}.** "
         + ("Validation behaved and every registered run passed V1-V7." if doc["valid"]
            else "See the problems below."), ""]
    if doc["problems"]:
        L += ["Problems:", *[f"- {p}" for p in doc["problems"]], ""]
    p = doc["provenance"]
    L += ["## Provenance", "",
          f"- Registration: `{p['registration']['source']}`, sha256 `{p['registration']['sha256']}`"
          f" ({'the registered document' if p['registration']['sha256'] == R.SHA256 else 'NOT the registered document'})",
          f"- Layout preset `{p['layout']}`; probe pipeline `{p['probe_pipeline']}`",
          f"- LLVM pin: `{p.get('pin', {}).get('toolpaths')}` (options.yaml `{p.get('pin', {}).get('options_yaml')}`)",
          *[f"- Repo `{r}`: `{st.get('commit')}` ({'DIRTY' if st.get('dirty') else 'clean'})"
            for r, st in (p.get("repos") or {}).items()],
          *[f"- `{n}`: `{t['path']}`, sha256 `{t['sha256']}`" for n, t in p["tools"].items()], ""]

    L += ["## Validation", "",
          "Validation runs use the validation kernels only, and this section reports check verdicts, not deltas.", "",
          "| run | kind | " + " | ".join(checks.CHECKS) + " | controls tripped | outcome |",
          "|---|---|" + "---|" * len(checks.CHECKS) + "---|---|"]
    for v in doc["validation"]:
        verdicts = " | ".join(v["verdicts"][c] for c in checks.CHECKS)
        ctl = f"{v['controls_tripped']}/{v['controls_applicable']}"
        if v["designated"]:
            d = v["designated"]
            outcome = f"{d['check']} {'tripped' if d['tripped'] else '**not tripped**'}"
        else:
            outcome = "clean" if v["clean"] else "**not clean**"
        L.append(f"| `{v['run']}` | {v['kind']}{' `' + v['fault'] + '`' if v['fault'] else ''} | {verdicts} | {ctl} | {outcome} |")
    L += ["", "Checks: " + "; ".join(f"**{c}** {t}" for c, t in checks.TITLES.items()) + ".", ""]

    if not doc["registered"]:
        L += ["## Registered predictions", "", "No registered runs in this batch.", ""]
        return "\n".join(L)
    t = doc["tally"]
    L += ["## Registered predictions", "",
          "Measured = the sign of the record's delta at that pass's boundary; `n/a` = the probe is not ok on "
          "at least one side. Values are the deltas themselves.", "",
          "| measure | directional (`+`/`-`/`0`) | `n/a` | total |", "|---|---|---|---|",
          *[f"| {m.column} | {t[m.field]['directional_hits']}/{t[m.field]['directional_cells']} "
            f"| {t[m.field]['na_hits']}/{t[m.field]['na_cells']} "
            f"| {t[m.field]['hits']}/{t[m.field]['cells']} |" for m in R.MEASURES],
          f"| all | {t['all']['directional_hits']}/{t['all']['directional_cells']} "
          f"| {t['all']['na_hits']}/{t['all']['na_cells']} "
          f"| {t['all']['hits']}/{t['all']['cells']} |", ""]
    for s in doc["registered"]:
        L += [f"### {s['combo']}", "",
              f"Run `{s['run']}`: checks {'clean' if s['clean'] else '**not clean**: ' + ', '.join(s['failed'])}.", ""]
        if s["score"]["errors"]:
            L += [f"- **{e}**" for e in s["score"]["errors"]] + [""]
        L += ["| pass | measure | predicted | measured | value | hit |", "|---|---|---|---|---|---|"]
        for row in s["score"]["rows"]:
            for c in row["cells"]:
                L.append(f"| `{row['pass']}` | {c['measure']} | `{c['predicted']}` | `{c['measured']}` | "
                         f"{_fmt(c['value'])} | {'yes' if c['hit'] else '**no**'} |")
        status = [f"`{r['pass']}` before {r['probe_status']['before']}, after {r['probe_status']['after']}"
                  for r in s["score"]["rows"] if set(r["probe_status"].values()) != {"ok"}]
        if status:
            L += ["", "Probe status where not ok: " + "; ".join(status) + "."]
        L.append("")

    L += ["## Ordering pairs (not scored)", "",
          "The registration's preamble registers the ordering pairs with a null ordering effect expected. That is "
          "not a table cell, so it is reported here and not scored: the summed deltas of the two registered passes, "
          "and the state after the later of them.", ""]
    for o in doc["ordering"]:
        c1, c2 = o["pair"]
        L += [f"- `{c1}` vs `{c2}`: summed deltas {'equal' if o['same_cumulative_delta'] else '**differ**'} "
              f"({o[c1]['cumulative_delta']} vs {o[c2]['cumulative_delta']}); end state "
              f"{'equal' if o['same_end_state'] else '**differs**'} ({o[c1]['end_state']} vs {o[c2]['end_state']})"]
    L += ["", "## Exploratory boundaries (not predicted)", "",
          "| combination | seq | pass | Δ noncontig_volume | Δ num_buffer_alloc | Δ num_tensor_out_of_place | probe before/after |",
          "|---|---|---|---|---|---|---|"]
    for s in doc["registered"]:
        for e in s["score"]["exploratory"]:
            L.append(f"| {s['combo']} | {e['seq']} | `{e['pass']}` | {_fmt(e['noncontig_volume'])} | "
                     f"{_fmt(e['num_buffer_alloc'])} | {_fmt(e['num_tensor_out_of_place'])} | "
                     f"{e['probe_status']['before']}/{e['probe_status']['after']} |")
    L.append("")
    return "\n".join(L)


def write(results: Path, timestamp: str, run_dirs: list[Path], reg: R.Registration, combos: list) -> dict:
    problems, validation, registered = [], [], []
    tools_seen = set()
    repos_seen = set()
    pins_seen = set()
    first_manifest = None
    for rd in run_dirs:
        m = json.loads((rd / a.MANIFEST).read_text())
        c = json.loads((rd / a.CHECKS).read_text())
        first_manifest = first_manifest or m
        tools_seen.add(json.dumps(m["tools"], sort_keys=True))
        repos_seen.add(json.dumps(m.get("repos"), sort_keys=True))
        pins_seen.add(json.dumps(m.get("pin"), sort_keys=True))
        failed = [r["check"] for r in c["results"] if r["verdict"] in ("FAIL", "ERROR")]
        if m["kind"] != "registered":
            applicable = [r for r in c["results"] if r["verdict"] != "N/A"]
            v = {"run": rd.name, "kind": m["kind"], "fault": m["fault"], "clean": c["clean"],
                 "designated": c.get("designated"), "failed": failed,
                 "verdicts": {r["check"]: r["verdict"] for r in c["results"]},
                 "controls_tripped": sum(bool(r["control"]["tripped"]) for r in applicable),
                 "controls_applicable": len(applicable)}
            ok = v["clean"] if v["designated"] is None else v["designated"]["tripped"]
            if not ok:
                problems.append(f"validation run {rd.name} did not behave")
            validation.append(v)
            continue
        section = reg.sections[m["combo"]]
        records = _ok_records(rd)
        s = {"combo": m["combo"], "run": rd.name, "clean": c["clean"], "failed": failed,
             "score": score(records, section), "records": records}
        if not s["clean"]:
            problems.append(f"registered run {rd.name} failed {failed or 'a negative control'}")
        problems += [f"{m['combo']}: {e}" for e in s["score"]["errors"]]
        registered.append(s)
    if len(tools_seen) > 1:
        problems.append("runs in this batch used different tool binaries")
    if len(repos_seen) > 1:
        problems.append("runs in this batch had different git repo states")
    if len(pins_seen) > 1:
        problems.append("runs in this batch had different LLVM pins")
    dirty_repos = sorted(r for r, st in (first_manifest.get("repos") or {}).items() if st.get("dirty"))
    if dirty_repos:
        problems.append(f"batch ran on dirty git working tree(s): {', '.join(dirty_repos)}")
    if reg.sha256 != R.SHA256:
        problems.append("the registration copy is not the registered document")
    if not any(v["kind"] == "validation" for v in validation):
        problems.append("no validation runs in this batch")

    doc = {
        "schema": "attribution.report/v1",
        "timestamp": timestamp,
        "valid": not problems,
        "problems": problems,
        "provenance": {"registration": {"source": first_manifest["registration"]["source"], "sha256": reg.sha256},
                       "layout": first_manifest["layout"], "probe_pipeline": first_manifest["probe_pipeline"],
                       "pin": first_manifest.get("pin"),
                       "repos": first_manifest.get("repos"),
                       "tools": first_manifest["tools"]},
        "validation": validation,
        "registered": [{k: v for k, v in s.items() if k != "records"} for s in registered],
        "tally": _tally(registered),
        "ordering": ordering(registered, combos),
    }
    name = f"{timestamp}-report"
    for ext, text in (("json", json.dumps(doc, indent=2) + "\n"), ("md", _markdown(doc))):
        with open(results / f"{name}.{ext}", "x") as fh:
            fh.write(text)
    for ext in ("json", "md"):
        (results / f"{name}.{ext}").chmod(0o444)
    return {
        "file": name, "valid": doc["valid"], "problems": doc["problems"],
        "registered": [s["combo"] for s in registered],
    }
