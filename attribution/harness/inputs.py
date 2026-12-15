"""The attribution experiment's inputs: the registered corpus, the validation kernels, and
the pipeline templates.

    attribution/
      corpus.json                 registered (kernel, pipeline) combinations
      kernels/<k>.mlir            registered kernels, and validation kernels
      kernels/<k>.expected.json   only beside a validation kernel: its pipeline and hand-derived expectations
      pipelines/<p>.pipeline      pass pipeline templates
      transforms/library.mlir     Transform named sequences, preloaded by pipelines that use {TRANSFORM_LIB}

A kernel is a validation kernel if and only if an expectations file sits beside it. The
registration requires validation runs to use kernels separate from the registered ones,
so a kernel that is both is refused.
"""

from __future__ import annotations

from dataclasses import dataclass
import json
from pathlib import Path
import re

EXPERIMENT = Path(__file__).resolve().parent.parent
KERNELS = EXPERIMENT / "kernels"
PIPELINES = EXPERIMENT / "pipelines"
LIBRARY = EXPERIMENT / "transforms" / "library.mlir"
CORPUS = EXPERIMENT / "corpus.json"
REGISTRATION = EXPERIMENT / "registration" / "REGISTRATION.md"
RESULTS = EXPERIMENT / "results"
EXPECTED_SUFFIX = ".expected.json"

# Pipeline template placeholders. The pass options inside a pipeline also use braces
# ({block-factors=...}), so a placeholder is braces around upper-case letters only.
BUFFERIZE = "{BUFFERIZE}"
TRANSFORM_LIB = "{TRANSFORM_LIB}"
_PLACEHOLDER = re.compile(r"\{[A-Z_]+\}")

_CORPUS_KEYS = {"_comment", "layout", "combos"}
_COMBO_KEYS = {"id", "kernel", "pipeline", "registered"}


class InputError(ValueError):
    pass


@dataclass(frozen=True)
class Combo:
    id: str
    kernel: Path            # absolute
    pipeline: Path          # absolute
    registered: tuple[str, ...]
    kernel_ref: str         # as written in corpus.json, relative to the experiment directory
    pipeline_ref: str


@dataclass(frozen=True)
class ValidationKernel:
    kernel: Path
    pipeline: Path
    expected_path: Path
    expected: dict


def _closed(obj: dict, keys: set[str], where: str) -> None:
    if set(obj) != keys:
        raise InputError(f"{where}: keys {sorted(obj)}, expected exactly {sorted(keys)}")


def load_corpus(path: Path = CORPUS) -> tuple[str, list[Combo]]:
    """The corpus's layout preset and its combinations, in file order."""
    data = json.loads(path.read_text())
    _closed(data, _CORPUS_KEYS, path.name)
    combos, seen = [], set()
    for i, c in enumerate(data["combos"]):
        _closed(c, _COMBO_KEYS, f"{path.name} combos[{i}]")
        if c["id"] in seen:
            raise InputError(f"{path.name}: duplicate combo id {c['id']!r}")
        seen.add(c["id"])
        kernel, pipeline = EXPERIMENT / c["kernel"], EXPERIMENT / c["pipeline"]
        for p in (kernel, pipeline):
            if not p.is_file():
                raise InputError(f"{path.name} {c['id']}: missing {p.relative_to(EXPERIMENT)}")
        registered = tuple(c["registered"])
        if not registered or len(set(registered)) != len(registered):
            raise InputError(f"{path.name} {c['id']}: registered passes must be non-empty and distinct")
        combos.append(Combo(c["id"], kernel, pipeline, registered, c["kernel"], c["pipeline"]))
    return data["layout"], combos


def validation_kernels(corpus: list[Combo]) -> list[ValidationKernel]:
    """Every kernel with an expectations file beside it, in name order."""
    registered = {c.kernel for c in corpus}
    out = []
    for exp_path in sorted(KERNELS.glob("*" + EXPECTED_SUFFIX)):
        expected = json.loads(exp_path.read_text())
        kernel = KERNELS / expected["kernel"]
        if kernel.name != exp_path.name[: -len(EXPECTED_SUFFIX)] + ".mlir":
            raise InputError(f"{exp_path.name} names kernel {expected['kernel']!r}")
        if not kernel.is_file():
            raise InputError(f"{exp_path.name}: missing {kernel.name}")
        if kernel in registered:
            raise InputError(f"{kernel.name} is both a validation kernel and a registered kernel")
        pipeline = PIPELINES / expected["pipeline"]
        if not pipeline.is_file():
            raise InputError(f"{exp_path.name}: missing pipeline {expected['pipeline']}")
        out.append(ValidationKernel(kernel, pipeline, exp_path, expected))
    return out


def uses_library(template: str) -> bool:
    return TRANSFORM_LIB in template


def render(template: str, bufferize: str, library: str | None) -> str:
    """Fill a pipeline template. Raises on an unknown placeholder, or on {TRANSFORM_LIB}
    without a library path."""
    text = template.strip()
    unknown = set(_PLACEHOLDER.findall(text)) - {BUFFERIZE, TRANSFORM_LIB}
    if unknown:
        raise InputError(f"unknown placeholder(s) {sorted(unknown)} in pipeline {text!r}")
    if uses_library(text):
        if library is None:
            raise InputError("pipeline uses {TRANSFORM_LIB} but no library path was given")
        text = text.replace(TRANSFORM_LIB, library)
    return text.replace(BUFFERIZE, bufferize)
