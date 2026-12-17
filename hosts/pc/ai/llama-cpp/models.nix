{
  pkgs,
  lib,
  config,
}:
let
  weights = import ../weights.nix { inherit pkgs; };
  flags = import ./flags.nix { inherit lib; };
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  llama-cpp = import ./llama-cpp.nix { inherit pkgs lib config; };
  llama-server = lib.getExe' llama-cpp "llama-server";

  # Repository defaults applied to all models unless explicitly overridden.
  defaultArgs = {
    offload = {
      gpuLayers = "all";
    };
    parallel = 1;
  };

  rawModels = {
    "qwen4-citron-llama" = {
      weights = weights."ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF"."IQ3_XXS";
      args = defaultArgs // {
        context = {
          ctxSize = 262144;
          kvCache = "q4_0";
        };
      };
    };
    "qwen4-short" = {
      weights = weights."unsloth/Qwen4-35B-A3B-GGUF"."UD-IQ4_XS";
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
    "qwen4-long" = {
      weights = weights."unsloth/Qwen4-35B-A3B-GGUF"."UD-Q3_K_XL";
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
    "qwen3.8-27b" = {
      weights = weights."unsloth/Qwen3.8-27B-GGUF"."UD-Q4_K_XL";
      args = defaultArgs // {
        context = {
          ctxSize = 196608;
          kvCache = "q4_0";
        };
      };
    };
    "qwen3-8b" = {
      weights = weights."unsloth/Qwen3-8B-GGUF"."Q4_K_M";
      args = defaultArgs // {
        context = {
          ctxSize = 32768;
        };
      };
    };
  };
in
lib.mapAttrs (_name: def: {
  cmd = cmdLib.toCmd [
    [
      llama-server
      "--model"
      (toString (builtins.head def.weights).src)
    ]
    (lib.concatMap (w: [
      "--shard"
      (toString w.src)
    ]) (builtins.tail def.weights))
    [
      "--host"
      "127.0.0.1"
      "--port"
      "\${PORT}"
      "--no-ui"
    ]
    (flags.argsToFlags def.args)
  ];
}) rawModels
