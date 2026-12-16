{
  pkgs,
  lib,
  llama-server,
}:
let
  inherit (import ./llama-swap-lib.nix { inherit lib llama-server; }) mkModelCmd;

  weights = import ./llama-gguf.nix { inherit pkgs; };

  # Repository defaults applied to all models unless explicitly overridden.
  defaultArgs = {
    offload = {
      gpuLayers = "all";
    };
    parallel = 1;
  };
in
{
  "qwen4-short" = {
    cmd = mkModelCmd {
      model = weights."qwen4-short";
      args = defaultArgs // {
        context = {
          ctxSize = 32768;
          kvCache = "q8_0";
        };
        speculative = {
          type = "draft-mtp";
          draftNMax = 2;
        };
      };
    };
  };
  "qwen4-long" = {
    cmd = mkModelCmd {
      model = weights."qwen4-long";
      args = defaultArgs // {
        context = {
          ctxSize = 262144;
          kvCache = "q4_0";
        };
        speculative = {
          type = "draft-mtp";
          draftNMax = 2;
        };
      };
    };
  };
  "qwen3.8-27b" = {
    cmd = mkModelCmd {
      model = weights."qwen3.8-27b";
      args = defaultArgs // {
        context = {
          ctxSize = 196608;
          kvCache = "q4_0";
        };
      };
    };
  };
  "qwen3-8b" = {
    cmd = mkModelCmd {
      model = weights."qwen3-8b";
      args = defaultArgs // {
        context = {
          ctxSize = 32768;
        };
      };
    };
  };
}
