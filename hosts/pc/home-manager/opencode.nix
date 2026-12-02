{ pkgs, lib, ... }:

{
  programs.opencode = {
    enable = true;
    enableMcpIntegration = true;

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
