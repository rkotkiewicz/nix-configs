# TODO

Temporary workarounds for regressions in the pinned nixpkgs. Remove an entry
once its workaround has been reverted; do not keep completed entries.

- Remove the `fastmcp` disabled-test overlay from `hosts/pc/configuration.nix` once nixpkgs fixes `mcp-nixos` / `fastmcp` (`NixOS/nixpkgs#607352`; mcp 1.30.0 added `OAuthClientInformationFull.issuer`).
