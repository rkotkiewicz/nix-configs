{
  pkgs,
  lib,
  config,
  ...
}:
let
  llamaModels = import ../llama-cpp/models.nix { inherit pkgs lib config; };
  citronModels = import ../citron/models.nix { inherit pkgs lib config; };
  models = llamaModels // citronModels;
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
