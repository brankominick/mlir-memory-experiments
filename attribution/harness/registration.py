"""Read the pre-registration document and decide whether registered runs may start.

The registration (../registration/REGISTRATION.md) defines the predicted sign of each
registered transformation pass's delta. Its table columns map to attrib-opt record fields:

    registration                         attrib-opt record field
    -----------------------------------  ---------------------------------------------------
    Δ noncontig_volume                   delta.summary.noncontig_volume
    Δ num-buffer-alloc                   delta.probe_result.num_buffer_alloc
    Δ num-tensor-out-of-place            delta.probe_result.num_tensor_out_of_place
    "identity layout preset"             layout preset "identity" (pipeline/options.yaml)
    "assumed_layout = row-major-identity, attrib-opt header prediction_options
     follow_slice_chain = true"            {"assumed_layout": "row-major-identity", "follow_slice_chain": true}
    pass key                             pass argument, or transform-interpreter:<entry-point>

Registered runs may start only when gate() reports no problems: REGISTRATION.md matches its
pinned SHA-256, every corpus combination has a dated section whose passes are exactly the
corpus's registered passes in order, and every cell holds an allowed value.
"""

from __future__ import annotations

from dataclasses import dataclass
import datetime
import hashlib
from pathlib import Path
import re

from . import inputs

# Recorded in ../registration/README.md when locked.
SHA256 = "bf2a5c22f89f4e342b3741e18323c14d1bf38ae14ab8e97d4b54914ec76fd113"
LAYOUT = "identity"
PREDICTION_OPTIONS = {"assumed_layout": "row-major-identity", "follow_slice_chain": True}


@dataclass(frozen=True)
class Measure:
    column: str          # registration table header
    source: str          # key under the record's delta
    field: str           # key under delta[source]
    allowed: frozenset


SIGNS = frozenset({"+", "-", "0"})
NOT_MEASURABLE = "n/a"
MEASURES = (
    Measure("Δ noncontig_volume", "summary", "noncontig_volume", SIGNS),
    Measure("Δ num-buffer-alloc", "probe_result", "num_buffer_alloc", SIGNS | {NOT_MEASURABLE}),
    Measure("Δ num-tensor-out-of-place", "probe_result", "num_tensor_out_of_place", SIGNS | {NOT_MEASURABLE}),
)
COLUMNS = ("pass", *(m.column for m in MEASURES), "reasoning")

_SECTION = re.compile(r"## (?P<id>\S+)")
_INPUTS = re.compile(r"`(?P<kernel>[^`]+)` × `(?P<pipeline>[^`]+)`")
_REGISTERED = re.compile(r"Registered:(?P<date>.*)")
_DATE = re.compile(r"\d{4}-\d{2}-\d{2}")
_RULE = re.compile(r"\|(\s*-+\s*\|)+")


class RegistrationError(ValueError):
    pass


@dataclass(frozen=True)
class Row:
    pass_key: str
    cells: dict          # Measure.field -> value as written
    reasoning: str


@dataclass(frozen=True)
class Section:
    id: str
    kernel_ref: str | None
    pipeline_ref: str | None
    registered_on: str | None
    rows: tuple[Row, ...]


@dataclass(frozen=True)
class Registration:
    path: Path
    sha256: str
    sections: dict       # id -> Section, in file order


def _cells(line: str, line_no: int) -> list[str]:
    if not (line.startswith("|") and line.endswith("|")):
        raise RegistrationError(f"line {line_no}: table row must start and end with '|'")
    cells = [c.strip() for c in line[1:-1].split("|")]
    if len(cells) != len(COLUMNS):
        raise RegistrationError(f"line {line_no}: {len(cells)} cells, expected {len(COLUMNS)}")
    return cells


def parse(text: str) -> dict:
    """Sections by id. The preamble before the first '## ' heading is not parsed."""
    sections: dict[str, dict] = {}
    current = None
    for i, raw in enumerate(text.splitlines(), start=1):
        line = raw.strip()
        m = _SECTION.fullmatch(line)
        if m:
            if m["id"] in sections:
                raise RegistrationError(f"line {i}: duplicate section {m['id']!r}")
            current = {"id": m["id"], "kernel_ref": None, "pipeline_ref": None,
                       "registered_on": None, "header": None, "rows": []}
            sections[m["id"]] = current
            continue
        if current is None or not line:
            continue
        if line.startswith("#"):
            raise RegistrationError(f"line {i}: unexpected heading {line!r}")
        if line.startswith("|"):
            if current["header"] is None:
                header = _cells(line, i)
                if tuple(header) != COLUMNS:
                    raise RegistrationError(f"line {i}: table header {header}, expected {list(COLUMNS)}")
                current["header"] = header
            elif _RULE.fullmatch(line.replace(" ", "")):
                continue
            else:
                cells = _cells(line, i)
                key = cells[0]
                if any(r.pass_key == key for r in current["rows"]):
                    raise RegistrationError(f"line {i}: duplicate row for pass {key!r}")
                current["rows"].append(Row(key, {m.field: v for m, v in zip(MEASURES, cells[1:-1])}, cells[-1]))
            continue
        m = _INPUTS.fullmatch(line)
        if m:
            if current["kernel_ref"] is not None:
                raise RegistrationError(f"line {i}: second inputs line in section {current['id']!r}")
            current["kernel_ref"], current["pipeline_ref"] = m["kernel"], m["pipeline"]
            continue
        m = _REGISTERED.fullmatch(line)
        if m:
            if current["registered_on"] is not None:
                raise RegistrationError(f"line {i}: second Registered: line in section {current['id']!r}")
            current["registered_on"] = m["date"].strip()
            continue
        raise RegistrationError(f"line {i}: unrecognised line in section {current['id']!r}: {line!r}")
    return {k: Section(v["id"], v["kernel_ref"], v["pipeline_ref"], v["registered_on"], tuple(v["rows"]))
            for k, v in sections.items()}


def load(path: Path = inputs.REGISTRATION) -> Registration:
    data = path.read_bytes()
    return Registration(path, hashlib.sha256(data).hexdigest(), parse(data.decode()))


def _valid_date(text: str | None) -> bool:
    if text is None or not _DATE.fullmatch(text):
        return False
    try:
        datetime.date.fromisoformat(text)
    except ValueError:
        return False
    return True


def gate(reg: Registration, layout: str, combos: list) -> list[str]:
    """Every reason registered runs may not start. An empty list means they may."""
    problems = []
    if reg.sha256 != SHA256:
        problems.append(f"{reg.path.name} sha256 {reg.sha256} is not the registered {SHA256}")
    if layout != LAYOUT:
        problems.append(f"corpus layout {layout!r}; the registration's probe uses {LAYOUT!r}")
    ids = [c.id for c in combos]
    for missing in [i for i in ids if i not in reg.sections]:
        problems.append(f"combination {missing!r} has no registration section")
    for extra in [s for s in reg.sections if s not in ids]:
        problems.append(f"registration section {extra!r} is not in the corpus")
    for c in combos:
        s = reg.sections.get(c.id)
        if s is None:
            continue
        if (s.kernel_ref, s.pipeline_ref) != (c.kernel_ref, c.pipeline_ref):
            problems.append(f"{c.id}: registration names {s.kernel_ref} x {s.pipeline_ref}, "
                            f"corpus has {c.kernel_ref} x {c.pipeline_ref}")
        if not _valid_date(s.registered_on):
            problems.append(f"{c.id}: no YYYY-MM-DD date on its Registered: line ({s.registered_on!r})")
        keys = [r.pass_key for r in s.rows]
        if keys != list(c.registered):
            problems.append(f"{c.id}: registration rows {keys}, corpus registered passes {list(c.registered)}")
        for r in s.rows:
            for m in MEASURES:
                v = r.cells[m.field]
                if v not in m.allowed:
                    problems.append(f"{c.id} {r.pass_key}: {m.column} cell {v!r} not in {sorted(m.allowed)}")
    return problems
