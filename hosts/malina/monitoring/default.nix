{
  imports = [
    ../../../common/monitoring
    ./loki.nix
    ./prometheus.nix
    ./vector.nix
    ./blackbox.nix
    ./process-exporter.nix
  ];
}
