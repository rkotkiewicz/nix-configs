"""Registry of benchmark suites for ai-bench.

A suite bundles lm-eval task names with the protocol that makes runs
comparable: generation limits and whether thinking/reasoning is enabled.
"""

from __future__ import annotations

from dataclasses import dataclass, field
from typing import Any


@dataclass(frozen=True)
class Suite:
    tasks: tuple[str, ...]
    thinking: bool
    gen_kwargs: dict[str, Any] = field(default_factory=dict)
    num_fewshot: int | None = None

    def lm_eval_gen_kwargs(self) -> dict[str, Any]:
        kwargs = dict(self.gen_kwargs)
        # Passed through to llama-server by lm-eval's local-chat-completions
        # model backend, which forwards unknown gen_kwargs in the request body.
        kwargs["chat_template_kwargs"] = {"enable_thinking": self.thinking}
        return kwargs


SUITES: dict[str, Suite] = {
    "short": Suite(
        tasks=("ifeval",),
        thinking=False,
        gen_kwargs={"max_gen_toks": 1280},
    ),
}


def get_suite(name: str) -> Suite:
    try:
        return SUITES[name]
    except KeyError:
        choices = ", ".join(sorted(SUITES))
        raise SystemExit(f"unknown suite {name!r}; available suites: {choices}") from None
