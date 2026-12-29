---
name: Update Pinned Sources
description: Update flake inputs (nix flake update) and manually pinned sources (citron + langfix, llama.cpp + rdna-boosts release, Grafana dashboard), refreshing revs and SRI hashes. Use for "aktualizuj wszystko", "update pins all", "update pins flake", or "update pins <target>".
---

## Targets

Get the target from the user's request:

- `all` — update flake inputs and all updatable pin targets below (skip frozen
  `citron`)
- `flake` — update `flake.lock` inputs only
- `citron` — frozen; report and leave unchanged (see Target details)
- `llama-cpp` — aliases `llama.cpp`, `llama`, `rdna-patch`, `patch`,
  `rdna-boosts`; updates the llama.cpp source and rdna-boosts patch together
- `grafana` — node-exporter dashboard

If no target or an unknown target is given, ask which one and stop.

Never edit `flake.lock` by hand. Never touch `hosts/pc/ai/weights.nix`,
`hosts/pc/ai/comfyui/models.nix`, or the matter container. Leave temporary
workarounds in `hosts/pc/configuration.nix` and `TODO.md` alone except during
the TODO cleanup step below.

## Workflow

1. If the target includes `flake` (or is `all`), run `nix flake update`
   first. Do not pass `--commit-lock-file`: leave `flake.lock` uncommitted so
   it is validated and committed together with any related pin, config, or
   TODO fixes. Explicitly selecting `flake` or `all` counts as permission for
   this command.
2. For each selected pin target, read the current pin and check upstream:
   - unchanged — report it and leave the file alone;
   - newer — update the fields and recompute every changed hash with the
     commands below. Apply all selected targets together.
3. If an upstream check fails (network, rate limit), report it and continue
   with the remaining targets. Do not silently treat it as unchanged.
4. If the target includes `flake` (or is `all`), check `TODO.md` against the
   newly locked nixpkgs at the end of the run:
   - Find the locked nixpkgs source with
     `nix eval --raw --impure --expr '(builtins.getFlake (toString ./.)).inputs.nixpkgs.outPath'`
     and inspect the relevant package files in that store path;
   - For each entry that is clearly satisfied, revert its workaround (remove
     the overlay, re-enable the package, restore the package variant) and
     delete the entry from `TODO.md`;
   - Keep the entry and report it if it is unclear whether the fix applies or
     whether the package builds; do not remove it just because the referenced
     commit exists upstream;
   - For entries about package build/cache status, check
     `nix path-info --store https://cache.nixos.org <store-path>` before
     claiming the package is available.
5. Run `nix fmt`, then `nix flake check --no-build --all-systems`. Report the
   result, a short per-target summary (old → new, or unchanged), and each
   TODO entry as resolved or kept with the reason.
6. Never run `git commit` without asking first, and never run
   `nix flake update` outside an explicitly selected `flake` / `all` target.

All hashes in this repo are SRI (`sha256-...`). Both prefetch commands below
print SRI; copy `hash` from their JSON output verbatim.

## Target details

### citron

File: `hosts/pc/ai/citron/package.nix`

Frozen at rev `4c3325f4d340afb235dcd2149c364047f129916f` (including its
`qwen4-langfix` submodule). Upstream `kazuho/citron` was split into Citri
(`kazuho/citri` core gem + `kazuho/citri-qwen4-rx7900xtx` engine) on
2026-12-21, but the Nix package still assumes the old standalone layout, so
newer commits fail to build. Do not update this target; report that it is
intentionally frozen until the package is migrated to Citri.

### llama-cpp

File: `hosts/pc/ai/llama-cpp/package.nix`

Pins: `version`, `src.rev`, `src.hash`, patch `url`, patch `hash`.

The rdna-boosts patch is generated against a specific upstream llama.cpp
commit, published as `v20-<base>-r<N>`. Do not track `ggml-org/llama.cpp`
`master` independently and do not invent version labels: use the latest
rdna-boosts release tag as `version` and its `base` as the llama.cpp revision.

Get the latest release tag:

```sh
curl -fsSL https://api.github.com/repos/stew675/llama-cpp-rdna-boosts/releases/latest \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["tag_name"])'
```

Read the release metadata at that tag:

```sh
curl -fsSL "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/<RELEASE>/release.json" \
  | python3 -c 'import json,sys; d=json.load(sys.stdin); print(d["release"], d["base"])'
```

If `release` differs from the current `version`:

1. Resolve the base commit to a full SHA:

```sh
curl -fsSL "https://api.github.com/repos/ggml-org/llama.cpp/commits/<BASE>" \
  | python3 -c 'import json,sys; print(json.load(sys.stdin)["sha"])'
```

2. Recompute the source hash:

```sh
nix run nixpkgs#nix-prefetch-github -- ggml-org llama.cpp --rev <FULL_BASE_SHA> --json
```

3. Recompute the patch hash:

```sh
nix store prefetch-file --json "https://raw.githubusercontent.com/stew675/llama-cpp-rdna-boosts/<RELEASE>/rdna-boosts-all.patch"
```

4. Update `version` to `<RELEASE>`, `src.rev` to `<FULL_BASE_SHA>`, both hashes,
   and the patch URL to the `<RELEASE>` tag.

`nix flake check` only checks evaluation, not patch application or
compilation; mention this in the summary and do not claim the build was
verified.

### grafana

File: `hosts/pc/grafana.nix`

Pins: dashboard revision in the `nodeExporterFull` URL and its `hash`.

Check the latest revision:

```sh
curl -fsSL https://grafana.com/api/dashboards/1860/revisions \
  | python3 -c 'import json,sys; print(max(i["revision"] for i in json.load(sys.stdin)["items"]))'
```

If it is newer than the revision in the URL:

1. Use the new URL:
   `https://grafana.com/api/dashboards/1860/revisions/<NEW_REVISION>/download`
2. Recompute the hash:

```sh
nix store prefetch-file --json "https://grafana.com/api/dashboards/1860/revisions/<NEW_REVISION>/download"
```

3. Update the URL revision number and `hash`.
