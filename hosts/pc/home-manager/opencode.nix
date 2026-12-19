{ pkgs, lib, ... }:
let
  modelMeta = import ../ai/model-meta.nix { inherit lib; };
in
{
  programs.opencode = {
    enable = true;

    extraPackages = [ pkgs.mcp-nixos ];

    settings = {
      formatter.nixfmt = {
        command = [ (lib.getExe pkgs.nixfmt) ];
        extensions = [ ".nix" ];
      };

      providers = {
        "litellm" = {
          name = "LiteLLM (Local)";
          package = "@ai-sdk/openai-compatible";
          settings = {
            baseURL = "http://127.0.0.1:4000/v1";
            apiKey = "not-needed";
          };
          models = lib.mapAttrs (_: meta: {
            name = meta.displayName;
          }) modelMeta;
        };
      };

      model = "litellm/qwen4:35b:ud_iq4_xs:llama.cpp";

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
