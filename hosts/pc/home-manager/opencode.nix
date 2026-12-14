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
            "qwen4-35b" = {
              name = "Qwen4 35B";
            };
            "qwen3-8b" = {
              name = "Qwen3 8B (Q4)";
            };
            "qwen3-8b-q8" = {
              name = "Qwen3 8B (Q8)";
            };
            "qwen3-8b-bf16" = {
              name = "Qwen3 8B (BF16)";
            };
            "qwen3-8b-bf16-4k" = {
              name = "Qwen3 8B (BF16 4K Batch)";
            };
          };
        };
      };

      model = "llama-swap/qwen4-35b";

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
