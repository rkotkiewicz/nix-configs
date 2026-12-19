# Build & Commands

## NixOS / Flakes

Update flake inputs:
```sh
nix flake update --commit-lock-file
```

Apply the PC config:
```sh
nh os switch .#pc
```

Deploy malina (deploy-rs over SSH, activates as root):
```sh
deploy .#malina
```
*(Builds locally via binfmt emulation)*.

Pre-build survey of what would compile for malina:
```sh
nix build .#nixosConfigurations.malina.config.system.build.toplevel --dry-run
```

Local malina build:
```sh
nix build .#nixosConfigurations.malina.config.system.build.toplevel --out-link .last-build-malina
```

List system generations:
```sh
nix-env --list-generations --profile /nix/var/nix/profiles/system
```

## Checks & Formatting

Enable the pre-commit hook once per clone:
```sh
git config core.hooksPath .githooks
```
It checks staged `.nix` files with `nixfmt` and `deadnix`.

Whole-tree formatting:
```sh
nix fmt            # rewrite files
nix fmt -- --ci    # check only, fails on changes
```

Evaluate both hosts without building:
```sh
nix flake check --no-build --all-systems
```

## AI Benchmarking

`ai-bench` runs `lm-eval` task suites through llama-swap. The full command
cheatsheet (commands, suites, result format, runtimes) is in
[`benchmarks/README.md`](benchmarks/README.md).

Quick smoke test:

```sh
ai-bench tasks qwen3:8b:q4_k_m:llama.cpp --suite short --limit 5
```

Results are saved to `benchmarks/results/` (gitignored).

## Resources
- [NixOS Wiki](https://nixos.wiki/wiki/Overview_of_the_NixOS_Linux_distribution)
