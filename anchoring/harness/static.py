"""Static deltas: attrib-opt on every (kernel, pipeline, size) the spans use, each span's deltas
and vote, and their comparison with the registration's signal-rule and tile-fuse-ordering tables.

    <results>/<UTC timestamp>-static/
      MANIFEST.json                  invocations (argv, exit code), tools, inputs, layout, probe pipeline
      inputs/kernels/<k>.<size>.mlir     each template instantiated at each size
      inputs/pipelines/<p>.pipeline      the pipeline templates the spans name
      inputs/libraries/<experiment>.mlir the Transform library of each pipeline's experiment
      attrib/<k>.<p>.<size>/records.jsonl, stderr.txt, output.mlir
      spans.json                     per span and size: boundary values, deltas, vote, direction,
                                     the registered row, and whether they match
      ordering-static.json           per tile-fuse ordering step and size: delta signs vs tile-fuse-ordering

A signal-rule mismatch is a volume mismatch against a registered table: `prepare` refuses to
continue. A tile-fuse-ordering mismatch is reported only: that section records signs predicted
from pass source, which are results, not gates.
"""

from __future__ import annotations

import json
from pathlib import Path

from pipeline import optgen
from . import inputs, registration, rundir, signal_rule

SCHEMA = "anchoring.static/v1"
ALLOWED_ATTRIB_SCHEMAS = frozenset({"attrib.run/v1"})
FOLLOW_SLICE_CHAIN = True      # as in attribution's registered runs


def kernel_file(kernel: str, label: str) -> str:
    return f"inputs/kernels/{kernel}.{label}.mlir"


def pipeline_file(pipeline: Path) -> str:
    return f"inputs/pipelines/{pipeline.stem}.pipeline"


def library_file(pipeline: Path) -> str:
    return f"inputs/libraries/{inputs.library_for(pipeline).parent.parent.name}.mlir"


def stage_inputs(run_dir: Path, corpus: inputs.Corpus, kernels: dict, spec: str) -> dict:
    """Copy and instantiate the inputs into run_dir/inputs. Returns {pipeline stem: rendered
    pipeline} with library paths relative to run_dir, and the file entries for the MANIFEST."""
    pipelines = {e.pipeline for s in corpus.spans for e in (s.reference, s.measured)}
    knames = {e.kernel for s in corpus.spans for e in (s.reference, s.measured)}
    entries, rendered = {"templates": {}, "kernels": {}, "pipelines": {}, "libraries": {}}, {}
    for k in sorted(knames):
        kern = kernels[k]
        entries["templates"][k] = rundir.file_entry(kern.template)
        text = kern.template.read_text()
        for size in kern.sizes:
            rel = kernel_file(k, inputs.size_label(size))
            rundir.write(run_dir / rel, inputs.instantiate(text, size))
            entries["kernels"][rel] = rundir.sha256_file(run_dir / rel)
    for p in sorted(pipelines):
        rundir.copy(p, run_dir / pipeline_file(p))
        entries["pipelines"][pipeline_file(p)] = rundir.file_entry(p)
        template = p.read_text()
        library = None
        if inputs.uses_library(template):
            library = library_file(p)
            if not (run_dir / library).exists():
                rundir.copy(inputs.library_for(p), run_dir / library)
                entries["libraries"][library] = rundir.file_entry(inputs.library_for(p))
        rendered[p.stem] = inputs.render(template, spec, library)
    return {"rendered": rendered, "entries": entries}


def endpoint_pairs(corpus: inputs.Corpus) -> list[tuple[str, Path]]:
    seen: dict[tuple[str, Path], None] = {}
    for s in corpus.spans:
        for e in (s.reference, s.measured):
            seen.setdefault((e.kernel, e.pipeline))
    return list(seen)


def records_dir(kernel: str, pipeline: Path, label: str) -> str:
    return f"attrib/{kernel}.{pipeline.stem}.{label}"


def read_records(path: Path) -> list[dict]:
    if not path.is_file():
        return []
    lines = [json.loads(l) for l in path.read_text().splitlines() if l.strip()]
    if not lines:
        return []
    schema = lines[0].get("schema")
    if schema not in ALLOWED_ATTRIB_SCHEMAS:
        raise signal_rule.SignalError(
            f"{path.name}: unsupported attrib-opt schema {schema!r}; allowed: {sorted(ALLOWED_ATTRIB_SCHEMAS)}"
        )
    return lines[1:]


def compute(run_dir: Path, corpus: inputs.Corpus, kernels: dict, reg: registration.Registration) -> tuple[dict, dict]:
    registered = {(r.span, r.size): r for r in reg.signal_rows}
    rows, mismatches = [], []
    for s in corpus.spans:
        for size in kernels[s.reference.kernel].sizes:
            label = inputs.size_label(size)
            row = {"span": s.id, "size": label, "scored": s.scored}
            try:
                vals = {}
                for side, e in (("reference", s.reference), ("measured", s.measured)):
                    recs = read_records(run_dir / records_dir(e.kernel, e.pipeline, label) / "records.jsonl")
                    vals[side] = signal_rule.boundary_value(recs, e.boundary)
                d = signal_rule.span_deltas(vals["reference"], vals["measured"])
                v = signal_rule.vote(d)
                row.update(reference=list(vals["reference"]), measured=list(vals["measured"]),
                           deltas=dict(zip(signal_rule.FIELDS, d)), vote=v, direction=signal_rule.direction(v))
            except (signal_rule.SignalError, KeyError) as e:
                row.update(error=str(e))
            reg_row = registered.get((s.id, label))
            row["registered"] = (dict(zip(signal_rule.FIELDS, reg_row.deltas)) | {"vote": reg_row.vote}
                                 if reg_row else None)
            row["match"] = bool(reg_row and "error" not in row and tuple(row["deltas"].values()) == reg_row.deltas)
            if not row["match"]:
                mismatches.append(f"{s.id} {label}: computed {row.get('deltas', row.get('error'))}, "
                                  f"registered {row['registered']}")
            rows.append(row)

    ordering_kernels = sorted({e.kernel for s in corpus.spans if s.ordering for e in (s.reference, s.measured)})
    stems = {e.pipeline.stem: e.pipeline for s in corpus.spans for e in (s.reference, s.measured)}
    steps = []
    for step, *signs in reg.tile_fuse_ordering:
        stem, _, entry = (x.strip() for x in step.partition(":"))
        key = f"{signal_rule.INTERPRETER}:{entry}"
        for k in ordering_kernels:
            for size in kernels[k].sizes:
                label = inputs.size_label(size)
                entry_ = {"step": step, "kernel": k, "size": label, "registered": signs}
                try:
                    recs = read_records(run_dir / records_dir(k, stems[stem], label) / "records.jsonl")
                    hits = [r for r in recs if signal_rule.record_key(r) == key]
                    if len(hits) != 1:
                        raise signal_rule.SignalError(f"{len(hits)} records with key {key}")
                    entry_["computed"] = list(signal_rule.step_signs(hits[0]))
                    entry_["match"] = entry_["computed"] == signs
                except (signal_rule.SignalError, KeyError) as e:
                    entry_.update(error=str(e), match=False)
                steps.append(entry_)
    spans_doc = {"schema": SCHEMA + "#spans", "fields": list(signal_rule.FIELDS), "rows": rows,
                 "mismatches": mismatches}
    ordering_doc = {"schema": SCHEMA + "#ordering-static", "steps": steps,
                    "mismatches": [f"{x['step']} {x['size']}: computed {x.get('computed', x.get('error'))}, "
                                   f"registered {x['registered']}" for x in steps if not x["match"]]}
    return spans_doc, ordering_doc


def run(run_dir: Path, *, tools: dict, cfg: dict, corpus: inputs.Corpus, kernels: dict,
        reg: registration.Registration, timestamp: str, repos: dict | None = None) -> dict:
    run_dir.mkdir(parents=True)
    spec = optgen.pass_spec(cfg, inputs.LAYOUT)
    staged = stage_inputs(run_dir, corpus, kernels, spec)
    attrib = tools["attrib-opt"]
    invocations = {}
    for k, p in endpoint_pairs(corpus):
        for size in kernels[k].sizes:
            label = inputs.size_label(size)
            d = records_dir(k, p, label)
            (run_dir / d).mkdir(parents=True)
            argv = [str(attrib.path), kernel_file(k, label), f"--pass-pipeline={staged['rendered'][p.stem]}",
                    f"--attrib-probe-pipeline={spec}",
                    f"--attrib-follow-slice-chain={'true' if FOLLOW_SLICE_CHAIN else 'false'}",
                    f"--attrib-out={d}/records.jsonl", "-mlir-print-debuginfo", "-o", f"{d}/output.mlir"]
            proc = rundir.invoke(argv, run_dir)
            rundir.write(run_dir / d / "stderr.txt", proc.stderr)
            invocations[d] = {"argv": argv, "exit_code": proc.returncode}

    spans_doc, ordering_doc = compute(run_dir, corpus, kernels, reg)
    rundir.write(run_dir / "spans.json", json.dumps(spans_doc, indent=2) + "\n")
    rundir.write(run_dir / "ordering-static.json", json.dumps(ordering_doc, indent=2) + "\n")
    failed = sorted(d for d, inv in invocations.items() if inv["exit_code"] != 0)
    manifest = {
        "schema": SCHEMA,
        "timestamp_utc": timestamp,
        "layout": inputs.LAYOUT,
        "probe_pipeline": spec,
        "follow_slice_chain": FOLLOW_SLICE_CHAIN,
        "rendered_pipelines": staged["rendered"],
        "inputs": staged["entries"] | {"corpus": rundir.file_entry(inputs.CORPUS),
                                       "kernels_json": rundir.file_entry(inputs.KERNELS),
                                       "options_yaml": rundir.file_entry(optgen.CONFIG)},
        "registration": {"source": rundir.rel_root(reg.path), "sha256": reg.sha256},
        "repos": repos,
        "harness": {"signal_rule.py": rundir.file_entry(Path(signal_rule.__file__))},
        "tools": {n: {"path": str(t.path), "sha256": t.sha256} for n, t in tools.items()},
        "invocations": invocations,
        "failed_invocations": failed,
        "signal_rule_mismatches": len(spans_doc["mismatches"]),
        "ordering_mismatches": len(ordering_doc["mismatches"]),
        "working_directory": "the run directory; paths in argv are relative to it",
    }
    rundir.write(run_dir / "MANIFEST.json", json.dumps(manifest, indent=2) + "\n")
    rundir.seal(run_dir)
    return {"run": run_dir.name, "failed": failed, "signal_rule_mismatches": spans_doc["mismatches"],
            "ordering_mismatches": ordering_doc["mismatches"]}
