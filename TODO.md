# TODO

Task list: things to do, removed once done. Do not keep completed entries.

- Enable `btrbk.nix` for pc (currently commented out in `hosts/pc/default.nix`).
- Enable `ups.nix` for pc (currently commented out in `hosts/pc/default.nix`).
- Enable `comfyui` for pc (currently commented out in `hosts/pc/ai/default.nix`).
- Remove the `fastmcp` disabled-test overlay from `hosts/pc/configuration.nix` once nixpkgs fixes `mcp-nixos` / `fastmcp` (`NixOS/nixpkgs#607352`; mcp 1.30.0 added `OAuthClientInformationFull.issuer`).
- Remove the `yeelight` and `python-roborock` overlays from `hosts/malina/configuration.nix` once nixos-unstable picks up the upstream relax fixes (yeelight 0.7.17 pins `flit_core<4` vs 4.2.0; python-roborock 7.26.1 pins `pycryptodome~=3.18` vs 4.6.0).
- Add Shelly blackbox probes back to `hosts/malina/monitoring/victoriametrics.nix` after the network refactoring (the 6 Shelly devices do not answer HTTP probes; they were removed during the Prometheus-to-VictoriaMetrics migration, see the comment next to `blackbox-http`).
- HP LaserJet 1020 network print: enable `services.printing` on malina (`foo2zjs` driver + firmware upload — verify wiring at implement time), set `services.printing.listenAddresses` to the LAN so pc can reach it; add a manual IPP queue on pc (`ipp://malina:631/printers/HP_LaserJet_1020`); keep `services.printing.browsed.enable = false` on pc (manual route, no auto-discovery).
