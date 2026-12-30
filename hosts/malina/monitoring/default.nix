{
  imports = [
    ../../../common/monitoring
    ./loki.nix
    ./victoriametrics.nix
    ./vector.nix
    ./blackbox.nix
    ./process-exporter.nix
  ];
}
