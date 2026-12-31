{ pkgs, ... }:
let
  nodeExporterFull = pkgs.fetchurl {
    name = "node-exporter-full.json";
    url = "https://grafana.com/api/dashboards/1860/revisions/46/download";
    hash = "sha256-5Y3cXcU11MkB+U2pZIvD49Wue2946Y4YW86LKJlhzqM=";
  };

  dashboards = pkgs.runCommand "grafana-dashboards" { } ''
    mkdir -p $out
    cp ${nodeExporterFull} $out/node-exporter-full.json
    cp ${./dashboards/loki-logs.json} $out/loki-logs.json
    cp ${./dashboards/malina-health.json} $out/malina-health.json
    cp ${./dashboards/system.json} $out/system.json
  '';
in
{
  services.grafana.provision.dashboards.settings.providers = [
    {
      name = "default";
      allowUiUpdates = false;
      options.path = dashboards;
    }
  ];
}
