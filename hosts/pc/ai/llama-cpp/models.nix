{
  pkgs,
  lib,
  config,
}:
let
  weights = import ../weights.nix { inherit pkgs; };
  flags = import ./flags.nix { inherit lib; };
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  llama-cpp = import ./default.nix { inherit pkgs lib config; };
  llama-server = lib.getExe' llama-cpp "llama-server";
  modelMeta = import ../model-meta.nix { inherit lib; };

  # Repository defaults applied to all models unless explicitly overridden.
  defaultArgs = {
    offload = {
      gpuLayers = "all";
    };
    parallel = 1;
  };

  models = lib.filterAttrs (_: meta: meta.qualifier == "llama.cpp") modelMeta;
in
lib.mapAttrs (
  _name: meta:
  let
    modelWeights = weights.${meta.repo}.${meta.quant};
    args =
      defaultArgs
      // {
        context = {
          ctxSize = meta.context;
        }
        // lib.optionalAttrs (meta ? kvCache) {
          inherit (meta) kvCache;
        };
      }
      // lib.optionalAttrs (meta ? speculative) {
        inherit (meta) speculative;
      };
  in
  {
    cmd = cmdLib.toCmd [
      [
        llama-server
        "--model"
        (toString (builtins.head modelWeights).src)
      ]
      (lib.concatMap (w: [
        "--shard"
        (toString w.src)
      ]) (builtins.tail modelWeights))
      [
        "--host"
        "127.0.0.1"
        "--port"
        "\${PORT}"
        "--no-ui"
      ]
      (flags.argsToFlags args)
    ];
  }
) models
