# TODO

Temporary workarounds for regressions in the pinned nixpkgs. Remove an entry
once its workaround has been reverted; do not keep completed entries.

- Re-enable `karakeep` in `hosts/pc/ai/default.nix` once nixpkgs includes `0805e591` (karakeep moved from insecure `pnpm-11.27.0` to `pnpm_11`).
- Re-enable `esphome` in `hosts/pc/home-manager/default.nix` once nixpkgs includes `085a0d2` / `30135b8` (platformio marshmallow override removed, fixing `flit_core<4`).
- Remove the `podman` patch overlay from `hosts/pc/configuration.nix` once nixpkgs includes `31234f6` (case-insensitive URL test comparison).
- Remove the `opentelemetry-instrumentation-fastapi` disabled-tests overlay from `hosts/pc/configuration.nix` once nixpkgs includes `6c26ad9` (FastAPI 0.162 native OpenTelemetry spans).
- Re-enable `deluge` in `hosts/pc/home-manager/default.nix` once nixpkgs includes `e608ea1` (deluge `pname` fixed for `pythonMetadataCheckPhase`).
- Remove the `fastmcp` disabled-test overlay from `hosts/pc/configuration.nix` once nixpkgs fixes `mcp-nixos` / `fastmcp` (`NixOS/nixpkgs#607352`; mcp 1.30.0 added `OAuthClientInformationFull.issuer`).
- Switch back from `libreoffice` to `libreoffice-qt` in `hosts/pc/home-manager/default.nix` once nixpkgs `libreoffice-qt` builds again (currently fails the `vcl_pdf_encryption` unit test on Hydra, so it is not in the binary cache).
