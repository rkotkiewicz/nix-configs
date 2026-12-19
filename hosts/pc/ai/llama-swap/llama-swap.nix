{
  pkgs,
  lib,
  config,
  ...
}:
let
  modelMeta = import ../model-meta.nix { inherit lib; };
  llamaModels = import ../llama-cpp/models.nix { inherit pkgs lib config; };
  citronModels = import ../citron/models.nix { inherit pkgs lib config; };
  commands = llamaModels // citronModels;

  mkModel = cmd: meta: {
    inherit cmd;
    name = meta.displayName;
    description = "${meta.repo}:${meta.quant}";
    metadata = {
      inherit (meta)
        repo
        quant
        qualifier
        roles
        ;
      inherit (meta.supports) tools reasoning;
    }
    // lib.optionalAttrs (meta ? kvCache) {
      kv_cache = meta.kvCache;
    }
    // lib.optionalAttrs (meta ? speculative) {
      inherit (meta) speculative;
    }
    // lib.optionalAttrs (meta ? reasoningEffort) {
      reasoning_effort = meta.reasoningEffort;
    };
    capabilities = {
      context = meta.context;
      "in" = [ "text" ];
      out = [ "text" ];
      tools = meta.supports.tools;
    };
  };

  models = lib.mapAttrs (name: meta: mkModel commands.${name}.cmd meta) modelMeta;
in
{
  services.llama-swap = {
    enable = true;
    port = 9292;
    listenAddress = "127.0.0.1";
    settings = {
      captureBuffer = 0;
      globalTTL = 900;
      healthCheckTimeout = 1800;
      logToStdout = "proxy,upstream";
      inherit models;
    };
  };
}
