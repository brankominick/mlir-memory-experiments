"""Layout of one attribution run directory, and loading it back for the checks.

    <results>/<UTC timestamp>-<label>/
      MANIFEST.json                every invocation: argv, exit code; tools: path and sha256
      inputs/<kernel>.mlir         the kernel as run
      inputs/<pipeline>.pipeline   the pipeline template; MANIFEST has it rendered
      inputs/library.mlir          only if the template uses {TRANSFORM_LIB}
      inputs/<kernel>.expected.json  only for a validation kernel
      attrib/records.jsonl         the measured run: attrib-opt's header and per-pass records
      attrib/output.mlir           its output IR
      attrib/stderr.txt
      attrib/traced-records.jsonl  the same invocation again, with stock IR printing at module scope
      attrib/traced-dumps.txt      ... its stderr: the IR before and after every pass
      stock/output.mlir            stock mlir-opt, same input and pipeline
      stock/output.stderr
      stock/dumps.txt              stock mlir-opt with IR printing at module scope (stderr)
      stock/modules/<sha256>.mlir  each distinct module in stock/dumps.txt
      stock/modules/<sha256>.stderr  stock mlir-opt running the probe pipeline on it, with statistics
      stock/probes.json            per module: exit code and the OneShotBufferizePass statistics
      checks.json                  V1-V7 and a negative control for each

Every invocation runs with the run directory as its working directory, so the paths in
argv are relative to it. Checks read only what is recorded here.
"""

from __future__ import annotations

from dataclasses import dataclass
import hashlib
import json
from pathlib import Path
import re

MANIFEST = "MANIFEST.json"
CHECKS = "checks.json"
INPUTS = "inputs"
LIBRARY = "inputs/library.mlir"
RECORDS = "attrib/records.jsonl"
OUTPUT = "attrib/output.mlir"
STDERR = "attrib/stderr.txt"
TRACED_RECORDS = "attrib/traced-records.jsonl"
TRACED_DUMPS = "attrib/traced-dumps.txt"
STOCK_OUTPUT = "stock/output.mlir"
STOCK_STDERR = "stock/output.stderr"
STOCK_DUMPS = "stock/dumps.txt"
STOCK_MODULES = "stock/modules"
STOCK_PROBES = "stock/probes.json"

# Stock IR printing; module scope requires threading off (PassManagerOptions.cpp).
PRINT_FLAGS = ("-mlir-print-debuginfo",)
TRACE_FLAGS = ("-mlir-disable-threading", "-mlir-print-ir-before-all", "-mlir-print-ir-after-all",
               "-mlir-print-ir-module-scope")

# IRPrinting.cpp:79-80, 110-111, 125 and printIR's module-scope suffix (:57-61).
_DUMP_HEADER = re.compile(
    r"// -----// IR Dump (?P<when>Before|After) (?P<name>\S+)(?P<failed> Failed)? \((?P<argument>[^()]*)\)"
    r" \('(?P<op>[^']+)' operation(?:: @(?P<symbol>\S+))?\) //----- //")
_DUMP_PREFIX = "// -----// IR Dump "


class ArtifactError(ValueError):
    pass


@dataclass(frozen=True)
class Dump:
    when: str            # "Before" | "After"
    name: str            # Pass::getName()
    argument: str        # Pass::getArgument()
    op: str
    symbol: str | None
    failed: bool
    module: str          # the whole module, as printed

    def key(self) -> tuple:
        return (self.name, self.argument, self.op, self.symbol)


def parse_dumps(text: str) -> list[Dump]:
    """Split -mlir-print-ir-{before,after}-all -mlir-print-ir-module-scope output into dumps.
    Raises on text before the first header or on a header this parser does not recognise."""
    dumps: list[Dump] = []
    header, body = None, []

    def flush():
        if header is not None:
            module = "\n".join(body).strip("\n") + "\n"
            dumps.append(Dump(header["when"], header["name"], header["argument"], header["op"],
                              header["symbol"], bool(header["failed"]), module))

    for i, line in enumerate(text.splitlines(), start=1):
        if line.startswith(_DUMP_PREFIX):
            m = _DUMP_HEADER.fullmatch(line)
            if not m:
                raise ArtifactError(f"line {i}: unrecognised IR dump header {line!r}")
            flush()
            header, body = m, []
        elif header is None:
            if line.strip():
                raise ArtifactError(f"line {i}: output before the first IR dump: {line!r}")
        else:
            body.append(line)
    flush()
    return dumps


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(path: Path) -> str | None:
    return sha256_bytes(path.read_bytes()) if path.is_file() else None


def module_file(module: str) -> str:
    return f"{STOCK_MODULES}/{sha256_bytes(module.encode())}.mlir"


_ENTRY_POINT = re.compile(r"[{ ]entry-point=(?P<entry>[^ }]+)")
INTERPRETER = "transform-interpreter"


def pass_key(record: dict) -> str:
    """The registration's pass key: the pass argument, or transform-interpreter:<entry-point>
    for a split Transform step. The entry point is read from the record's printed pass
    options (Pass::printAsTextualPipeline)."""
    argument = record["pass"]["argument"]
    if argument != INTERPRETER:
        return argument
    m = _ENTRY_POINT.search(record["pass"]["pipeline"])
    if not m:
        raise ArtifactError(f"{INTERPRETER} record without an entry-point: {record['pass']['pipeline']!r}")
    return f"{INTERPRETER}:{m['entry']}"


ALLOWED_ATTRIB_SCHEMAS = frozenset({"attrib.run/v1"})


def read_records(text: str) -> tuple[dict | None, list[dict]]:
    """attrib-opt's JSONL: the header line, then one object per record.
    Refuses any unknown attrib.run schema string (closed-world contract between repos)."""
    lines = [json.loads(l) for l in text.splitlines() if l.strip()]
    if not lines:
        return None, []
    header = lines[0]
    schema = header.get("schema")
    if schema not in ALLOWED_ATTRIB_SCHEMAS:
        raise ArtifactError(
            f"unsupported attrib-opt schema {schema!r}; allowed: {sorted(ALLOWED_ATTRIB_SCHEMAS)}"
        )
    return header, lines[1:]


@dataclass(frozen=True)
class RunData:
    name: str
    manifest: dict
    config: dict                 # pipeline.optgen.load() at check time
    expected: dict | None
    header: dict | None
    records: list                # every line after the header
    traced_header: dict | None
    traced_records: list
    output: bytes | None
    stock_output: bytes | None
    attrib_dumps: list | None    # None if the dump text did not parse; reason in dump_errors
    stock_dumps: list | None
    dump_errors: dict
    probes: dict                 # module sha256 -> stock probe entry


def _text(p: Path) -> str | None:
    return p.read_text() if p.is_file() else None


def _bytes(p: Path) -> bytes | None:
    return p.read_bytes() if p.is_file() else None


def _dumps(p: Path, errors: dict, key: str) -> list | None:
    text = _text(p)
    if text is None:
        errors[key] = f"{p.name} missing"
        return None
    try:
        return parse_dumps(text)
    except ArtifactError as e:
        errors[key] = str(e)
        return None


def load(run_dir: Path, config: dict) -> RunData:
    manifest = json.loads((run_dir / MANIFEST).read_text())
    exp = manifest["kernel"].get("expected")
    header, records = read_records(_text(run_dir / RECORDS) or "")
    t_header, t_records = read_records(_text(run_dir / TRACED_RECORDS) or "")
    errors: dict = {}
    probes_text = _text(run_dir / STOCK_PROBES)
    return RunData(
        name=run_dir.name,
        manifest=manifest,
        config=config,
        expected=json.loads((run_dir / INPUTS / Path(exp).name).read_text()) if exp else None,
        header=header,
        records=records,
        traced_header=t_header,
        traced_records=t_records,
        output=_bytes(run_dir / OUTPUT),
        stock_output=_bytes(run_dir / STOCK_OUTPUT),
        attrib_dumps=_dumps(run_dir / TRACED_DUMPS, errors, "attrib"),
        stock_dumps=_dumps(run_dir / STOCK_DUMPS, errors, "stock"),
        dump_errors=errors,
        probes=json.loads(probes_text)["modules"] if probes_text else {},
    )
