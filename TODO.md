# TODO

Temporary workarounds for regressions in the pinned nixpkgs. Remove an entry
once its workaround has been reverted; do not keep completed entries.

- Remove the `fastmcp` disabled-test overlay from `hosts/pc/configuration.nix` once nixpkgs fixes `mcp-nixos` / `fastmcp` (`NixOS/nixpkgs#607352`; mcp 1.30.0 added `OAuthClientInformationFull.issuer`).
- Remove the `yeelight` and `python-roborock` overlays from `hosts/malina/configuration.nix` once nixos-unstable picks up the upstream relax fixes (yeelight 0.7.17 pins `flit_core<4` vs 4.2.0; python-roborock 7.26.1 pins `pycryptodome~=3.18` vs 4.6.0).
