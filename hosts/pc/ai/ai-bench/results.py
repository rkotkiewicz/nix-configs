"""Common result format and output location for ai-bench."""

from __future__ import annotations

import json
import os
import shutil
import subprocess
from datetime import datetime, timezone
from pathlib import Path
from typing import Any

SCHEMA_VERSION = 1


def _git_root() -> Path | None:
    try:
        completed = subprocess.run(
            ["git", "rev-parse", "--show-toplevel"],
            capture_output=True,
            text=True,
            check=True,
            timeout=5,
        )
    except (OSError, subprocess.SubprocessError):
        return None
    root = completed.stdout.strip()
    return Path(root) if root else None


def resolve_results_dir(override: str | None = None) -> Path:
    """Where raw runs are stored.

    Priority: explicit CLI override, AI_BENCH_RESULTS_DIR, then the repo's
    ignored benchmarks/results/ directory, falling back to XDG outside a repo.
    """
    if override:
        return Path(override).expanduser().resolve()
    env_dir = os.environ.get("AI_BENCH_RESULTS_DIR")
    if env_dir:
        return Path(env_dir).expanduser().resolve()
    root = _git_root()
    if root is not None:
        return root / "benchmarks" / "results"
    return Path.home() / ".local" / "share" / "ai-bench" / "results"


def _metric_key(key: str) -> str:
    # lm-eval suffixes metrics with the filter name, e.g. "acc,none".
    name, _, filter_name = key.partition(",")
    if filter_name in ("", "none"):
        return name
    return f"{name}[{filter_name}]"


def summarize(raw: dict[str, Any]) -> dict[str, dict[str, float]]:
    """Extract numeric per-task metrics from lm-eval's raw results."""
    summary: dict[str, dict[str, float]] = {}
    for task_name, metrics in (raw.get("results") or {}).items():
        if not isinstance(metrics, dict):
            continue
        summary[task_name] = {
            _metric_key(key): value
            for key, value in metrics.items()
            if isinstance(value, (int, float)) and not isinstance(value, bool)
        }
    return summary


def make_envelope(
    *,
    kind: str,
    engine: str,
    model: str,
    suite: str,
    lm_eval_version: str | None,
    meta: dict[str, Any],
    summary: dict[str, Any],
    raw: dict[str, Any],
) -> dict[str, Any]:
    return {
        "schema": SCHEMA_VERSION,
        "kind": kind,
        "engine": engine,
        "model": model,
        "suite": suite,
        "lm_eval_version": lm_eval_version,
        "timestamp": datetime.now(timezone.utc)
        .isoformat(timespec="seconds")
        .replace("+00:00", "Z"),
        "meta": meta,
        "summary": summary,
        "raw": raw,
    }


def _slug(value: str) -> str:
    return "".join(ch if ch.isalnum() or ch in "._-" else "-" for ch in value).strip("-") or "result"


def save_envelope(
    envelope: dict[str, Any],
    results_dir: Path,
    samples_source: Path | None = None,
) -> tuple[Path, Path | None]:
    results_dir.mkdir(parents=True, exist_ok=True)
    stamp = datetime.now(timezone.utc).strftime("%Y%m%dT%H%M%SZ")
    model = _slug(str(envelope.get("model", "unknown")))
    suite = _slug(str(envelope.get("suite", "suite")))
    base = f"{stamp}-{model}-{suite}"
    path = results_dir / f"{base}.json"
    suffix = 2
    while path.exists():
        path = results_dir / f"{base}-{suffix}.json"
        suffix += 1
    path.write_text(
        json.dumps(envelope, indent=2, ensure_ascii=False) + "\n",
        encoding="utf-8",
    )
    samples_path = None
    if samples_source is not None:
        samples_path = path.with_name(f"{path.stem}.samples.jsonl")
        shutil.copyfile(samples_source, samples_path)
    return path, samples_path
