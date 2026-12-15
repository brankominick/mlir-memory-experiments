"""Attribution: validate attrib-opt, run the registered combinations, score the registered
predictions.

Run from the repo root:
    python -m attribution.harness.run [--combo ID]... [--validation-only] [--results DIR]

A batch, in order:
  1. Validation runs, on the validation kernels only (kernels/<k>.expected.json):
       clean   each validation kernel with its pipeline; V1-V7 must pass and every
               negative control must trip
       fault   each attrib-opt fault (checks.FAULTS) on its kernel; its designated check must FAIL
       control each configuration control (checks.CONFIG_CONTROLS); its check must FAIL
  2. Registered runs, one per corpus combination, only if the registration gate is clear
     and every validation run behaved. V1-V7 run on each.
  3. The report: validation verdicts, then the registered predictions scored against the
     registered runs, read from the verbatim registration.

Per run (artifacts.py has the files): the measured attrib-opt invocation; the same invocation
traced with stock IR printing; stock mlir-opt with the same input and pipeline, plain and
traced; stock mlir-opt running the probe pipeline on every distinct boundary module. Every
pipeline's {BUFFERIZE} and the probe pipeline are pipeline.optgen's pass spec for the
corpus's layout preset.

Exit status 0: the registration gate is clear, validation behaved, every registered run's
checks passed and the report was written. Wrong predictions are results, not failures.
"""

from __future__ import annotations

import argparse
import datetime
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

import toolpaths
from . import artifacts as a
from . import checks, inputs, registration, report
from pipeline import optgen, pass_statistics

TOOLS = ("attrib-opt", "mlir-opt")
TIMEOUT_S = 600


def _rel(p: Path) -> str:
    p = p.resolve()
    return str(p.relative_to(toolpaths.ROOT)) if p.is_relative_to(toolpaths.ROOT) else str(p)


def _invoke(argv: list[str], cwd: Path) -> subprocess.CompletedProcess:
    return subprocess.run(argv, cwd=cwd, capture_output=True, timeout=TIMEOUT_S)


def _write(path: Path, data: bytes | str) -> None:
    with open(path, "xb" if isinstance(data, bytes) else "x") as fh:
        fh.write(data)


def _seal(run_dir: Path) -> None:
    for dirpath, _, filenames in os.walk(run_dir, topdown=False):
        for f in filenames:
            os.chmod(os.path.join(dirpath, f), 0o444)
        os.chmod(dirpath, 0o555)


def _file_entry(p: Path) -> dict:
    return {"source": _rel(p), "sha256": a.sha256_file(p)}


def _stock_probe(module: str, run_dir: Path, mlir_opt, spec: str) -> dict:
    rel = a.module_file(module)
    _write(run_dir / rel, module)
    argv = [str(mlir_opt.path), rel, f"--pass-pipeline=builtin.module({spec})",
            "-mlir-pass-statistics", "-mlir-pass-statistics-display=list", "-mlir-disable-threading",
            "-o", "/dev/null"]
    p = _invoke(argv, run_dir)
    _write(run_dir / (rel[: -len(".mlir")] + ".stderr"), p.stderr)
    stats, error = None, None
    if p.returncode == 0:
        try:
            stats = pass_statistics.require(pass_statistics.parse(p.stderr.decode()),
                                            pass_statistics.ONE_SHOT_BUFFERIZE, checks.PROBE_STATS.values())
        except pass_statistics.StatisticsError as e:
            error = str(e)
    else:
        error = (p.stderr.decode(errors="replace").strip().splitlines() or ["(no stderr)"])[0]
    return {"file": rel, "argv": argv, "exit_code": p.returncode, "stats": stats, "error": error}


def run_one(*, kind: str, label: str, kernel: Path, pipeline: Path, run_dir: Path, tools: dict, cfg: dict,
            layout: str, reg: registration.Registration, timestamp: str, repos: dict,
            expected: Path | None = None, combo: inputs.Combo | None = None, fault: str = "",
            follow_slice_chain: bool = True, designated_check: str | None = None) -> dict:
    attrib, mlir_opt = tools["attrib-opt"], tools["mlir-opt"]
    for sub in (a.INPUTS, "attrib", a.STOCK_MODULES):
        (run_dir / sub).mkdir(parents=True)

    template = pipeline.read_text()
    shutil.copyfile(kernel, run_dir / a.INPUTS / kernel.name)
    shutil.copyfile(pipeline, run_dir / a.INPUTS / pipeline.name)
    library = None
    if inputs.uses_library(template):
        shutil.copyfile(inputs.LIBRARY, run_dir / a.LIBRARY)
        library = a.LIBRARY
    if expected is not None:
        shutil.copyfile(expected, run_dir / a.INPUTS / expected.name)
    spec = optgen.pass_spec(cfg, layout)
    rendered = inputs.render(template, spec, library)
    kernel_arg = f"{a.INPUTS}/{kernel.name}"

    attrib_args = [kernel_arg, f"--pass-pipeline={rendered}", f"--attrib-probe-pipeline={spec}",
                   f"--attrib-follow-slice-chain={'true' if follow_slice_chain else 'false'}",
                   *([f"--attrib-fault={fault}"] if fault else [])]
    invocations = {
        "attrib": ([str(attrib.path), *attrib_args, f"--attrib-out={a.RECORDS}", *a.PRINT_FLAGS, "-o", a.OUTPUT],
                   a.STDERR),
        "attrib_traced": ([str(attrib.path), *attrib_args, f"--attrib-out={a.TRACED_RECORDS}", *a.PRINT_FLAGS,
                           *a.TRACE_FLAGS, "-o", "/dev/null"], a.TRACED_DUMPS),
        "stock": ([str(mlir_opt.path), kernel_arg, f"--pass-pipeline={rendered}", "-mlir-disable-threading",
                   *a.PRINT_FLAGS, "-o", a.STOCK_OUTPUT], a.STOCK_STDERR),
        "stock_traced": ([str(mlir_opt.path), kernel_arg, f"--pass-pipeline={rendered}", *a.PRINT_FLAGS,
                          *a.TRACE_FLAGS, "-o", "/dev/null"], a.STOCK_DUMPS),
    }
    recorded = {}
    for name, (argv, stderr_file) in invocations.items():
        p = _invoke(argv, run_dir)
        _write(run_dir / stderr_file, p.stderr)
        recorded[name] = {"argv": argv, "exit_code": p.returncode, "stderr": stderr_file}

    # The stock probe of every distinct module stock printed at a pass boundary.
    probes, probe_error = {}, None
    try:
        dumps = a.parse_dumps((run_dir / a.STOCK_DUMPS).read_text())
    except a.ArtifactError as e:
        dumps, probe_error = [], str(e)
    for dump in dumps:
        sha = a.sha256_bytes(dump.module.encode())
        if sha not in probes:
            probes[sha] = _stock_probe(dump.module, run_dir, mlir_opt, spec)
    _write(run_dir / a.STOCK_PROBES, json.dumps({"schema": "attribution.stock-probes/v1", "probe_pipeline": spec,
                                                 "parse_error": probe_error, "modules": probes}, indent=2) + "\n")

    m = {
        "schema": "attribution.manifest/v1",
        "timestamp_utc": timestamp,
        "kind": kind,
        "label": label,
        "combo": combo.id if combo else None,
        "registered_passes": list(combo.registered) if combo else None,
        "kernel": {"name": kernel.name, **_file_entry(kernel),
                   "expected": f"{a.INPUTS}/{expected.name}" if expected else None,
                   "expected_sha256": a.sha256_file(expected) if expected else None},
        "pipeline": {"name": pipeline.name, **_file_entry(pipeline), "rendered": rendered},
        "transform_library": {**_file_entry(inputs.LIBRARY), "path": a.LIBRARY} if library else None,
        "layout": layout,
        "probe_pipeline": spec,
        "follow_slice_chain": follow_slice_chain,
        "fault": fault,
        "registration": {"source": _rel(reg.path), "sha256": reg.sha256},
        "corpus": _file_entry(inputs.CORPUS),
        "options_yaml": _file_entry(optgen.CONFIG),
        "pin": {"options_yaml": optgen.pin_commit(cfg), "toolpaths": toolpaths.LLVM_PIN_COMMIT},
        "repos": repos,
        "tools": {n: {"path": str(t.path), "sha256": t.sha256} for n, t in tools.items()},
        "invocations": recorded,
        "working_directory": "the run directory; paths in argv are relative to it",
    }
    _write(run_dir / a.MANIFEST, json.dumps(m, indent=2) + "\n")

    d = a.load(run_dir, cfg)
    results = checks.run_all(d)
    doc = {"schema": "attribution.checks/v1", "run": run_dir.name, "kind": kind,
           "clean": checks.clean(results), "results": [r.to_json() for r in results]}
    designated = None
    if designated_check is not None:
        verdict = next(r.verdict for r in results if r.check == designated_check)
        designated = {"check": designated_check, "verdict": verdict, "tripped": verdict == "FAIL"}
        doc["designated"] = designated
    _write(run_dir / a.CHECKS, json.dumps(doc, indent=2) + "\n")
    _seal(run_dir)
    return {"run": run_dir.name, "kind": kind, "clean": doc["clean"], "designated": designated,
            "failed": [f"{r.check}(ERROR)" if r.verdict == "ERROR" else r.check
                       for r in results if r.verdict in ("FAIL", "ERROR")]}


def _line(s: dict) -> str:
    if s["designated"] is not None:
        d = s["designated"]
        return (f"{s['run']}: {d['check']} {'tripped' if d['tripped'] else 'NOT TRIPPED'}"
                f" (failed: {', '.join(s['failed']) or 'none'})")
    status = "PASS" if s["clean"] else "FAIL " + (", ".join(s["failed"]) or "a negative control did not trip")
    return f"{s['run']}: {status}"


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--combo", action="append", help="registered combination id; default: all")
    ap.add_argument("--validation-only", action="store_true", help="stop after the validation runs")
    ap.add_argument("--results", type=Path, default=inputs.RESULTS, help="directory for runs and the report")
    ap.add_argument("--allow-dirty", action="store_true", help="allow uncommitted git changes (dev only)")
    args = ap.parse_args()

    try:
        repos = toolpaths.repo_states(allow_dirty=args.allow_dirty)
    except toolpaths.ToolError as exc:
        print(f"attribution refused: {exc}", file=sys.stderr)
        return 2

    cfg = optgen.load()
    if optgen.pin_commit(cfg) != toolpaths.LLVM_PIN_COMMIT:
        print(f"options.yaml pin {optgen.pin_commit(cfg)} != toolpaths pin {toolpaths.LLVM_PIN_COMMIT}", file=sys.stderr)
        return 2
    layout, combos = inputs.load_corpus()
    reg = registration.load()
    if args.combo:
        unknown = sorted(set(args.combo) - {c.id for c in combos})
        if unknown:
            ap.error(f"unknown combination(s) {unknown}; corpus has {[c.id for c in combos]}")
        selected = [c for c in combos if c.id in args.combo]
    else:
        selected = combos
    problems = registration.gate(reg, layout, combos)
    if problems and not args.validation_only:
        print("registered runs may not start:\n  " + "\n  ".join(problems), file=sys.stderr)
        return 2
    vkernels = {v.kernel.name: v for v in inputs.validation_kernels(combos)}
    for name, (_, kernel) in [*checks.FAULTS.items(), *((n, (c, k)) for n, (c, k, _) in checks.CONFIG_CONTROLS.items())]:
        if kernel not in vkernels:
            ap.error(f"{name} runs on {kernel}, which is not a validation kernel")

    tools = {n: toolpaths.resolve(n) for n in TOOLS}
    timestamp = datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    args.results.mkdir(parents=True, exist_ok=True)
    common = dict(tools=tools, cfg=cfg, layout=layout, reg=reg, timestamp=timestamp, repos=repos)
    summaries, runs = [], []

    def do(label: str, **kw) -> None:
        run_dir = args.results / f"{timestamp}-{label}"
        summaries.append(run_one(label=label, run_dir=run_dir, **common, **kw))
        runs.append(run_dir)
        print(_line(summaries[-1]))

    for v in vkernels.values():
        do(f"validation-{v.kernel.stem}", kind="validation", kernel=v.kernel, pipeline=v.pipeline,
           expected=v.expected_path)
    for fault, (check, kname) in checks.FAULTS.items():
        v = vkernels[kname]
        do(f"fault-{fault}", kind="fault", kernel=v.kernel, pipeline=v.pipeline, expected=v.expected_path,
           fault=fault, designated_check=check)
    for name, (check, kname, chain) in checks.CONFIG_CONTROLS.items():
        v = vkernels[kname]
        do(f"control-{name}", kind="control", kernel=v.kernel, pipeline=v.pipeline, expected=v.expected_path,
           follow_slice_chain=chain, designated_check=check)
    validated = all(s["clean"] if s["designated"] is None else s["designated"]["tripped"] for s in summaries)

    if validated and not args.validation_only:
        for c in selected:
            do(c.id, kind="registered", kernel=c.kernel, pipeline=c.pipeline, combo=c)
    elif not validated:
        print("validation did not behave: registered runs not started", file=sys.stderr)

    rep = report.write(args.results, timestamp, runs, reg, combos)
    print(f"report: {_rel(args.results / rep['file'])}.{{json,md}}: {'VALID' if rep['valid'] else 'INVALID'}")
    only_dirty = (
        args.allow_dirty
        and bool(rep["problems"])
        and all(p.startswith("batch ran on dirty git working tree(s):") for p in rep["problems"])
    )
    ok = (rep["valid"] or only_dirty) and (args.validation_only or len(rep["registered"]) == len(selected))
    return 0 if ok else 1


if __name__ == "__main__":
    sys.exit(main())
