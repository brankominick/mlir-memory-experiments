"""Run-directory conventions shared by the anchoring commands.

Every file in a run directory is created exclusively (an existing file is an error, never
overwritten), every invocation runs with the run directory as its working directory so argv paths
are relative to it, and a finished run directory is sealed read-only.
"""

from __future__ import annotations

import datetime
import hashlib
import os
from pathlib import Path
import subprocess

import toolpaths

TIMEOUT_S = 600


def timestamp() -> str:
    return datetime.datetime.now(datetime.timezone.utc).strftime("%Y%m%dT%H%M%SZ")


def rel_root(p: Path) -> str:
    p = p.resolve()
    return str(p.relative_to(toolpaths.ROOT)) if p.is_relative_to(toolpaths.ROOT) else str(p)


def sha256_bytes(data: bytes) -> str:
    return hashlib.sha256(data).hexdigest()


def sha256_file(p: Path) -> str | None:
    return sha256_bytes(p.read_bytes()) if p.is_file() else None


def file_entry(p: Path) -> dict:
    return {"source": rel_root(p), "sha256": sha256_file(p)}


def write(path: Path, data: bytes | str) -> None:
    path.parent.mkdir(parents=True, exist_ok=True)
    with open(path, "xb" if isinstance(data, bytes) else "x") as fh:
        fh.write(data)


def copy(src: Path, dst: Path) -> None:
    write(dst, src.read_bytes())


def invoke(argv: list[str], cwd: Path, timeout: int = TIMEOUT_S) -> subprocess.CompletedProcess:
    return subprocess.run(argv, cwd=cwd, capture_output=True, timeout=timeout)


def first_line(stderr: bytes) -> str:
    return (stderr.decode(errors="replace").strip().splitlines() or ["(no stderr)"])[0]


def seal(run_dir: Path) -> None:
    for dirpath, _, filenames in os.walk(run_dir, topdown=False):
        for f in filenames:
            os.chmod(os.path.join(dirpath, f), 0o444)
        os.chmod(dirpath, 0o555)
