# nix-configs
My nixos, home-manager and nix flakes configurations.


`nix flake update --commit-lock-file`

`nh os switch .#pc`


`nix build .#nixosConfigurations.malina.config.system.build.toplevel --out-link .last-build-malina`

`deploy .#malina`


## Checks

Enable the pre-commit hook once per clone:

```sh
git config core.hooksPath .githooks
```

It checks staged `.nix` files with `nixfmt` and `deadnix`; it does not evaluate the configuration. Format the whole tree with the flake formatter (`nixfmt-tree`, respects `.gitignore`):

```sh
nix fmt            # rewrite files
nix fmt -- --ci    # check only, fails on changes
```

The full gate is still the build after commit; to evaluate both hosts without building:

```sh
nix flake check --no-build --all-systems
```


https://nixos.wiki/wiki/Overview_of_the_NixOS_Linux_distribution

`nix-env --list-generations --profile /nix/var/nix/profiles/system`
