"""Hardware anchoring: check the registration, compute the static deltas, build and check every
variant, and write the scripts that calibrate and measure on the machine (requiring sudo).

Run from the repo root:
    python -m anchoring.harness.measure gate
    python -m anchoring.harness.measure static [--results DIR] [--allow-dirty]
    python -m anchoring.harness.measure prepare [--results DIR] [--allow-dirty]

gate     Parses REGISTRATION.md and checks it against the inputs (registration.gate).
         Prints problems (which block prepare) and open questions (which must be settled
         before the cells they name are scored).
static   Runs attrib-opt on every (kernel, pipeline, size) used by the spans into <ts>-static/,
         comparing each span's deltas with the registered signal-rule table (static.py).
prepare  Refuses unless the gate is clear. Runs static and refuses on any signal-rule mismatch.
         Builds every variant into <ts>-prepared/ (build.py), runs B1-B7, and writes:
           <ts>-prepared/measure.sh     the registered measurement (sudo)
           <ts>-prepared/calibrate.sh   core probe, gate test, stride curve, A/A, counter checks,
                                        and the fault runs the run checks need as negative controls
         and creates the empty output directories <ts>-measured/ and <ts>-calibration/.
         Exit status 0 only if every build check passed.

Every MANIFEST records the SHA-256 of stats.py and signal_rule.py alongside REGISTRATION.md.
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path
import shlex
import sys

import toolpaths
from pipeline import optgen
from . import build, inputs, registration, rundir, signal_rule, static, stats

STATIC_TOOLS = ("attrib-opt",)
BUILD_TOOLS = ("mlir-opt", "mlir-translate", "opt", "llc", "clang", "anchor-bench")
AA_MANIFEST = "aa"
SCHEMA = "anchoring.prepared/v1"


def _load():
    corpus, kernels = inputs.load_corpus(), inputs.load_kernels()
    reg = registration.load()
    llvm_pipelines = inputs.load_llvm_pipelines()
    attribution_layout = json.loads(inputs.ATTRIBUTION_CORPUS.read_text())["layout"]
    problems, questions = registration.gate(reg, corpus, kernels, llvm_pipelines, attribution_layout)
    return corpus, kernels, reg, llvm_pipelines, problems, questions


def _print_gate(problems: list[str], questions: list[str]) -> None:
    print("gate: " + ("CLEAR" if not problems else f"{len(problems)} problem(s)"))
    for p in problems:
        print(f"  problem: {p}")
    for q in questions:
        print(f"  open question: {q}")


def _harness_hashes() -> dict:
    return {"stats.py": rundir.file_entry(Path(stats.__file__)),
            "signal_rule.py": rundir.file_entry(Path(signal_rule.__file__))}


def cmd_gate(_args) -> int:
    *_, problems, questions = _load()
    _print_gate(problems, questions)
    return 1 if problems else 0


def _static(results: Path, ts: str, corpus, kernels, reg, repos: dict) -> dict:
    cfg = optgen.load()
    if optgen.pin_commit(cfg) != toolpaths.LLVM_PIN_COMMIT:
        raise SystemExit(f"options.yaml pin {optgen.pin_commit(cfg)} != toolpaths pin {toolpaths.LLVM_PIN_COMMIT}")
    tools = {n: toolpaths.resolve(n) for n in STATIC_TOOLS}
    out = static.run(results / f"{ts}-static", tools=tools, cfg=cfg, corpus=corpus, kernels=kernels,
                     reg=reg, timestamp=ts, repos=repos)
    print(f"static: {rundir.rel_root(results / out['run'])}")
    for d in out["failed"]:
        print(f"  attrib-opt failed: {d}")
    print(f"  signal-rule table: {len(out['signal_rule_mismatches'])} mismatch(es)")
    for m in out["signal_rule_mismatches"]:
        print(f"    {m}")
    print(f"  tile-fuse-ordering (reported, not a gate): {len(out['ordering_mismatches'])} mismatch(es)")
    for m in out["ordering_mismatches"]:
        print(f"    {m}")
    return out


def cmd_static(args) -> int:
    try:
        repos = toolpaths.repo_states(allow_dirty=args.allow_dirty)
    except toolpaths.ToolError as exc:
        print(f"static refused: {exc}", file=sys.stderr)
        return 2
    corpus, kernels, reg, _, problems, questions = _load()
    _print_gate(problems, questions)
    out = _static(args.results, rundir.timestamp(), corpus, kernels, reg, repos)
    return 1 if out["failed"] or out["signal_rule_mismatches"] else 0


def cmd_prepare(args) -> int:
    try:
        repos = toolpaths.repo_states(allow_dirty=args.allow_dirty)
    except toolpaths.ToolError as exc:
        print(f"prepare refused: {exc}", file=sys.stderr)
        return 2
    corpus, kernels, reg, llvm_pipelines, problems, questions = _load()
    _print_gate(problems, questions)
    if problems:
        print("prepare refused: the registration gate is not clear", file=sys.stderr)
        return 2
    ts = rundir.timestamp()
    args.results.mkdir(parents=True, exist_ok=True)
    st = _static(args.results, ts, corpus, kernels, reg, repos)
    if st["failed"] or st["signal_rule_mismatches"]:
        print("prepare refused: the static deltas do not reproduce the registered signal-rule table "
              "(a volume mismatch: stop and ask)", file=sys.stderr)
        return 2

    cfg = optgen.load()
    spec = optgen.pass_spec(cfg, inputs.LAYOUT)
    tools = {n: toolpaths.resolve(n) for n in (*STATIC_TOOLS, *BUILD_TOOLS)}
    plans = inputs.plan_manifests(corpus, kernels)
    stages = inputs.load_completion()
    prep = args.results / f"{ts}-prepared"
    prep.mkdir()
    staged = static.stage_inputs(prep, corpus, kernels, spec)
    for src, name in ((inputs.COMPLETION, "completion.json"), (inputs.LLVM_PIPELINES, "llvm-pipelines.json")):
        rundir.copy(src, prep / "inputs" / name)
    record = build.build(prep, tools=tools, corpus=corpus, kernels=kernels, plans=plans, staged=staged, spec=spec,
                         stages=stages, llvm_pipelines=llvm_pipelines, aa_manifest=AA_MANIFEST)
    ok = all(c["verdict"] == "PASS" for c in record["checks"].values())

    p = reg.parameters
    proto = registration.PROTOCOL
    measured, calibration = f"{ts}-measured", f"{ts}-calibration"
    params = {"rounds": int(p["rounds"]), "warmup": int(p["warmup"]), "band_ghz": [float(x) for x in p["band_ghz"].split(",")],
              "thermal_gate_ghz": proto["thermal_gate_ghz"],
              "gate_max_wait_round_s": proto["gate_max_wait_round_s"],
              "gate_max_wait_run_s": proto["gate_max_wait_run_s"],
              "gate_ramp_ms": proto["gate_ramp_ms"],
              "flush_mb": proto["flush_mb"],
              "settle_ms": proto["settle_ms"],
              "reps_per_sample": dict(registration.REPS_PER_SAMPLE),
              "seed": build.SEED}
    rundir.write(prep / "build-checks.json", json.dumps(
        {"schema": SCHEMA + "#checks", "checks": record["checks"]}, indent=2) + "\n")
    runs = [m for m in record["manifests"] if m["manifest"] != AA_MANIFEST]
    order = [m for lp in llvm_pipelines for m in runs if m["llvm_pipeline"] == lp]
    aa = [m for m in record["manifests"] if m["manifest"] == AA_MANIFEST]
    bench = tools["anchor-bench"]
    driver_flags = registration.driver_flags()
    if ok:
        rundir.write(prep / "measure.sh", measure_script(bench, measured, order, params, driver_flags, rundir.rel_root(prep / "measure.sh")))
        rundir.write(prep / "calibrate.sh", calibrate_script(bench, calibration, aa, runs, params,
                                                             driver_flags,
                                                             rundir.rel_root(prep / "calibrate.sh")))
    manifest = {
        "schema": SCHEMA,
        "timestamp_utc": ts,
        "layout": inputs.LAYOUT,
        "bufferize": spec,
        "completion": stages,
        "llvm_pipelines": llvm_pipelines,
        "registered_llvm_pipeline": corpus.registered_llvm_pipeline,
        "measures": list(corpus.measures),
        "parameters": params,
        "static_run": st["run"],
        "registration": {"source": rundir.rel_root(reg.path), "sha256": reg.sha256},
        "repos": repos,
        "open_questions": questions,
        "harness": _harness_hashes(),
        "inputs": staged["entries"] | {"corpus": rundir.file_entry(inputs.CORPUS),
                                       "kernels_json": rundir.file_entry(inputs.KERNELS),
                                       "completion_json": rundir.file_entry(inputs.COMPLETION),
                                       "llvm_pipelines_json": rundir.file_entry(inputs.LLVM_PIPELINES),
                                       "options_yaml": rundir.file_entry(optgen.CONFIG)},
        "pin": {"options_yaml": optgen.pin_commit(cfg), "toolpaths": toolpaths.LLVM_PIN_COMMIT},
        "tools": {n: {"path": str(t.path), "sha256": t.sha256} for n, t in tools.items()},
        "sdk": record["sdk"],
        "manifests": record["manifests"],
        "measurement_order": [m["file"] for m in order],
        "outputs": {"measured": measured, "calibration": calibration},
        "build": {k: record[k] for k in ("variants", "roundtrip", "traces", "checks_runs")},
        "checks": {k: c["verdict"] for k, c in record["checks"].items()},
        "working_directory": "the prepared directory; paths in argv and manifests are relative to it",
    }
    rundir.write(prep / "MANIFEST.json", json.dumps(manifest, indent=2) + "\n")
    rundir.seal(prep)

    print(f"prepared: {rundir.rel_root(prep)}")
    for k, c in record["checks"].items():
        print(f"  {k}: {c['verdict']}" + "".join(f"\n    {f}" for f in c["failures"][:10])
              + (f"\n    ... {len(c['failures']) - 10} more" if len(c["failures"]) > 10 else ""))
    if not ok:
        print("prepare: build checks failed; no scripts written", file=sys.stderr)
        return 1
    for d in (measured, calibration):
        (args.results / d).mkdir()
    print(f"  manifests: {len(runs)} measurement, {len(aa)} A/A")
    print(f"  measure:   sudo bash {rundir.rel_root(prep / 'measure.sh')}")
    print(f"  calibrate: sudo bash {rundir.rel_root(prep / 'calibrate.sh')}")
    return 0



# Scripts


_PRELUDE = r"""#!/bin/bash
# {title}
# Written by `measure.py prepare`; this directory is sealed, so the script cannot drift from it.
#
# Run it yourself (it needs root for the hardware counters), from a foreground terminal, on AC power,
# with Low Power Mode off and nothing else running:
#     sudo bash {self}
# Output goes to {out}/ next to this directory; it must exist and be empty. Files written as root are
# handed back to you when the script exits.
set -u

die() {{ echo "{name}: $*" >&2; exit 2; }}
[ "$(id -u)" -eq 0 ] || die "run with sudo (hardware counters need root)"
[ -n "${{SUDO_UID:-}}" ] && [ -n "${{SUDO_GID:-}}" ] || die "run with sudo from your own account (SUDO_UID unset)"
HERE="$(cd "$(dirname "$0")" && pwd)"
cd "$HERE" || die "cannot cd to $HERE"
BENCH={bench}
BENCH_SHA256={bench_sha}
OUT=../{out}

got=$(shasum -a 256 "$BENCH" | cut -d' ' -f1)
[ "$got" = "$BENCH_SHA256" ] || die "anchor-bench changed since prepare (sha256 $got, prepared $BENCH_SHA256)"
shasum -a 256 -c dylibs.SHA256SUMS --quiet || die "a dylib changed since prepare"
[ -d "$OUT" ] || die "$OUT does not exist"
[ -z "$(ls -A "$OUT")" ] || die "$OUT is not empty: use a fresh prepare"

LOCKDIR=/tmp/anchor-bench-run.lock
mkdir "$LOCKDIR" 2>/dev/null || die "another anchor-bench script is running ($LOCKDIR exists)"
cleanup() {{
    rmdir "$LOCKDIR" 2>/dev/null || true
    chown -R "$SUDO_UID:$SUDO_GID" "$OUT"
}}
trap cleanup EXIT
exec > >(tee -a "$OUT/{name}.log") 2>&1
caffeinate -i -w $$ &
printf 'prepared\t%s\nmanifest_sha256\t%s\nstarted_utc\t%s\n' "$(basename "$HERE")" \
    "$(shasum -a 256 MANIFEST.json | cut -d' ' -f1)" "$(date -u +%Y%m%dT%H%M%SZ)" > "$OUT/PREPARED.tsv"
printf 'name\texit_code\tfinished_utc\targv\n' > "$OUT/runs.tsv"

step() {{  # step NAME ARGV... : run, log the exit code, never stop
    local name=$1; shift
    echo "== $name: $*"
    "$@"
    local rc=$?
    printf '%s\t%s\t%s\t%s\n' "$name" "$rc" "$(date -u +%Y%m%dT%H%M%SZ)" "$*" >> "$OUT/runs.tsv"
    echo "== $name: exit $rc"
    return $rc
}}
"""


def _q(s: str) -> str:
    return shlex.quote(s)


def _run_argv(manifest: str, size: str, out: str, params: dict, driver_flags: str, extra: tuple = (),
              rounds: int | None = None) -> str:
    reps = params["reps_per_sample"].get(size, 1)
    reps_args = ("--reps-per-sample", str(reps)) if reps > 1 else ()
    return " ".join(["\"$BENCH\" run", "--manifest", _q(manifest), "--out", f"\"$OUT\"/{_q(out)}",
                     "--rounds", str(rounds or params["rounds"]), "--warmup", str(params["warmup"]),
                     *driver_flags.split(), "--gate-max-wait-s", str(params["gate_max_wait_round_s"]),
                     *reps_args, *extra])


def measure_script(bench, out: str, order: list[dict], params: dict, driver_flags: str, self_rel: str) -> str:
    gate_flag = registration.gate_flag()
    ramp_flag = f"--gate-ramp-ms {params['gate_ramp_ms']}"
    s = _PRELUDE.format(title="Registered hardware anchoring measurement (REGISTRATION.md).",
                        self=self_rel, out=out, name="measure", bench=_q(str(bench.path)), bench_sha=bench.sha256)
    s += f"""
# Thermal gate check: exercises immediate and post-sleep ramp; abort if it cannot pass.
step gatetest "$BENCH" gatetest {gate_flag} {ramp_flag} || die "gatetest failed: let the machine cool, check power and Low Power Mode, then rerun"

"""
    for m in order:
        name = f"{m['manifest']}-{m['size']}-{m['llvm_pipeline']}"
        s += f"step {name} {_run_argv(m['file'], m['size'], name, params, driver_flags)}\n"
    s += """
step coreprobe-end "$BENCH" coreprobe
echo "measure: done; exit codes in $OUT/runs.tsv"
"""
    return s


def calibrate_script(bench, out: str, aa: list[dict], runs: list[dict], params: dict, driver_flags: str,
                     self_rel: str) -> str:
    gate_flag = registration.gate_flag()
    ramp_flag = f"--gate-ramp-ms {params['gate_ramp_ms']}"
    s = _PRELUDE.format(title="Hardware anchoring calibration and negative controls.",
                        self=self_rel, out=out, name="calibrate", bench=_q(str(bench.path)), bench_sha=bench.sha256)
    s += f"""
step coreprobe "$BENCH" coreprobe
step gatetest "$BENCH" gatetest {gate_flag} {ramp_flag} || die "gatetest failed: let the machine cool, check power and Low Power Mode, then rerun"
step stride "$BENCH" stride --out "$OUT"/stride --reps 3

# A/A across all 12 sizes (k1_matmul_transposed, k2_transpose_add, k3_elemwise_chain) x 2 LLVM
# pipelines: two byte-identical copies loaded as separate images under the registered procedure.
"""
    for m in aa:
        name = f"aa-{m['size']}-{m['llvm_pipeline']}"
        s += f"step {name} {_run_argv(m['file'], m['size'], name, params, driver_flags)}\n"
    pick = next((m for m in aa if m["llvm_pipeline"] == "primary" and "K1024" in m["size"]), aa[0])
    small = next(m for m in runs if m["llvm_pipeline"] == "primary")
    s += f"""
# Counter and alignment diagnostics on K1024 A/A:
step counters-rotate1 {_run_argv(pick['file'], pick['size'], 'counters-rotate1', params, driver_flags, ('--kpc-rotate', '1'))}
step counters-user-only {_run_argv(pick['file'], pick['size'], 'counters-user-only', params, driver_flags, ('--kpc-user-only',))}
step aa-align-offset-4096 {_run_argv(pick['file'], pick['size'], 'aa-align-offset-4096', params, driver_flags, ('--align-offset-bytes', '4096'))}

# Negative controls for the run checks: each fault must make its check fail.
#   blocked         schedule is variant-major, not interleaved (R6); a full timed run
#   corrupt-output  first variant's output is perturbed: correctness fails, nothing timed (R1); exit 3
#   wrong-dylib     first variant's expected sha256 is wrong: refused before loading (R4); exit 4
step fault-blocked {_run_argv(small['file'], small['size'], 'fault-blocked', params, driver_flags, ('--fault', 'blocked'), rounds=30)}
step fault-corrupt-output {_run_argv(small['file'], small['size'], 'fault-corrupt-output', params, driver_flags, ('--fault', 'corrupt-output'), rounds=30)}
step fault-wrong-dylib {_run_argv(small['file'], small['size'], 'fault-wrong-dylib', params, driver_flags, ('--fault', 'wrong-dylib'), rounds=30)}

step coreprobe-end "$BENCH" coreprobe
echo "calibrate: done; exit codes in $OUT/runs.tsv (faults: blocked 0, corrupt-output 3, wrong-dylib 4 expected)"
"""
    return s


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    sub.add_parser("gate", help="check the registration against the inputs")
    for name in ("static", "prepare"):
        sp = sub.add_parser(name)
        sp.add_argument("--results", type=Path, default=inputs.RESULTS, help="directory for run directories")
        sp.add_argument("--allow-dirty", action="store_true", help="allow uncommitted git changes (dev only)")
    args = ap.parse_args()
    return {"gate": cmd_gate, "static": cmd_static, "prepare": cmd_prepare}[args.cmd](args)


if __name__ == "__main__":
    sys.exit(main())
