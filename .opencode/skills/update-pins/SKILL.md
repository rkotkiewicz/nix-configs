---
name: Update Pinned Sources
description: Update flake inputs (nix flake update) and manually pinned sources (citron + langfix, llama.cpp + rdna-boosts release, Grafana dashboard), refreshing revs and SRI hashes. Use for "aktualizuj wszystko", "update pins all", "update pins flake", or "update pins <target>".
---

## Targets

Get the target from the user's request:

- `all` — update flake inputs and all updatable pin targets below (skip frozen `citron`)
- `flake` — update `flake.lock` inputs only
- `citron` — frozen; report and leave unchanged (see Target details)
- `llama-cpp` — aliases `llama.cpp`, `llama`, `rdna-patch`, `patch`, `rdna-boosts`; updates the llama.cpp source and rdna-boosts patch together
- `grafana` — node-exporter dashboard

If no target or an unknown target is given, ask which one and stop.

Never touch `hosts/pc/ai/weights.nix`, `hosts/pc/ai/comfyui/models.nix`, or the matter container.

## Workflow

1. If the target includes `flake` (or is `all`), run `nix flake update` first.
   Do not pass `--commit-lock-file`: leave `flake.lock` uncommitted so it is
   validated and committed together with related pin, config, or TODO fixes.
   Explicitly selecting `flake` or `all` counts as permission for this command.
2. For each selected pin target, read the current pin and check upstream.
   Unchanged — report and leave alone; newer — update the fields and recompute
   every changed hash with the commands below. Apply all selected targets together.
3. If an upstream check fails (network, rate limit), report it and continue
   with the remaining targets; do not silently treat it as unchanged.
4. If the target includes `flake` (or is `all`), check `TODO.md` against the
   newly locked nixpkgs: locate the source with `nix eval --raw --impure
   --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs.outPath'` and
   inspect the relevant files there. Revert a workaround only when its fix is
   clearly satisfied, then delete its entry; keep unclear entries. Verify cache
   availability with `nix path-info --store https://cache.nixos.org
   <store-path>` before claiming a package is available.
5. Run `nix fmt`, then `nix flake check --no-build --all-systems`. Report the
   result, a short per-target summary (old → new, or unchanged), and each TODO
   entry as resolved or kept with the reason.

All hashes are SRI (`sha256-...`); copy `hash` from the prefetch JSON output verbatim.

## Target details

### citron

File: `hosts/pc/ai/citron/package.nix`. Pins both `kazuho/citri` core runtime
and `kazuho/citri-qwen4-rx7900xtx` engine source revs and SRI hashes, plus
pinned drafter and vision projector weights. Update when tracking upstream
Citri releases or bugfixes.

### llama-cpp

File: `hosts/pc/ai/llama-cpp/package.nix`. Pins: `version`, `src.rev`,
`src.hash`, patch `url`, patch `hash`.

The rdna-boosts patch targets a specific upstream llama.cpp commit and is
published as `v20-<base>-r<N>`. Use the latest rdna-boosts release tag as
`version` and its `base` as the revision; do not track `ggml-org/llama.cpp`
master independently and do not invent version labels.

Get the latest release tag and its metadata:

```sh
curl -fsSL https://api.github.com/repos/stew675/llama-cpp-rdna-boosts/releases/latest | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])'
curl -fsSL "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/<RELEASE>/release.json" | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["release"], d["base"])'
```

If `release` differs from the current `version`:

1. Resolve the base commit to a full SHA:

```sh
curl -fsSL "https://api.github.com/repos/ggml-org/llama.cpp/commits/<BASE>" | python3 -c 'import json,sys; print(json.load(sys.stdin)["sha"])'
```

2. Recompute both hashes:

```sh
nix run nixpkgs#nix-prefetch-github -- ggml-org llama.cpp --rev <FULL_BASE_SHA> --json
nix store prefetch-file --json "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/<RELEASE>/rdna-boosts-all.patch"
```

3. Set `version` to `<RELEASE>`, `src.rev` to `<FULL_BASE_SHA>`, both hashes, and the patch URL to the `<RELEASE>` tag.

`nix flake check` only checks evaluation, not patch application or
compilation; do not claim the build was verified.

### grafana

File: `hosts/pc/grafana.nix`. Pins: dashboard revision in the `nodeExporterFull` URL and its `hash`.

Check the latest revision:

```sh
curl -fsSL https://grafana.com/api/dashboards/1860/revisions | python3 -c 'import json,sys; print(max(i["revision"] for i in json.load(sys.stdin)["items"]))'
```

If newer, use `https://grafana.com/api/dashboards/1860/revisions/<NEW_REVISION>/download` and recompute its `hash`:

```sh
nix store prefetch-file --json "https://grafana.com/api/dashboards/1860/revisions/<NEW_REVISION>/download"
```