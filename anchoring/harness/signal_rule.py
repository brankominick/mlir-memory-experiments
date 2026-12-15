"""The registered signal rule: a span's static deltas and the direction they vote for.

A boundary's static value is read from attrib-opt's records for its (kernel, pipeline, size):

    before:<key>   the `before` state of the one record with that pass key
    after:<key>    that record's `after` state
    end            the `before` state of the last record, which must be the final bufferization

and is the triple (noncontig_volume, intermediate_bytes, num_buffer_alloc): the first two from the
state's summary, the third from its probe result, which must have status "ok".

A span's deltas are measured minus reference, field by field. The vote is the sum of their signs:
> 0 slower, < 0 faster, 0 null (REGISTRATION.md, parameters: signal_rule). Every run manifest
records this file's sha256.
"""

from __future__ import annotations

import re

FIELDS = ("noncontig_volume", "intermediate_bytes", "num_buffer_alloc")
BUFFERIZE_KEY = "one-shot-bufferize"
INTERPRETER = "transform-interpreter"
_ENTRY_POINT = re.compile(r"[{ ]entry-point=(?P<entry>[^ }]+)")


class SignalError(ValueError):
    pass


def record_key(record: dict) -> str:
    """The pass key of an attrib-opt record: the pass argument, or
    transform-interpreter:<entry-point> read from its printed options."""
    argument = record["pass"]["argument"]
    if argument != INTERPRETER:
        return argument
    m = _ENTRY_POINT.search(record["pass"]["pipeline"])
    if not m:
        raise SignalError(f"{INTERPRETER} record without an entry-point: {record['pass']['pipeline']!r}")
    return f"{INTERPRETER}:{m['entry']}"


def state_value(state: dict | None, where: str) -> tuple[int, int, int]:
    if not state:
        raise SignalError(f"{where}: no state recorded")
    probe = state.get("probe_result") or {}
    if probe.get("status") != "ok":
        raise SignalError(f"{where}: probe status {probe.get('status')!r}, needs 'ok'")
    s = state["summary"]
    return (int(s["noncontig_volume"]), int(s["intermediate_bytes"]), int(probe["num_buffer_alloc"]))


def boundary_state(records: list[dict], boundary: str) -> dict:
    if not records:
        raise SignalError("no records")
    if boundary == "end":
        last = records[-1]
        if record_key(last) != BUFFERIZE_KEY:
            raise SignalError(f"last record is {record_key(last)!r}, not the final {BUFFERIZE_KEY}")
        return last["before"]
    when, sep, key = boundary.partition(":")
    if not sep or when not in ("before", "after"):
        raise SignalError(f"bad boundary {boundary!r}")
    hits = [r for r in records if record_key(r) == key]
    if len(hits) != 1:
        raise SignalError(f"boundary {boundary!r}: {len(hits)} records with key {key!r}")
    return hits[0][when]


def boundary_value(records: list[dict], boundary: str) -> tuple[int, int, int]:
    return state_value(boundary_state(records, boundary), boundary)


def sign(x: int) -> int:
    return (x > 0) - (x < 0)


def vote(deltas: tuple[int, int, int]) -> int:
    return sum(sign(d) for d in deltas)


def direction(v: int) -> str:
    return "slower" if v > 0 else "faster" if v < 0 else "null"


def span_deltas(reference: tuple[int, int, int], measured: tuple[int, int, int]) -> tuple[int, int, int]:
    return tuple(m - r for r, m in zip(reference, measured))


def step_signs(record: dict) -> tuple[str, str, str]:
    """One pass's static delta signs, as the tile-fuse-ordering table writes them (0, +, -)."""
    before = state_value(record["before"], f"{record_key(record)} before")
    after = state_value(record["after"], f"{record_key(record)} after")
    return tuple({1: "+", -1: "-", 0: "0"}[sign(a - b)] for b, a in zip(before, after))
