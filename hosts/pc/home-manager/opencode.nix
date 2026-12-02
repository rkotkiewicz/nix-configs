{ pkgs, lib, ... }:

{
  programs.opencode = {
    enable = true;

    extraPackages = [ pkgs.mcp-nixos ];

    settings = {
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
