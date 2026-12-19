# LLM Benchmarks (`ai-bench`)

`ai-bench` runs standard task suites through `lm-evaluation-harness` against
llama-swap (`127.0.0.1:9292`). Currently only the `tasks` layer is implemented
(first suite: IFEval). `speed`, `engine` (`llama-bench`), and `compare` are
planned.

## Requirements

- `ai-bench` installed via `nh os switch .#pc`.
- A running llama-swap with a model, e.g.:

  ```sh
  curl -s http://127.0.0.1:9292/v1/models | jq -r '.data[].id'
  ```

- The first run of a task downloads the dataset from Hugging Face
  (`~/.cache/huggingface/datasets`); later runs use the cache.

## Basic commands

```sh
ai-bench --help
ai-bench tasks --help
```

### Smoke test (5 prompts, not comparable)

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --limit 5
```

### Full, comparable run

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short
```

### Saving model responses

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --limit 5 --log-samples
```

`--log-samples` writes a `*.samples.jsonl` file next to the result with
prompts and responses per example — useful for analyzing failed instructions.

### Different results directory

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --limit 5 --results-dir /tmp/ai-bench
AI_BENCH_RESULTS_DIR=/tmp/ai-bench ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --limit 5
```

Directory resolution order: `--results-dir` → `AI_BENCH_RESULTS_DIR` →
`<repo>/benchmarks/results/` (when run inside the repo) →
`~/.local/share/ai-bench/results/`.

### Different endpoint / timeout

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --api-base http://127.0.0.1:9292/v1
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --timeout 3600
```

## Suites (`suites.py`)

| Suite | Tasks | Thinking | `max_gen_toks` | Notes |
|---|---|---|---|---|
| `short` | `ifeval` | off | 1280 | 541 prompts; smoke with `--limit 5` |

Adding a new suite is a new entry in `hosts/pc/ai/ai-bench/suites.py` — no new
runner needed.

## Results

- Default: `benchmarks/results/` in the repo (gitignored).
- Filename: `<UTC timestamp>-<model>-<suite>.json`.
- Envelope: `schema`, `kind`, `engine`, `model`, `suite`,
  `lm_eval_version`, `timestamp`, `meta`, `summary`, `raw`.
- `summary` holds cleaned metrics (without the `,none` filter suffix), and
  `raw` holds the full `lm-eval` output (`results`, `configs`, `versions`,
  `n-shot`, `n-samples`).
- `benchmarks/reference/` is reserved for small, hand-curated baselines
  (model cards / leaderboards) — it doesn't exist yet.

## Runtime and comparability

- Full IFEval on `qwen3:8b:q4_k_m:llama.cpp` (thinking off, Q4_K_M): ~35 minutes, 541 prompts.
- `--limit N` is for smoke tests only; don't compare limited runs with full
  runs.
- For a comparison with a model card to be meaningful, the protocol must
  match: thinking on/off, quant, few-shot count, full suite.

## Common issues

- `model '...' is not served by llama-swap` — check the model list
  (`/v1/models`) and the model name in llama-swap.
- `ai-bench: command not found` — run `nh os switch .#pc`.
- First run without network — the dataset isn't cached in HF yet; a one-time
  download is needed.
- Full run takes a long time — keep the terminal open or use `tmux`/`nohup`;
  the model stays loaded in llama-swap for the duration of the test.
