{
  pkgs,
  lib,
  config,
  ...
}:
let
  libSwap = import ./llama-swap-lib.nix { inherit lib; };
  cmdLib = import ./cmd-lib.nix { inherit lib; };
  llama-cpp = import ./llama-cpp.nix { inherit pkgs lib config; };
  llama-server = lib.getExe' llama-cpp "llama-server";
  modelsRaw = import ./llama-swap-models.nix { inherit pkgs; };

  models = lib.mapAttrs (_name: def: {
    cmd = cmdLib.toCmd [
      [
        llama-server
        "--model"
        (toString def.model.main)
      ]
      (lib.concatMap (shard: [
        "--shard"
        (toString shard)
      ]) (def.model.shards or [ ]))
      [
        "--host"
        "127.0.0.1"
        "--port"
        "\${PORT}"
        "--no-ui"
      ]
      (libSwap.argsToFlags def.args)
    ];
  }) modelsRaw;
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
