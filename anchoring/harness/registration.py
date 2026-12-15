"""Hardware anchoring pre-registration parser and pre-measurement gate.

Reads anchoring/registration/REGISTRATION.md as a single unified pre-registration document
containing measurement protocol parameters, tile-fuse ordering static sign expectations,
per-span directional predictions, and the mechanical signal-rule table.

`gate()` blocks `measure.py prepare` unless REGISTRATION.md matches its locked SHA-256,
every protocol parameter and rule text matches what the harness implements, and every
corpus span and size has a valid directional prediction (`faster`, `slower`, or `null`).
"""

from __future__ import annotations

from dataclasses import dataclass, field
import hashlib
import json
from pathlib import Path
import re

from . import inputs

# SHA-256 of anchoring/registration/REGISTRATION.md.
REGISTRATION_SHA256 = "38e2fdac3eefc944b1b34f6ae62524f5152020861928bf0c10e7dae49307bd06"

DECISION_RULE = (
    "median per-round paired log-ratio, bootstrap 95% CI (10,000 resamples, seed 20261004); "
    "faster if CI < -log(1+delta), slower if CI > +log(1+delta), null if CI inside, else inconclusive"
)
SIGNAL_RULE = (
    "vote (sgn dnoncontig + sgn dintermediate_bytes + sgn dnum_buffer_alloc; "
    ">0 slower, <0 faster, 0 null)"
)

# Canonical hardware-measurement and validity-gate protocol constants.
# gate() verifies that REGISTRATION.md's ## parameters section matches these values.
PROTOCOL = {
    "thermal_gate_ghz": 3.70,
    "gate_ramp_ms": 150,
    "gate_max_wait_round_s": 120,
    "gate_max_wait_run_s": 900,
    "flush_mb": 32,
    "settle_ms": 15,
    "r3_min_call_ns": 100_000,
    "r3_min_ghz": 3.589,
    "r3_max_excluded": 0.05,
    "r7_max_timeouts": 0.05,
    "r2_minflt_zero_frac": 0.98,
    "min_measurable_l1d_misses": 50_000,
    "aa_order_band": (0.985, 1.015),
    "reps_per_sample": {
        "ROWS64_COLS96": 200,
        "ROWS48_COLS80": 250,
    },
    "delta_formula": "max(0.02, expm1(1.5 * abs(median_log_ratio)))",
}

REPS_PER_SAMPLE = dict(PROTOCOL["reps_per_sample"])
DIRECTIONS = ("faster", "slower", "null")

_SECTION = re.compile(r"^## (?P<name>\S+)\s*$")
_PARAM = re.compile(r"^- (?P<key>[a-z0-9_]+): (?P<value>.*)$")
_ENDPOINTS = re.compile(
    r"Reference: (?P<rk>\S+) (?P<rb>\S+?)(?: \((?P<rp>[^)]+)\))?; measured: (?P<mk>\S+) (?P<mb>\S+?)"
    r"(?: \((?P<mp>[^)]+)\))?\.\s*$"
)
_HASH = re.compile(r"^(?P<file>\S+) sha256: (?P<sha>[0-9a-f]{64})$")


class RegistrationError(ValueError):
    pass


def driver_flags(protocol: dict | None = None) -> str:
    p = protocol or PROTOCOL
    return (
        f"--thermal-gate {p['thermal_gate_ghz']:.2f} "
        f"--gate-ramp-ms {p['gate_ramp_ms']} "
        f"--flush-mb {p['flush_mb']} "
        f"--settle-ms {p['settle_ms']}"
    )


def gate_flag(protocol: dict | None = None) -> str:
    p = protocol or PROTOCOL
    return f"--thermal-gate {p['thermal_gate_ghz']:.2f}"


@dataclass(frozen=True)
class Cell:
    size: str
    runtime: str
    l1d_ld_miss: str
    reasoning: str


@dataclass(frozen=True)
class SpanSection:
    id: str
    reference: tuple        # (kernel, boundary, pipeline ref)
    measured: tuple
    unscored_note: bool     # the section says unscored (Reference line or reasoning)
    cells: tuple            # of Cell, in table order


@dataclass(frozen=True)
class SignalRow:
    span: str
    size: str
    deltas: tuple           # (dnoncontig, dintermediate_bytes, dnum_buffer_alloc)
    vote: int
    runtime: str
    l1d_ld_miss: str


@dataclass
class Registration:
    path: Path
    sha256: str
    text: str
    parameters: dict = field(default_factory=dict)
    tile_fuse_ordering: list = field(default_factory=list)  # of (step, dnoncontig, dinter, dalloc)
    spans: list = field(default_factory=list)               # of SpanSection, in document order
    signal_hashes: dict = field(default_factory=dict)       # file name -> sha256, as registered
    signal_rows: list = field(default_factory=list)


def _table(lines: list[str]) -> list[list[str]]:
    """Rows of the first markdown table in `lines`, header and separator dropped."""
    rows = [l for l in lines if l.startswith("|")]
    if len(rows) < 2:
        return []
    return [[c.strip() for c in r.strip().strip("|").split("|")] for r in rows[2:]]


def _int(s: str) -> int:
    return int(s.replace(",", "").replace("+", ""))


def parse(text: str) -> dict:
    sections: dict[str, list[str]] = {}
    order: list[str] = []
    cur = None
    for line in text.splitlines():
        m = _SECTION.match(line)
        if m:
            cur = m["name"]
            if cur in sections:
                raise RegistrationError(f"duplicate section {cur!r}")
            sections[cur], _ = [], order.append(cur)
        elif cur is not None:
            sections[cur].append(line)
    for required in ("parameters", "tile-fuse-ordering", "signal-rule"):
        if required not in sections:
            raise RegistrationError(f"missing section {required!r}")

    params = {}
    for line in sections["parameters"]:
        m = _PARAM.match(line)
        if m:
            params[m["key"]] = m["value"].strip()

    ordering = [(r[0], r[1], r[2], r[3]) for r in _table(sections["tile-fuse-ordering"])]

    spans = []
    for name in order:
        if name in ("parameters", "basis", "tile-fuse-ordering", "signal-rule"):
            continue
        body = sections[name]
        ref_lines = [l for l in body if "Reference:" in l]
        if len(ref_lines) != 1:
            raise RegistrationError(f"section {name}: expected one Reference line, found {len(ref_lines)}")
        m = _ENDPOINTS.search(ref_lines[0])
        if not m:
            raise RegistrationError(f"section {name}: unreadable Reference line {ref_lines[0]!r}")
        mp = m["mp"]
        rp = m["rp"] or mp      # "Reference: k X; measured: k end (P)." names P once, for both
        if mp is None:
            raise RegistrationError(f"section {name}: no pipeline named")
        cells = []
        for r in _table(body):
            if len(r) != 4:
                raise RegistrationError(f"section {name}: row {r} does not have 4 columns")
            cells.append(Cell(*r))
        unscored = "unscored" in ref_lines[0].lower() or any("unscored" in c.reasoning.lower() for c in cells)
        spans.append(SpanSection(name, (m["rk"], m["rb"], rp), (m["mk"], m["mb"], mp), unscored, tuple(cells)))

    hashes, rows = {}, []
    for line in sections["signal-rule"]:
        m = _HASH.match(line.strip())
        if m:
            hashes[m["file"]] = m["sha"]
    for r in _table(sections["signal-rule"]):
        if len(r) != 8:
            raise RegistrationError(f"signal-rule row {r} does not have 8 columns")
        if any(cell.upper() == "TBD" for cell in r[2:6]):
            continue
        rows.append(SignalRow(r[0], r[1], (_int(r[2]), _int(r[3]), _int(r[4])), _int(r[5]), r[6], r[7]))

    return {
        "parameters": params,
        "tile_fuse_ordering": ordering,
        "spans": spans,
        "signal_hashes": hashes,
        "signal_rows": rows,
    }


def load(path: Path = inputs.REGISTRATION) -> Registration:
    raw = path.read_bytes()
    reg = Registration(path, hashlib.sha256(raw).hexdigest(), raw.decode())
    for k, v in parse(reg.text).items():
        setattr(reg, k, v)
    return reg


def delta_table(reg: Registration) -> dict[str, float]:
    return json.loads(reg.parameters["delta"])


def delta_for(reg: Registration, size: str, llvm_pipeline: str, measure: str) -> float | None:
    """The registered delta for one cell, or None if calibrated at runtime."""
    return delta_table(reg).get(f"{size}/{llvm_pipeline}/{measure}")


def sign(x: int) -> int:
    return (x > 0) - (x < 0)


def direction(vote: int) -> str:
    return "slower" if vote > 0 else "faster" if vote < 0 else "null"


def _check_protocol_params(p: dict, problems: list[str]) -> None:
    float_keys = ("thermal_gate_ghz", "r3_min_ghz", "r3_max_excluded", "r7_max_timeouts", "r2_minflt_zero_frac")
    int_keys = ("gate_ramp_ms", "gate_max_wait_round_s", "gate_max_wait_run_s",
                "flush_mb", "settle_ms", "r3_min_call_ns", "min_measurable_l1d_misses")
    for key in float_keys:
        if key not in p:
            problems.append(f"parameters: missing {key}")
            continue
        try:
            got = float(p[key])
        except ValueError:
            problems.append(f"parameters: {key} {p[key]!r} is not a number")
            continue
        if got != PROTOCOL[key]:
            problems.append(f"parameters: {key} is {got}, harness implements {PROTOCOL[key]}")
    for key in int_keys:
        if key not in p:
            problems.append(f"parameters: missing {key}")
            continue
        try:
            got = int(p[key])
        except ValueError:
            problems.append(f"parameters: {key} {p[key]!r} is not an integer")
            continue
        if got != PROTOCOL[key]:
            problems.append(f"parameters: {key} is {got}, harness implements {PROTOCOL[key]}")
    if "aa_order_band" not in p:
        problems.append("parameters: missing aa_order_band")
    else:
        try:
            band = tuple(json.loads(p["aa_order_band"]))
            if band != PROTOCOL["aa_order_band"]:
                problems.append(f"parameters: aa_order_band {band} != {PROTOCOL['aa_order_band']}")
        except (json.JSONDecodeError, TypeError):
            problems.append(f"parameters: bad aa_order_band {p['aa_order_band']!r}")
    if "reps_per_sample" not in p:
        problems.append("parameters: missing reps_per_sample")
    else:
        try:
            reps = json.loads(p["reps_per_sample"])
            if reps != PROTOCOL["reps_per_sample"]:
                problems.append(f"parameters: reps_per_sample {reps} != {PROTOCOL['reps_per_sample']}")
        except json.JSONDecodeError:
            problems.append(f"parameters: bad reps_per_sample {p['reps_per_sample']!r}")
    if p.get("delta_formula") != PROTOCOL["delta_formula"]:
        problems.append(f"parameters: delta_formula differs from {PROTOCOL['delta_formula']!r}")


def gate(
    reg: Registration,
    corpus: inputs.Corpus,
    kernels: dict,
    llvm_pipelines: dict,
    attribution_layout: str,
    *,
    expected_sha256: str | None = None,
) -> tuple[list[str], list[str]]:
    """(problems, open questions). Problems block `prepare`; open questions do not, but must be
    settled (e.g., via calibration) before the corresponding cells are scored."""
    P, Q = [], []
    pinned = REGISTRATION_SHA256 if expected_sha256 is None else expected_sha256
    if reg.sha256 != pinned:
        P.append(f"REGISTRATION.md sha256 {reg.sha256}, locked copy is {pinned}")
    if inputs.LAYOUT != attribution_layout:
        P.append(f"layout {inputs.LAYOUT!r} differs from the attribution corpus's {attribution_layout!r}")

    p = reg.parameters
    missing = [k for k in ("rounds", "warmup", "band_ghz", "delta", "primary_opt_passes", "signal_rule",
                           "decision_rule") if k not in p]
    if missing:
        return P + [f"parameters: missing {k}" for k in missing], Q
    for key in ("rounds", "warmup"):
        if not p[key].isdigit() or int(p[key]) <= 0:
            P.append(f"parameters: {key} {p[key]!r} is not a positive integer")
    band = p["band_ghz"].split(",")
    if len(band) != 2 or not all(re.fullmatch(r"\d+\.\d+", b) for b in band):
        P.append(f"parameters: band_ghz {p['band_ghz']!r}")
    _check_protocol_params(p, P)
    if p["decision_rule"] != DECISION_RULE:
        P.append(f"parameters: decision_rule differs from the harness implementation: {p['decision_rule']!r}")
    if p["signal_rule"] != SIGNAL_RULE:
        P.append(f"parameters: signal_rule differs from the harness implementation: {p['signal_rule']!r}")
    if p["primary_opt_passes"] != llvm_pipelines[corpus.registered_llvm_pipeline]["opt_passes"]:
        P.append("parameters: primary_opt_passes differs from config/llvm-pipelines.json")

    # Sections: one per corpus span, same order, same endpoints.
    if [s.id for s in reg.spans] != [s.id for s in corpus.spans]:
        P.append(f"span sections {[s.id for s in reg.spans]} != corpus spans {[s.id for s in corpus.spans]}")
    labels_by_span = {}
    for sec, span in zip(reg.spans, corpus.spans):
        for side, (k, b, pref), e in (("reference", sec.reference, span.reference),
                                      ("measured", sec.measured, span.measured)):
            if (k, b, pref) != (e.kernel, e.boundary, e.pipeline_ref):
                P.append(f"{sec.id} {side}: registration says {(k, b, pref)}, corpus says "
                         f"{(e.kernel, e.boundary, e.pipeline_ref)}")
        if sec.unscored_note == span.scored:
            P.append(f"{sec.id}: the registration and the corpus disagree on whether it is scored")
        labels = [inputs.size_label(s) for s in kernels[span.reference.kernel].sizes]
        labels_by_span[span.id] = labels
        if [c.size for c in sec.cells] != labels:
            P.append(f"{sec.id}: size rows {[c.size for c in sec.cells]} != {labels}")
        for c in sec.cells:
            for measure, v in (("runtime", c.runtime), ("l1d_ld_miss", c.l1d_ld_miss)):
                if v not in DIRECTIONS:
                    P.append(f"{sec.id} {c.size} {measure}: {v!r} is not one of {DIRECTIONS}")

    # Equivalence bands (delta): cells without a fixed delta are populated by calibrate.py.
    try:
        deltas = delta_table(reg)
    except json.JSONDecodeError as e:
        P.append(f"parameters: delta is not JSON ({e})")
        deltas = {}
    all_labels = {l for ls in labels_by_span.values() for l in ls}
    for key, value in deltas.items():
        parts = key.split("/")
        if (len(parts) != 3 or parts[0] not in all_labels or parts[1] not in llvm_pipelines
                or parts[2] not in corpus.measures or not isinstance(value, (int, float)) or value <= 0):
            P.append(f"parameters: bad delta entry {key!r}: {value!r}")
    missing_deltas = sorted(
        {f"{l}/{lp}/{m}" for l in all_labels for lp in llvm_pipelines for m in corpus.measures} - set(deltas)
    )
    if missing_deltas:
        sizes = sorted({k.split("/")[0] for k in missing_deltas})
        Q.append(f"delta: REGISTRATION.md defers {len(missing_deltas)} cell keys at sizes {sizes} "
                 "to A/A calibration (`calibrate.py`) before scoring.")

    # Signal-rule table: rows span x size in order, internally consistent.
    expected_rows = [(s.id, l) for s in corpus.spans for l in labels_by_span.get(s.id, [])]
    if [(r.span, r.size) for r in reg.signal_rows] != expected_rows:
        P.append("signal-rule: rows are not the corpus spans x sizes in order")
    for r in reg.signal_rows:
        vote = sum(sign(d) for d in r.deltas)
        if r.vote != vote:
            P.append(f"signal-rule {r.span} {r.size}: vote {r.vote} != sum of signs {vote}")
        if r.runtime != direction(r.vote) or r.l1d_ld_miss != direction(r.vote):
            P.append(f"signal-rule {r.span} {r.size}: directions do not follow the vote")
    for f in ("signal_rule.py", "stats.py"):
        if f not in reg.signal_hashes:
            P.append(f"signal-rule: no registered sha256 for {f}")
        else:
            fpath = Path(__file__).parent / f
            if not fpath.is_file():
                P.append(f"signal-rule: missing file {fpath}")
            else:
                actual = hashlib.sha256(fpath.read_bytes()).hexdigest()
                if reg.signal_hashes[f] != actual:
                    P.append(f"signal-rule: {f} sha256 {reg.signal_hashes[f]} != on-disk {actual}")

    # tile-fuse-ordering: per-step static sign predictions (0, +, -).
    for step, *signs in reg.tile_fuse_ordering:
        if any(s not in ("0", "+", "-") for s in signs):
            P.append(f"tile-fuse-ordering {step}: signs {signs}")
    return P, Q
