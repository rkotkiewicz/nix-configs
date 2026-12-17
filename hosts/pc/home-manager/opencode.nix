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

      providers = {
        "llama-swap" = {
          name = "Llama Swap (Local)";
          package = "@ai-sdk/openai-compatible";
          settings = {
            baseURL = "http://127.0.0.1:9292/v1";
            apiKey = "not-needed";
          };
          models = {
            "qwen4-citron" = {
              name = "Qwen4 35B (citron, IQ3_XXS, 256k)";
            };
            "qwen4-short" = {
              name = "Qwen4 35B (IQ4_XS, 32k)";
            };
            "qwen4-long" = {
              name = "Qwen4 35B (Q3_K_XL, 256k)";
            };
            "qwen3.8-27b" = {
              name = "Qwen3.8 27B (coder, Q4_K_XL)";
            };
            "qwen3-8b" = {
              name = "Qwen3 8B (Q4)";
            };
          };
        };
      };

      model = "llama-swap/qwen4-short";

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
