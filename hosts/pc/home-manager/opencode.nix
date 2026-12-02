{ pkgs, lib, ... }:

{
  programs.opencode = {
    enable = true;

    extraPackages = [ pkgs.mcp-nixos ];

    settings = {
      formatter.nixfmt = {
        command = [ (lib.getExe pkgs.nixfmt) ];
        extensions = [ ".nix" ];
      };

      policies = [
        {
          action = "tool.use";
          resource = "external_directory:*";
          effect = "deny";
        }
      ];
    };
  };
}
