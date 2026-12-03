"""Provenance helpers shared by the Study 2 runners and analyses (same stamp as Study 1's `analysis_lib.run_meta`)."""

from __future__ import annotations

import datetime
import hashlib
import platform
import subprocess
import sys
from pathlib import Path
from typing import Sequence


def sha256(path: Path) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def run_meta(inputs: Sequence[Path], extra: dict | None = None) -> dict:
    """Provenance stamp written next to every result: validator identity, environment, input checksums."""

    def git(*args: str) -> str:
        return subprocess.run(["git", *args], capture_output=True, text=True).stdout.strip()

    import importlib.metadata

    import fastssv

    dirty = bool(git("status", "--porcelain"))
    meta = {
        "date": datetime.datetime.now().isoformat(timespec="seconds"),
        "git_commit": git("rev-parse", "HEAD"),
        "git_describe": git("describe", "--tags", "--always", "--dirty"),
        "git_dirty": dirty,
        # A dirty tree is only reproducible if the diff itself is identified.
        "working_tree_diff_sha256": hashlib.sha256(git("diff", "HEAD", "--", "src").encode()).hexdigest()
        if dirty
        else None,
        "fastssv_version": importlib.metadata.version("fastssv"),
        "rule_count": len(fastssv.get_all_rules()),
        "sqlglot_version": importlib.metadata.version("sqlglot"),
        "python": sys.version.split()[0],
        "platform": platform.platform(),
        "command": " ".join(sys.argv),
        "inputs": {str(p): sha256(p) for p in inputs},
    }
    meta.update(extra or {})
    return meta
