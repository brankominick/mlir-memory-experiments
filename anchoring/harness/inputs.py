"""The anchoring experiment's inputs, loaded closed-world: an unexpected key is an error.

    anchoring/
      corpus.json                 spans: (reference, measured) boundaries, grouped into manifests
      config/kernels.json         per kernel: template, attribution kernel, family, symbol, sizes
      config/completion.json      the completion pipeline every variant runs after its prefix
      config/llvm-pipelines.json  opt passes and llc flags per LLVM pipeline (primary, secondary)
      kernels/<k>.mlir.in         kernel templates; @TOKEN@ is a size parameter
      pipelines/<p>.pipeline      pass pipeline templates (spans may also name attribution's)
      transforms/library.mlir     Transform named sequences for this experiment's pipelines

A pipeline's {TRANSFORM_LIB} is the library of the experiment the pipeline belongs to
(`<experiment>/transforms/library.mlir`), because each library defines the entry points its
own pipelines name.

A boundary names an IR state inside a pipeline: `before:<pass key>`, `after:<pass key>`, or
`end` (the last state before the final {BUFFERIZE}). Its prefix is the pipeline's top-level
passes up to that state; a variant is prefix + completion pipeline + LLVM pipeline.
"""

from __future__ import annotations

from dataclasses import dataclass
import json
from pathlib import Path
import re

import toolpaths

EXPERIMENT = Path(__file__).resolve().parent.parent
ROOT = toolpaths.ROOT
CORPUS = EXPERIMENT / "corpus.json"
KERNELS = EXPERIMENT / "config" / "kernels.json"
COMPLETION = EXPERIMENT / "config" / "completion.json"
LLVM_PIPELINES = EXPERIMENT / "config" / "llvm-pipelines.json"
REGISTRATION = EXPERIMENT / "registration" / "REGISTRATION.md"
RESULTS = EXPERIMENT / "results"

# The layout preset of every {BUFFERIZE} and of attrib-opt's probe. completion.json requires the
# executed bufferization to be the one attribution measured, so this must equal the attribution
# corpus's layout (registration.gate checks it). The anchoring inputs do not name a preset.
LAYOUT = "identity"
ATTRIBUTION_CORPUS = ROOT / "attribution" / "corpus.json"

BUFFERIZE = "{BUFFERIZE}"
TRANSFORM_LIB = "{TRANSFORM_LIB}"
_PLACEHOLDER = re.compile(r"\{[A-Z_]+\}")
_TOKEN = re.compile(r"@([A-Z]+)@")
INTERPRETER = "transform-interpreter"
_ENTRY_POINT = re.compile(r"[{ ]entry-point=(?P<entry>[^ }]+)")
END = "end"


class InputError(ValueError):
    pass


def _closed(obj: dict, required: set[str], where: str, optional: set[str] = frozenset()) -> None:
    keys = set(obj)
    if not required <= keys or not keys <= required | optional:
        raise InputError(f"{where}: keys {sorted(keys)}, expected {sorted(required)}"
                         + (f" plus optionally {sorted(optional)}" if optional else ""))


def rel(p: Path) -> str:
    """A path relative to the repo root, as the corpus writes it."""
    return str(p.resolve().relative_to(ROOT))



# Kernels and sizes


@dataclass(frozen=True)
class Kernel:
    name: str
    template: Path
    attribution_kernel: Path
    family: str
    symbol: str
    attribution_size: dict
    sizes: tuple            # of dicts, in file order


def size_label(size: dict) -> str:
    """M64_N96_K128: the registration's row label, keys in file order."""
    return "_".join(f"{k}{v}" for k, v in size.items())


_KERNELS_KEYS = {"_comment", "kernels"}
_KERNEL_KEYS = {"template", "attribution_kernel", "family", "symbol", "attribution_size", "proposed_sizes"}


def load_kernels(path: Path = KERNELS) -> dict[str, Kernel]:
    data = json.loads(path.read_text())
    _closed(data, _KERNELS_KEYS, path.name)
    out = {}
    for name, k in data["kernels"].items():
        _closed(k, _KERNEL_KEYS, f"{path.name} {name}", {"size_rationale"})
        template = EXPERIMENT / k["template"]
        attribution = ROOT / k["attribution_kernel"]
        for p in (template, attribution):
            if not p.is_file():
                raise InputError(f"{path.name} {name}: missing {p}")
        sizes = tuple(k["proposed_sizes"])
        if not sizes or any(list(s) != list(k["attribution_size"]) for s in sizes):
            raise InputError(f"{path.name} {name}: every size must have the attribution size's keys, in order")
        if len({size_label(s) for s in sizes}) != len(sizes):
            raise InputError(f"{path.name} {name}: duplicate size")
        out[name] = Kernel(name, template, attribution, k["family"], k["symbol"], dict(k["attribution_size"]), sizes)
    return out


def instantiate(template: str, size: dict) -> str:
    """Replace each @TOKEN@ with its size. Raises on a token the size lacks, or a size the
    template never uses."""
    used = set(_TOKEN.findall(template))
    if used != set(size):
        raise InputError(f"template tokens {sorted(used)} != size keys {sorted(size)}")
    return _TOKEN.sub(lambda m: str(size[m.group(1)]), template)



# Pipelines and boundaries


def library_for(pipeline: Path) -> Path:
    """The Transform library of the experiment that owns the pipeline."""
    return pipeline.resolve().parent.parent / "transforms" / "library.mlir"


def uses_library(template: str) -> bool:
    return TRANSFORM_LIB in template


def render(template: str, bufferize: str, library: str | None) -> str:
    text = template.strip()
    unknown = set(_PLACEHOLDER.findall(text)) - {BUFFERIZE, TRANSFORM_LIB}
    if unknown:
        raise InputError(f"unknown placeholder(s) {sorted(unknown)} in pipeline {text!r}")
    if uses_library(text):
        if library is None:
            raise InputError("pipeline uses {TRANSFORM_LIB} but no library path was given")
        text = text.replace(TRANSFORM_LIB, library)
    return text.replace(BUFFERIZE, bufferize)


def split_top(seq: str) -> list[str]:
    """Split a comma-separated pass list at depth 0 of braces and parentheses."""
    out, depth, cur = [], 0, []
    for ch in seq:
        if ch in "{(":
            depth += 1
        elif ch in "})":
            depth -= 1
            if depth < 0:
                raise InputError(f"unbalanced {seq!r}")
        if ch == "," and depth == 0:
            out.append("".join(cur).strip())
            cur = []
        else:
            cur.append(ch)
    if depth:
        raise InputError(f"unbalanced {seq!r}")
    if "".join(cur).strip():
        out.append("".join(cur).strip())
    return out


def module_passes(rendered: str) -> list[str]:
    """The top-level passes of builtin.module(...)."""
    head = "builtin.module("
    if not rendered.startswith(head) or not rendered.endswith(")"):
        raise InputError(f"not a builtin.module(...) pipeline: {rendered!r}")
    return split_top(rendered[len(head):-1])


def pass_key(element: str) -> str:
    """The registration's pass key of one pipeline element: the pass argument, or
    transform-interpreter:<entry-point>."""
    name = re.split(r"[{(]", element, maxsplit=1)[0]
    if name != INTERPRETER:
        return name
    m = _ENTRY_POINT.search(element)
    if not m:
        raise InputError(f"{INTERPRETER} without an entry-point: {element!r}")
    return f"{INTERPRETER}:{m['entry']}"


def prefix_length(passes: list[str], bufferize: str, boundary: str) -> int:
    """How many top-level passes run before the boundary's state. The last pass must be the
    final {BUFFERIZE}, and a named pass key must occur exactly once before it."""
    if not passes or passes[-1] != bufferize:
        raise InputError(f"pipeline does not end with the bufferization {bufferize!r}")
    keys = [pass_key(p) for p in passes[:-1]]
    if boundary == END:
        return len(keys)
    when, sep, key = boundary.partition(":")
    if not sep or when not in ("before", "after"):
        raise InputError(f"bad boundary {boundary!r}")
    hits = [i for i, k in enumerate(keys) if k == key]
    if len(hits) != 1:
        raise InputError(f"boundary {boundary!r}: pass key occurs {len(hits)} times in {keys}")
    return hits[0] + (1 if when == "after" else 0)


def boundary_slug(boundary: str) -> str:
    return boundary.replace(":", "-")



# Corpus


@dataclass(frozen=True)
class Endpoint:
    kernel: str
    pipeline: Path          # absolute
    pipeline_ref: str       # as written: relative to the repo root
    boundary: str

    def variant_id(self) -> str:
        return f"{self.kernel}.{self.pipeline.stem}.{boundary_slug(self.boundary)}"


@dataclass(frozen=True)
class Span:
    id: str
    manifest: str
    reference: Endpoint
    measured: Endpoint
    kind: str               # "transition" unless the corpus says otherwise
    ordering: bool
    scored: bool
    identical_to: str | None
    telescopes_into: tuple


@dataclass(frozen=True)
class Corpus:
    measures: tuple
    registered_llvm_pipeline: str
    manifests: dict         # name -> tuple of kernel names
    spans: tuple


_CORPUS_KEYS = {"_comment", "measures", "registered_llvm_pipeline", "manifests", "spans"}
_SPAN_KEYS = {"id", "manifest", "reference", "measured"}
_SPAN_OPTIONAL = {"kind", "ordering", "scored", "identical_to", "telescopes_into", "_note"}
_ENDPOINT_KEYS = {"kernel", "pipeline", "boundary"}


def _endpoint(e: dict, where: str) -> Endpoint:
    _closed(e, _ENDPOINT_KEYS, where)
    p = ROOT / e["pipeline"]
    if not p.is_file():
        raise InputError(f"{where}: missing {e['pipeline']}")
    return Endpoint(e["kernel"], p, e["pipeline"], e["boundary"])


def load_corpus(path: Path = CORPUS) -> Corpus:
    data = json.loads(path.read_text())
    _closed(data, _CORPUS_KEYS, path.name)
    spans, seen = [], set()
    for i, s in enumerate(data["spans"]):
        where = f"{path.name} spans[{i}]"
        _closed(s, _SPAN_KEYS, where, _SPAN_OPTIONAL)
        if s["id"] in seen:
            raise InputError(f"{where}: duplicate span id {s['id']!r}")
        seen.add(s["id"])
        if s["manifest"] not in data["manifests"]:
            raise InputError(f"{where}: unknown manifest {s['manifest']!r}")
        spans.append(Span(s["id"], s["manifest"], _endpoint(s["reference"], where + " reference"),
                          _endpoint(s["measured"], where + " measured"), s.get("kind", "transition"),
                          bool(s.get("ordering", False)), bool(s.get("scored", True)), s.get("identical_to"),
                          tuple(s.get("telescopes_into", ()))))
    ids = {s.id for s in spans}
    for s in spans:
        for other in ([s.identical_to] if s.identical_to else []) + list(s.telescopes_into):
            if other not in ids:
                raise InputError(f"{path.name} {s.id}: refers to unknown span {other!r}")
    return Corpus(tuple(data["measures"]), data["registered_llvm_pipeline"],
                  {m: tuple(ks) for m, ks in data["manifests"].items()}, tuple(spans))


def load_llvm_pipelines(path: Path = LLVM_PIPELINES) -> dict[str, dict]:
    data = json.loads(path.read_text())
    out = {}
    for name, cfg in data.items():
        if name.startswith("_"):
            continue
        _closed(cfg, {"name", "opt_passes", "llc_flags", "why"}, f"{path.name} {name}", {"remarks_filter"})
        out[name] = cfg
    return out


_COMPLETION_STAGES = ("stage_a_bufferize", "stage_b_dealloc", "stage_c_lower")


def load_completion(path: Path = COMPLETION) -> dict[str, list[str]]:
    data = json.loads(path.read_text())
    stages = {k: v for k, v in data.items() if k.startswith("stage_")}
    if tuple(stages) != _COMPLETION_STAGES:
        raise InputError(f"{path.name}: stages {list(stages)}, expected {list(_COMPLETION_STAGES)}")
    for k in data:
        if not (k.startswith("stage_") or k.startswith("why_") or k == "_comment"):
            raise InputError(f"{path.name}: unexpected key {k!r}")
    count = sum(p.count(BUFFERIZE) for s in stages.values() for p in s)
    if stages["stage_a_bufferize"][0] != BUFFERIZE or count != 1:
        raise InputError(f"{path.name}: {BUFFERIZE} must be stage A's first pass and appear nowhere else")
    return stages



# Manifests: which variants run together, at which sizes


@dataclass(frozen=True)
class ManifestPlan:
    name: str
    kernels: tuple
    sizes: tuple            # of size dicts, shared by every kernel in the manifest
    variants: tuple         # of Endpoint, distinct by variant id, in first-use order


def plan_manifests(corpus: Corpus, kernels: dict[str, Kernel]) -> list[ManifestPlan]:
    out = []
    for name, knames in corpus.manifests.items():
        for k in knames:
            if k not in kernels:
                raise InputError(f"manifest {name}: unknown kernel {k!r}")
        sizes = kernels[knames[0]].sizes
        if any(kernels[k].sizes != sizes for k in knames):
            raise InputError(f"manifest {name}: kernels {list(knames)} must share sizes")
        variants: dict[str, Endpoint] = {}
        for s in corpus.spans:
            if s.manifest != name:
                continue
            for e in (s.reference, s.measured):
                if e.kernel not in knames:
                    raise InputError(f"span {s.id}: kernel {e.kernel!r} is not in manifest {name}")
                prev = variants.setdefault(e.variant_id(), e)
                if prev != e:
                    raise InputError(f"variant id {e.variant_id()} names two endpoints")
        if not variants:
            raise InputError(f"manifest {name} has no spans")
        out.append(ManifestPlan(name, tuple(knames), sizes, tuple(variants.values())))
    stems: dict[str, Path] = {}
    for m in out:
        for v in m.variants:
            if stems.setdefault(v.pipeline.stem, v.pipeline) != v.pipeline:
                raise InputError(f"two pipelines named {v.pipeline.stem}: variant ids would collide")
    return out
