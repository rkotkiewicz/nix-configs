{ lib, ... }:
{
  imports = [
    ./loki.nix
    ./vector.nix
    ./node-exporter.nix
  ];

  options.monitoring = {
    lokiRetention = lib.mkOption {
      type = lib.types.str;
      description = "How long Loki retains logs.";
    };
    lokiListenAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Address Loki listens on.";
    };
  };
}
