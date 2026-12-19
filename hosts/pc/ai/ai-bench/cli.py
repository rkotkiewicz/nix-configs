#!/usr/bin/env python3
"""ai-bench: benchmark LLMs served by llama-swap."""

from __future__ import annotations

import argparse
import json
import shlex
import shutil
import subprocess
import sys
import tempfile
import time
import urllib.error
import urllib.request
from importlib import metadata
from pathlib import Path

from results import make_envelope, resolve_results_dir, save_envelope, summarize
from suites import SUITES, get_suite

DEFAULT_API_BASE = "http://127.0.0.1:9292/v1"
DEFAULT_TIMEOUT = 1800
LM_EVAL_MODEL = "local-chat-completions"


def lm_eval_binary() -> str:
    for name in ("lm_eval", "lm-eval"):
        candidate = Path(sys.executable).with_name(name)
        if candidate.exists():
            return str(candidate)
    found = shutil.which("lm_eval") or shutil.which("lm-eval")
    if found:
        return found
    raise SystemExit("lm_eval binary not found next to Python or in PATH")


def lm_eval_version() -> str:
    for distribution in ("lm_eval", "lm-eval"):
        try:
            return metadata.version(distribution)
        except metadata.PackageNotFoundError:
            continue
    return "unknown"


def chat_completions_url(api_base: str) -> str:
    base = api_base.rstrip("/")
    if base.endswith("/chat/completions"):
        return base
    return f"{base}/chat/completions"


def check_llama_swap(api_base: str, model: str) -> None:
    models_url = f"{api_base.rstrip('/')}/models"
    try:
        with urllib.request.urlopen(models_url, timeout=5) as response:
            payload = json.load(response)
    except (OSError, urllib.error.URLError, json.JSONDecodeError) as exc:
        raise SystemExit(f"cannot reach llama-swap at {models_url}: {exc}") from exc
    ids = [
        item.get("id")
        for item in payload.get("data", [])
        if isinstance(item, dict)
    ]
    if model not in ids:
        available = ", ".join(str(item) for item in ids)
        raise SystemExit(
            f"model {model!r} is not served by llama-swap at {api_base}; "
            f"available: {available}"
        )


def parse_limit(value: str) -> int | float:
    try:
        return int(value)
    except ValueError:
        try:
            return float(value)
        except ValueError as exc:
            raise argparse.ArgumentTypeError(f"invalid limit: {value!r}") from exc


def build_lm_eval_command(
    *,
    model: str,
    suite_name: str,
    chat_url: str,
    limit: int | float | None,
    timeout: int,
    output_dir: Path,
    log_samples: bool,
) -> list[str]:
    suite = get_suite(suite_name)
    model_args = ",".join(
        [
            f"model={model}",
            f"base_url={chat_url}",
            "tokenizer_backend=None",
            "tokenized_requests=False",
            "num_concurrent=1",
            f"timeout={timeout}",
        ]
    )
    gen_kwargs = suite.lm_eval_gen_kwargs()
    command = [
        lm_eval_binary(),
        "run",
        "--model",
        LM_EVAL_MODEL,
        "--model_args",
        model_args,
        "--tasks",
        ",".join(suite.tasks),
        "--apply_chat_template",
        "--batch_size",
        "1",
        "--gen_kwargs",
        *[f"{key}={value!r}" for key, value in gen_kwargs.items()],
        "--output_path",
        str(output_dir),
    ]
    if suite.num_fewshot is not None:
        command += ["--num_fewshot", str(suite.num_fewshot)]
    if limit is not None:
        command += ["--limit", str(limit)]
    if log_samples:
        command.append("--log_samples")
    return command


def find_lm_eval_output(output_dir: Path) -> tuple[Path, list[Path]]:
    result_files = sorted(
        output_dir.rglob("results_*.json"), key=lambda path: path.stat().st_mtime
    )
    if not result_files:
        raise SystemExit(f"lm-eval did not write results under {output_dir}")
    sample_files = sorted(
        output_dir.rglob("samples_*.jsonl"), key=lambda path: path.stat().st_mtime
    )
    return result_files[-1], sample_files


def run_tasks(args: argparse.Namespace) -> int:
    suite = get_suite(args.suite)
    results_dir = resolve_results_dir(args.results_dir)
    api_base = args.api_base.rstrip("/")
    chat_url = chat_completions_url(api_base)
    check_llama_swap(api_base, args.model)

    started = time.monotonic()
    with tempfile.TemporaryDirectory(prefix="ai-bench-lm-eval-") as temp_dir:
        output_dir = Path(temp_dir) / "lm-eval"
        command = build_lm_eval_command(
            model=args.model,
            suite_name=args.suite,
            chat_url=chat_url,
            limit=args.limit,
            timeout=args.timeout,
            output_dir=output_dir,
            log_samples=args.log_samples,
        )
        print(f"Running: {shlex.join(command)}", flush=True)
        completed = subprocess.run(command)
        if completed.returncode != 0:
            print(
                f"lm-eval failed with exit code {completed.returncode}",
                file=sys.stderr,
            )
            return completed.returncode

        raw_path, sample_files = find_lm_eval_output(output_dir)
        raw = json.loads(raw_path.read_text(encoding="utf-8"))
        duration = round(time.monotonic() - started, 2)
        meta = {
            "api_base": api_base,
            "chat_url": chat_url,
            "tasks": list(suite.tasks),
            "thinking": suite.thinking,
            "gen_kwargs": suite.lm_eval_gen_kwargs(),
            "num_fewshot": suite.num_fewshot,
            "limit": args.limit,
            "timeout": args.timeout,
            "log_samples": args.log_samples,
            "duration_seconds": duration,
            "lm_eval_command": command,
        }
        envelope = make_envelope(
            kind="tasks",
            engine=LM_EVAL_MODEL,
            model=args.model,
            suite=args.suite,
            lm_eval_version=lm_eval_version(),
            meta=meta,
            summary=summarize(raw),
            raw=raw,
        )
        result_path, samples_path = save_envelope(
            envelope,
            results_dir,
            samples_source=sample_files[-1] if sample_files else None,
        )

    print(f"\nSaved: {result_path}")
    if samples_path is not None:
        print(f"Samples: {samples_path}")
    print("Summary:")
    for task_name, metrics in envelope["summary"].items():
        for key, value in metrics.items():
            if key.endswith("_stderr"):
                continue
            print(f"  {task_name}.{key}: {value}")
    return 0


def build_parser() -> argparse.ArgumentParser:
    parser = argparse.ArgumentParser(
        prog="ai-bench",
        description="Benchmark LLMs served by llama-swap",
    )
    subparsers = parser.add_subparsers(dest="command", required=True)

    tasks = subparsers.add_parser(
        "tasks",
        help="run a task suite through lm-eval via llama-swap",
    )
    tasks.add_argument(
        "model",
        help="model id served by llama-swap (e.g. qwen3:8b:q4_k_m:llama.cpp)",
    )
    tasks.add_argument(
        "--suite",
        default="short",
        choices=sorted(SUITES),
        help="benchmark suite to run (default: short)",
    )
    tasks.add_argument(
        "--limit",
        type=parse_limit,
        default=None,
        help="limit examples per task; for smoke tests only",
    )
    tasks.add_argument(
        "--api-base",
        default=DEFAULT_API_BASE,
        help=f"llama-swap OpenAI-compatible base URL (default: {DEFAULT_API_BASE})",
    )
    tasks.add_argument(
        "--results-dir",
        default=None,
        help="override results directory",
    )
    tasks.add_argument(
        "--timeout",
        type=int,
        default=DEFAULT_TIMEOUT,
        help=f"per-request API timeout in seconds (default: {DEFAULT_TIMEOUT})",
    )
    tasks.add_argument(
        "--log-samples",
        action="store_true",
        help="save generated outputs next to the result JSON",
    )
    tasks.set_defaults(func=run_tasks)
    return parser


def main(argv: list[str] | None = None) -> int:
    parser = build_parser()
    args = parser.parse_args(argv)
    return args.func(args)


if __name__ == "__main__":
    sys.exit(main())
