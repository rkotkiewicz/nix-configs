# TODO

Task list: things to do, removed once done. Do not keep completed entries.

- Re-enable `../../common/smart.nix` for malina after the NAS SSD migration (smartd needs SMART-capable disks; the Pi 3 has none, so it exits 17 and fails activation).
- Enable `btrbk.nix` for pc (currently commented out in `hosts/pc/default.nix`).
- Enable `ups.nix` for pc (currently commented out in `hosts/pc/default.nix`).
- Enable `comfyui` for pc (currently commented out in `hosts/pc/ai/default.nix`).
- Remove the `fastmcp` disabled-test overlay from `hosts/pc/configuration.nix` once nixpkgs fixes `mcp-nixos` / `fastmcp` (`NixOS/nixpkgs#607352`; mcp 1.30.0 added `OAuthClientInformationFull.issuer`).
- Remove the `yeelight` and `python-roborock` overlays from `hosts/malina/configuration.nix` once nixos-unstable picks up the upstream relax fixes (yeelight 0.7.17 pins `flit_core<4` vs 4.2.0; python-roborock 7.26.1 pins `pycryptodome~=3.18` vs 4.6.0).
- Re-enable the Shelly blackbox probes in `hosts/malina/monitoring/blackbox.nix` after the network refactoring (the 6 Shelly devices do not answer HTTP probes; commented out until the network is restructured).
