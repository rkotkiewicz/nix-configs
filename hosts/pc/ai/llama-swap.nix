{
  pkgs,
  lib,
  config,
  ...
}:
let
  llama-cpp = import ./llama-cpp.nix { inherit pkgs lib config; };
  llama-server = lib.getExe' llama-cpp "llama-server";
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
      models = import ./llama-swap-models.nix { inherit pkgs lib llama-server; };
    };
  };
}
