"""Layered tool-path, LLVM-pin, and 3-repo git provenance resolver for mlir-memory-experiments.

Delegates instrument tools (prediction-opt, attrib-opt, mlir-opt) and the LLVM pin commit
to deps/mlir-memattr/toolpaths.py, and resolves anchoring's own binaries (anchor-bench, opt,
llc, and real Xcode toolchain clang).

Environment overrides:
  LLVM_BUILD        LLVM/MLIR build dir (default: ~/dev/llvm-project/build)
  INSTRUMENT_BUILD  mlir-memattr build dir (default: deps/mlir-memattr/build)
  BENCH_BUILD       anchor-bench build dir (default: bench/build)
  ANCHOR_CLANG      Explicit clang binary path (default: xcrun --find clang)
"""

from __future__ import annotations

import importlib.util
import json
import os
from pathlib import Path
import shutil
import subprocess
import sys

ROOT = Path(__file__).resolve().parent
DEPS_INSTRUMENT = ROOT / "deps" / "mlir-memattr"
DEPS_COUNTERS = ROOT / "deps" / "hw-counters"


def _load_instrument_toolpaths():
    mod_path = DEPS_INSTRUMENT / "toolpaths.py"
    if not mod_path.is_file():
        raise RuntimeError(
            f"missing {mod_path}; initialize submodules with `git submodule update --init`"
        )
    spec = importlib.util.spec_from_file_location("_mlir_memattr_toolpaths", mod_path)
    mod = importlib.util.module_from_spec(spec)
    assert spec.loader is not None
    sys.modules[spec.name] = mod
    spec.loader.exec_module(mod)
    return mod


_INST = _load_instrument_toolpaths()

LLVM_PIN_COMMIT: str = _INST.LLVM_PIN_COMMIT
Tool = _INST.Tool
ToolError = _INST.ToolError
sha256_file = _INST.sha256_file
check_llvm_pin = _INST.check_llvm_pin

_INSTRUMENT_TOOLS = frozenset({"prediction-opt", "attrib-opt", "mlir-opt"})
_LLVM_BUILD = ("LLVM_BUILD", Path.home() / "dev/llvm-project/build")
_BENCH_BUILD = ("BENCH_BUILD", ROOT / "bench" / "build")

_LOCAL_TOOLS = {
    "mlir-translate": (*_LLVM_BUILD, "bin/mlir-translate"),
    "opt": (*_LLVM_BUILD, "bin/opt"),
    "llc": (*_LLVM_BUILD, "bin/llc"),
    "anchor-bench": (*_BENCH_BUILD, "anchor-bench"),
}


def _build_dir(env: str, default: Path) -> Path:
    return Path(os.environ[env]) if env in os.environ else default


def _resolve_clang() -> Path:
    if "ANCHOR_CLANG" in os.environ:
        p = Path(os.environ["ANCHOR_CLANG"]).resolve()
    else:
        p = None
        if sys.platform == "darwin":
            proc = subprocess.run(["xcrun", "--find", "clang"], capture_output=True, text=True)
            if proc.returncode == 0 and proc.stdout.strip():
                p = Path(proc.stdout.strip()).resolve()
        if p is None:
            found = shutil.which("clang")
            if not found:
                raise ToolError("cannot find clang via xcrun or PATH (set ANCHOR_CLANG)")
            p = Path(found).resolve()
    if sys.platform == "darwin" and p == Path("/usr/bin/clang"):
        raise ToolError("resolved macOS /usr/bin/clang stub instead of Xcode toolchain clang")
    if not p.is_file() or not os.access(p, os.X_OK):
        raise ToolError(f"clang is missing or not executable: {p}")
    return p


def resolve(name: str) -> Tool:
    if name in _INSTRUMENT_TOOLS:
        # Delegate to mlir-memattr's resolver (which checks LLVM_PIN_COMMIT for mlir-opt).
        return _INST.resolve(name)
    if name == "clang":
        path = _resolve_clang()
        return Tool(name="clang", path=path, sha256=sha256_file(path))
    if name not in _LOCAL_TOOLS:
        known = sorted(_INSTRUMENT_TOOLS | set(_LOCAL_TOOLS) | {"clang"})
        raise ToolError(f"unknown tool {name!r}; known: {', '.join(known)}")
    env, default, rel = _LOCAL_TOOLS[name]
    build = _build_dir(env, default)
    path = (build / rel).resolve()
    if not path.is_file() or not os.access(path, os.X_OK):
        raise ToolError(f"missing or not executable: {path} ({env}={build})")
    if env == "LLVM_BUILD":
        check_llvm_pin(build)
    return Tool(name=name, path=path, sha256=sha256_file(path))


def git_state(repo: Path = ROOT, *, allow_dirty: bool = False) -> dict:
    return _INST.git_state(repo, allow_dirty=allow_dirty)


def repo_states(*, allow_dirty: bool = False) -> dict[str, dict]:
    """Record commit, exact tag, and dirty status across all three pinned repos."""
    return {
        "mlir-memory-experiments": git_state(ROOT, allow_dirty=allow_dirty),
        "mlir-memattr": git_state(DEPS_INSTRUMENT, allow_dirty=allow_dirty),
        "hw-counters": git_state(DEPS_COUNTERS, allow_dirty=allow_dirty),
    }


if __name__ == "__main__":
    all_names = ("prediction-opt", "attrib-opt", "mlir-opt", "mlir-translate", "opt", "llc", "clang", "anchor-bench")
    out, failed = {}, False
    for tool_name in all_names:
        try:
            t = resolve(tool_name)
            out[tool_name] = {"path": str(t.path), "sha256": t.sha256}
        except ToolError as exc:
            out[tool_name] = {"error": str(exc)}
            failed = True
    print(json.dumps(out, indent=2))
    raise SystemExit(1 if failed else 0)
