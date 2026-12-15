"""Validity checks V1-V7 on one attribution run, each paired with a negative control.

What each check protects (attrib-opt's observer contract):
  V1  run integrity: every invocation exited 0; the header records what the harness asked
      for (and, outside the map-only control, the registration's settings); every record is
      a paired "ok" record; each delta equals after minus before.
  V2  adaptors are filtered: no record belongs to a pass adaptor.
  V3  completeness: exactly one record per pass execution, in execution order. The witness
      is stock mlir-opt's IR printing on the same input and pipeline, plus the hand-derived
      record list for validation kernels.
  V4  the observer is transparent: attrib-opt's output IR is byte-identical to stock
      mlir-opt's for the same input and pipeline.
  V5  the probe runs on a clone: the IR at every pass boundary in attrib-opt is byte-identical
      to stock mlir-opt's at the same boundary. The traced invocation that prints it must
      produce the same records as the measured one (timing aside).
  V6  the probe measures what stock One-Shot Bufferize does: at every boundary, the probe's
      status and statistics equal stock mlir-opt running the probe pipeline on that
      boundary's module.
  V7  tiling invariance (the registration's V7): at transform-interpreter:tile_matmul the
      linalg ops keep their per-operand verdicts and innermost coefficients and their total
      weight, so the three volumes do not change. For a validation kernel, both sides also
      equal the hand-derived expectations.

Each check also runs against a deliberately broken copy of the same evidence (its negative
control), which must make it FAIL. The faults built into attrib-opt (--attrib-fault) are the
end-to-end controls: each one must make its designated check FAIL on a validation kernel.
"""

from __future__ import annotations

import copy
import dataclasses
from collections import Counter

from . import artifacts, registration

SCHEMA = "attrib.run/v1"
# OpToOpPassAdaptor's Pass::getName() (Pass.h: PassWrapper -> llvm::getTypeName).
ADAPTOR = "mlir::detail::OpToOpPassAdaptor"
RECORD_KEYS = {"pass", "anchor", "seq", "status", "ir_changed", "before", "after", "delta"}
TIMING_KEYS = {"probe_ms"}
VOLUMES = ("noncontig_volume", "contig_volume", "invariant_volume")
# Record probe fields -> OneShotBufferizePass statistics (Bufferization Passes.td at the pin).
PROBE_STATS = {"num_buffer_alloc": "num-buffer-alloc",
               "num_tensor_in_place": "num-tensor-in-place",
               "num_tensor_out_of_place": "num-tensor-out-of-place"}
TILE_STEP = "transform-interpreter:tile_matmul"

TITLES = {
    "V1": "run integrity: header as requested, every record paired and ok, delta = after - before",
    "V2": "no record for a pass adaptor",
    "V3": "one record per pass execution, in order",
    "V4": "output IR byte-identical to stock mlir-opt",
    "V5": "IR at every boundary byte-identical to stock mlir-opt (probe on a clone)",
    "V6": "probe equals stock One-Shot Bufferize at every boundary",
    "V7": "tile_matmul preserves verdicts, coefficients and total weight",
}
# fault -> (designated check, validation kernel it runs on)
FAULTS = {
    "no-adaptor-filter": ("V2", "two_funcs.mlir"),
    "drop-record": ("V3", "matmul_plain.mlir"),
    "mutate": ("V4", "matmul_plain.mlir"),
    "probe-original": ("V5", "matmul_plain.mlir"),
    "weight-no-loops": ("V7", "matmul_plain.mlir"),
}
# End-to-end controls that are configurations, not faults: name -> (check, kernel, follow_slice_chain)
CONFIG_CONTROLS = {
    "map-only": ("V7", "matmul_plain.mlir", False),
}


class Result:
    def __init__(self, check: str):
        self.check = check
        self.title = TITLES[check]
        self.verdict: str | None = None      # PASS | FAIL | N/A
        self.evidence: list[str] = []
        self.failures: list[str] = []
        self.control: dict | None = None

    def evid(self, msg: str) -> None:
        self.evidence.append(msg)

    def fail(self, msg: str) -> None:
        self.failures.append(msg)

    def not_applicable(self, why: str) -> Result:
        self.verdict = "N/A"
        self.evidence.append(why)
        return self

    def complete(self) -> Result:
        if self.verdict is None:
            self.verdict = "FAIL" if self.failures else "PASS"
        return self

    def to_json(self) -> dict:
        return {"check": self.check, "title": self.title, "verdict": self.verdict,
                "evidence": self.evidence, "failures": self.failures, "control": self.control}


# --- helpers ---------------------------------------------------------------------------

def _paired(d) -> list:
    """Records that are well-formed pass records (V1 reports the rest)."""
    return [r for r in d.records if isinstance(r, dict) and set(r) == RECORD_KEYS]


def _record_key(r: dict) -> tuple:
    return (r["pass"]["name"], r["pass"]["argument"], r["anchor"]["op"], r["anchor"].get("symbol"))


def _strip_timing(obj):
    if isinstance(obj, dict):
        return {k: _strip_timing(v) for k, v in obj.items() if k not in TIMING_KEYS}
    if isinstance(obj, list):
        return [_strip_timing(v) for v in obj]
    return obj


def _first_line_diff(a: str, b: str) -> str:
    la, lb = a.splitlines(), b.splitlines()
    for i, (x, y) in enumerate(zip(la, lb), start=1):
        if x != y:
            return f"line {i}: {x!r} vs {y!r}"
    return f"line {min(len(la), len(lb)) + 1}: one side ends ({len(la)} vs {len(lb)} lines)"


def _delta_problems(r: dict) -> list[str]:
    out = []
    b, a, dl = r["before"], r["after"], r["delta"]
    if not isinstance(dl, dict) or set(dl) != {"summary", "probe_result"}:
        return [f"delta keys {sorted(dl) if isinstance(dl, dict) else dl!r}, expected ['probe_result', 'summary']"]
    missing = [v for v in VOLUMES if v not in dl["summary"]]
    if missing:
        out.append(f"delta.summary lacks {missing}")
    for k, v in dl["summary"].items():
        if k not in a["summary"] or k not in b["summary"]:
            out.append(f"delta.summary.{k} has no counterpart in before/after")
        elif v != a["summary"][k] - b["summary"][k]:
            out.append(f"delta.summary.{k} is not after - before")
    both_ok = b["probe_result"]["status"] == "ok" and a["probe_result"]["status"] == "ok"
    if both_ok:
        if dl["probe_result"] is None:
            out.append("delta.probe_result is null although both probes are ok")
        else:
            for k in ("num_buffer_alloc", "num_tensor_out_of_place"):
                if k not in dl["probe_result"]:
                    out.append(f"delta.probe_result lacks {k}")
            for k, v in dl["probe_result"].items():
                if k not in a["probe_result"] or k not in b["probe_result"]:
                    out.append(f"delta.probe_result.{k} has no counterpart in before/after")
                elif v != a["probe_result"][k] - b["probe_result"][k]:
                    out.append(f"delta.probe_result.{k} is not after - before")
    elif dl["probe_result"] is not None:
        out.append("delta.probe_result is set although a probe is not ok")
    return out


def _operands(op: dict) -> tuple:
    return tuple((o["operand"], o["verdict"], o["innermost_coeff"]) for o in op["operands"])


def _groups(ops: list) -> dict:
    """(op name, per-operand (index, verdict, coefficient)) -> total weight."""
    g: Counter = Counter()
    for op in ops:
        g[(op["op"], _operands(op))] += op["weight"]
    return dict(g)


def _op_view(op: dict) -> dict:
    return {"op": op["op"], "iteration_volume": op["iteration_volume"],
            "enclosing_trips": list(op["enclosing_trips"]), "weight": op["weight"],
            "operands": [list(t) for t in _operands(op)]}


# --- checks ----------------------------------------------------------------------------

def v1(d) -> Result:
    r = Result("V1")
    m = d.manifest
    for name, inv in m["invocations"].items():
        if inv["exit_code"] != 0:
            r.fail(f"{name} exited {inv['exit_code']}")
    if m["pin"]["options_yaml"] != m["pin"]["toolpaths"]:
        r.fail(f"options.yaml pin {m['pin']['options_yaml']} != toolpaths pin {m['pin']['toolpaths']}")
    h = d.header
    if not isinstance(h, dict) or h.get("schema") != SCHEMA:
        r.fail(f"first line is not an {SCHEMA} header")
        return r.complete()
    asked = {"probe": True, "probe_pipeline": m["probe_pipeline"], "fault": m["fault"]}
    for k, v in asked.items():
        if h.get(k) != v:
            r.fail(f"header {k} = {h.get(k)!r}, asked for {v!r}")
    opts = h.get("prediction_options", {})
    if opts.get("follow_slice_chain") != m["follow_slice_chain"]:
        r.fail(f"header follow_slice_chain = {opts.get('follow_slice_chain')!r}, asked for {m['follow_slice_chain']!r}")
    if m["kind"] != "control":
        if opts != registration.PREDICTION_OPTIONS:
            r.fail(f"prediction_options {opts} differ from the registration's {registration.PREDICTION_OPTIONS}")
        if m["layout"] != registration.LAYOUT:
            r.fail(f"layout {m['layout']!r}, the registration's probe uses {registration.LAYOUT!r}")
    for k in ("metric", "metric_footprint"):
        if not h.get(k):
            r.fail(f"header has no {k} definition")
    if not d.records:
        r.fail("no records after the header")
    for i, rec in enumerate(d.records):
        if not isinstance(rec, dict) or set(rec) != RECORD_KEYS or rec.get("status") != "ok":
            status = rec.get("status") if isinstance(rec, dict) else rec
            r.fail(f"line {i + 2}: not a paired ok record (status {status!r})")
            continue
        for p in _delta_problems(rec):
            r.fail(f"record seq {rec['seq']}: {p}")
    r.evid(f"{len(d.records)} records; header schema {SCHEMA}; probe pipeline as asked; "
           f"prediction_options {opts}; fault {h.get('fault')!r}")
    return r.complete()


def v2(d) -> Result:
    r = Result("V2")
    recs = _paired(d)
    if not recs:
        r.fail("no records to inspect")
    for rec in recs:
        if rec["pass"]["name"] == ADAPTOR or not rec["pass"]["argument"]:
            r.fail(f"record seq {rec['seq']}: pass {rec['pass']['name']!r} argument {rec['pass']['argument']!r}")
    anchors = Counter(rec["anchor"]["op"] for rec in recs)
    nested = any(op != "builtin.module" for op in anchors)
    r.evid(f"{len(recs)} records, anchored at {dict(anchors)}; pipeline {'nests' if nested else 'does not nest'} "
           f"passes below the module")
    return r.complete()


def v3(d) -> Result:
    r = Result("V3")
    recs = _paired(d)
    seqs = [rec["seq"] for rec in recs]
    if seqs != list(range(len(recs))):
        r.fail(f"seq values {seqs}, expected 0..{len(recs) - 1} in order")
    if d.stock_dumps is None:
        r.fail(f"stock IR dumps unreadable: {d.dump_errors.get('stock')}")
    else:
        stock = [x.key() for x in d.stock_dumps if x.when == "After"]
        mine = [_record_key(rec) for rec in recs]
        if mine != stock:
            i = next((i for i, (a, b) in enumerate(zip(mine, stock)) if a != b), min(len(mine), len(stock)))
            r.fail(f"records and stock pass executions differ at position {i}: "
                   f"{mine[i] if i < len(mine) else 'end'} vs {stock[i] if i < len(stock) else 'end'} "
                   f"({len(mine)} records, {len(stock)} executions)")
        r.evid(f"{len(stock)} pass executions in stock mlir-opt's IR printing, {len(mine)} records")
    if d.expected is not None:
        exp = [(e["argument"], e["op"], e["symbol"]) for e in d.expected["records"]]
        got = [(rec["pass"]["argument"], rec["anchor"]["op"], rec["anchor"].get("symbol")) for rec in recs]
        if got != exp:
            r.fail(f"records {got} differ from the hand-derived list {exp}")
        else:
            r.evid(f"records equal the hand-derived list of {len(exp)}")
    return r.complete()


def v4(d) -> Result:
    r = Result("V4")
    if d.output is None or d.stock_output is None:
        r.fail("attrib-opt or stock output missing")
        return r.complete()
    if not d.output.strip():
        r.fail("attrib-opt output is empty")
    if d.output != d.stock_output:
        r.fail(f"output differs from stock: {_first_line_diff(d.output.decode(), d.stock_output.decode())}")
    r.evid(f"attrib-opt output sha256 {artifacts.sha256_bytes(d.output)[:16]}..., "
           f"{len(d.output)} bytes; stock {artifacts.sha256_bytes(d.stock_output)[:16]}...")
    return r.complete()


def v5(d) -> Result:
    r = Result("V5")
    if d.attrib_dumps is None or d.stock_dumps is None:
        r.fail(f"IR dumps unreadable: {d.dump_errors}")
        return r.complete()
    if not d.stock_dumps:
        r.fail("stock printed no IR dumps")
    if len(d.attrib_dumps) != len(d.stock_dumps):
        r.fail(f"{len(d.attrib_dumps)} attrib-opt dumps, {len(d.stock_dumps)} stock dumps")
    for i, (x, y) in enumerate(zip(d.attrib_dumps, d.stock_dumps)):
        if (x.when, x.key(), x.failed) != (y.when, y.key(), y.failed):
            r.fail(f"dump {i}: {x.when} {x.key()} vs stock {y.when} {y.key()}")
            break
        if x.module != y.module:
            r.fail(f"dump {i} ({x.when} {x.argument} on {x.op}): module differs from stock, "
                   f"{_first_line_diff(x.module, y.module)}")
            break
    if _strip_timing([d.traced_header, *d.traced_records]) != _strip_timing([d.header, *d.records]):
        r.fail("the traced invocation's records differ from the measured run's (timing keys aside)")
    r.evid(f"{len(d.stock_dumps)} boundary dumps compared; traced records equal measured records "
           f"apart from {sorted(TIMING_KEYS)}")
    return r.complete()


def _aligned(d, recs) -> str | None:
    if d.stock_dumps is None:
        return f"stock IR dumps unreadable: {d.dump_errors.get('stock')}"
    if len(d.stock_dumps) != 2 * len(recs):
        return f"{len(d.stock_dumps)} stock dumps for {len(recs)} records"
    for i, rec in enumerate(recs):
        b, a = d.stock_dumps[2 * i], d.stock_dumps[2 * i + 1]
        if (b.when, a.when) != ("Before", "After") or not (b.key() == a.key() == _record_key(rec)):
            return f"record seq {rec['seq']} does not line up with stock dumps {2 * i}-{2 * i + 1}"
    return None


def v6(d) -> Result:
    r = Result("V6")
    recs = _paired(d)
    problem = _aligned(d, recs) if recs else "no records"
    if problem:
        r.fail(f"cannot pair snapshots with stock modules: {problem}")
        return r.complete()
    tally = Counter()
    for i, rec in enumerate(recs):
        for side, dump in (("before", d.stock_dumps[2 * i]), ("after", d.stock_dumps[2 * i + 1])):
            mine = rec[side]["probe_result"]
            stock = d.probes.get(artifacts.sha256_bytes(dump.module.encode()))
            where = f"record seq {rec['seq']} {side}"
            if stock is None:
                r.fail(f"{where}: no stock probe of that module")
                continue
            if mine["status"] == "ok":
                if stock["exit_code"] != 0 or stock["stats"] is None:
                    r.fail(f"{where}: probe ok, stock exited {stock['exit_code']} ({stock['error']})")
                    continue
                diff = {f: (mine[f], stock["stats"][s]) for f, s in PROBE_STATS.items() if mine[f] != stock["stats"][s]}
                if diff:
                    r.fail(f"{where}: probe vs stock {diff}")
                tally["ok"] += 1
            elif mine["status"] == "failed":
                if stock["exit_code"] == 0:
                    r.fail(f"{where}: probe failed, stock succeeded")
                tally["failed"] += 1
            else:
                r.fail(f"{where}: probe status {mine['status']!r}")
    r.evid(f"{tally['ok']} snapshots compared on {sorted(PROBE_STATS.values())}; "
           f"{tally['failed']} where the probe and stock both fail")
    return r.complete()


def v7(d) -> Result:
    r = Result("V7")
    recs = [rec for rec in _paired(d) if artifacts.pass_key(rec) == TILE_STEP]
    if not recs:
        return r.not_applicable(f"no {TILE_STEP} step in this pipeline")
    exp = (d.expected or {}).get("tile_step")
    for rec in recs:
        before_failures = len(r.failures)
        ops_before, ops_after = rec["before"]["summary"]["ops"], rec["after"]["summary"]["ops"]
        if any(op["weight"] is None for op in ops_before + ops_after):
            r.fail(f"record seq {rec['seq']}: an op has no static weight")
            continue
        volume_before = sum(rec["before"]["summary"][v] for v in VOLUMES)
        if not ops_before or volume_before == 0:
            r.fail(f"record seq {rec['seq']}: nothing to tile (no ops, or all volumes 0): vacuous")
        if not any(op["enclosing_trips"] for op in ops_after):
            r.fail(f"record seq {rec['seq']}: no op inside a loop after tiling")
        gb, ga = _groups(ops_before), _groups(ops_after)
        if gb != ga:
            r.fail(f"record seq {rec['seq']}: (op, operand verdicts and coefficients) -> total weight "
                   f"before {gb}, after {ga}")
        moved = [v for v in VOLUMES if rec["delta"]["summary"][v] != 0]
        if moved:
            r.fail(f"record seq {rec['seq']}: {moved} changed")
        if exp is not None:
            for side, ops in (("before", ops_before), ("after", ops_after)):
                got = {"ops": [_op_view(op) for op in ops],
                       **{v: rec[side]["summary"][v] for v in VOLUMES}}
                if got != exp[side]:
                    r.fail(f"record seq {rec['seq']} {side}: {got} differs from the hand-derived {exp[side]}")
        matched = exp is not None and len(r.failures) == before_failures
        r.evid(f"record seq {rec['seq']}: {len(ops_before)} op(s) before, {len(ops_after)} after; "
               f"enclosing trips after {[op['enclosing_trips'] for op in ops_after]}"
               + ("; both sides equal the hand-derived expectations" if matched else ""))
    return r.complete()


CHECKS = {"V1": v1, "V2": v2, "V3": v3, "V4": v4, "V5": v5, "V6": v6, "V7": v7}


# --- negative controls -----------------------------------------------------------------
# Each takes the run's evidence and returns (description, broken copy).

def _with_records(d, recs):
    return dataclasses.replace(d, records=recs)


def _c1(d):
    recs = copy.deepcopy(d.records)
    recs[-1]["delta"]["summary"]["noncontig_volume"] += 1
    return "last record's delta.summary.noncontig_volume off by one", _with_records(d, recs)


def _c2(d):
    recs = copy.deepcopy(d.records)
    fake = copy.deepcopy(recs[0])
    fake["pass"].update(name=ADAPTOR, argument="")
    return "an adaptor record inserted first", _with_records(d, [fake, *recs])


def _c3(d):
    recs = copy.deepcopy(d.records)
    del recs[len(recs) // 2]
    return "the middle record removed", _with_records(d, recs)


def _c4(d):
    return "one comment line appended to the output", dataclasses.replace(d, output=(d.output or b"") + b"// x\n")


def _c5(d):
    dumps = list(d.attrib_dumps or [])
    i = len(dumps) // 2
    dumps[i] = dataclasses.replace(dumps[i], module=dumps[i].module + "// x\n")
    return f"one line appended to attrib-opt's module at boundary dump {i}", dataclasses.replace(d, attrib_dumps=dumps)


def _c6(d):
    probes = copy.deepcopy(d.probes)
    ok = [p for p in probes.values() if p["stats"] is not None]
    if ok:
        ok[0]["stats"]["num-tensor-in-place"] += 1
        return "one stock num-tensor-in-place off by one", dataclasses.replace(d, probes=probes)
    first = next(iter(probes.values()))
    first["exit_code"] = 0
    return "one failing stock probe marked as exiting 0", dataclasses.replace(d, probes=probes)


def _c7(d):
    recs = copy.deepcopy(d.records)
    rec = next(r for r in recs if isinstance(r, dict) and set(r) == RECORD_KEYS and artifacts.pass_key(r) == TILE_STEP)
    ops = rec["after"]["summary"]["ops"]
    if not ops:
        return "no op after the tile step to alter; evidence unchanged", d
    ops[0]["weight"] *= 2
    return "the tiled op's weight doubled", _with_records(d, recs)


CONTROLS = {"V1": _c1, "V2": _c2, "V3": _c3, "V4": _c4, "V5": _c5, "V6": _c6, "V7": _c7}


def _control(name: str, d) -> dict:
    try:
        desc, broken = CONTROLS[name](d)
        verdict = CHECKS[name](broken).verdict
    except Exception as e:          # a control that cannot even be built has not tripped
        return {"description": f"{CONTROLS[name].__name__}", "tripped": False, "error": repr(e)}
    return {"description": desc, "tripped": verdict == "FAIL", "check_verdict": verdict}


def run_all(d) -> list[Result]:
    out = []
    for name, check in CHECKS.items():
        try:
            res = check(d)
        except Exception as e:      # a check that crashes has errored (distinct from FAIL for fault controls)
            res = Result(name)
            res.fail(f"check raised {e!r}")
            res.verdict = "ERROR"
        res.control = ({"description": "not applicable", "tripped": None} if res.verdict == "N/A"
                       else _control(name, d))
        out.append(res)
    return out


def clean(results: list[Result]) -> bool:
    """Every check PASS or N/A, and every applicable control tripped."""
    return all(r.verdict in ("PASS", "N/A") for r in results) and all(
        r.control["tripped"] for r in results if r.verdict != "N/A")
