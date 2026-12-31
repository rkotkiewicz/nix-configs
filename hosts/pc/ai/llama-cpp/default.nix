{
  pkgs,
  lib,
  config,
}:
let
  package = import ./package.nix { inherit pkgs lib config; };
  weights = import ../weights.nix { inherit pkgs; };
  flags = import ./flags.nix { inherit lib; };
  cmdLib = import ../cmd-lib.nix { inherit lib; };
  llama-server = lib.getExe' package "llama-server";
  modelMeta = import ../models { inherit lib; };

  # Repository defaults applied to all models unless explicitly overridden.
  defaultArgs = {
    offload = {
      gpuLayers = "all";
    };
    parallel = 1;
  };

  models = lib.filterAttrs (_: model: model.engine == "llama.cpp") modelMeta;
in
lib.mapAttrs (
  name: meta:
  let
    modelWeights =
      if
        builtins.hasAttr meta.repo weights.models && builtins.hasAttr meta.quant weights.models.${meta.repo}
      then
        weights.models.${meta.repo}.${meta.quant}
      else
        throw "llama-cpp: no weights for '${meta.repo}' / '${meta.quant}' (model '${name}'); add them to ai/weights.nix";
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
      }
      // lib.optionalAttrs (meta ? sampling) {
        inherit (meta) sampling;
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
