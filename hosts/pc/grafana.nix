{ config, pkgs, ... }:
let
  nodeExporterFull = pkgs.fetchurl {
    name = "node-exporter-full.json";
    url = "https://grafana.com/api/dashboards/1860/revisions/46/download";
    hash = "sha256-5Y3cXcU11MkB+U2pZIvD49Wue2946Y4YW86LKJlhzqM=";
  };

  dashboards = pkgs.runCommand "grafana-dashboards" { } ''
    mkdir -p $out
    cp ${nodeExporterFull} $out/node-exporter-full.json
    cp ${./grafana-dashboards/loki-logs.json} $out/loki-logs.json
  '';
in
{
  sops.secrets.grafana_secret_key = {
    owner = "grafana";
    group = "grafana";
  };

  services.grafana = {
    enable = true;
    settings = {
      server = {
        http_addr = "127.0.0.1";
        http_port = 3001;
      };
      security = {
        admin_user = "admin";
        secret_key = "";
        secret_key_file = config.sops.secrets.grafana_secret_key.path;
      };
    };

    provision = {
      enable = true;
      datasources.settings.datasources = [
        {
          name = "Local Prometheus (PC)";
          type = "prometheus";
          uid = "pc-prometheus";
          access = "proxy";
          url = "http://127.0.0.1:9090";
          isDefault = true;
        }
        {
          name = "Local Loki (PC)";
          type = "loki";
          uid = "pc-loki";
          access = "proxy";
          url = "http://127.0.0.1:3100";
        }
        {
          name = "Malina Prometheus (Pi 3)";
          type = "prometheus";
          uid = "malina-prometheus";
          access = "proxy";
          url = "http://malina:9090";
        }
        {
          name = "Malina Loki (Pi 3)";
          type = "loki";
          uid = "malina-loki";
          access = "proxy";
          url = "http://malina:3100";
        }
      ];
      dashboards.settings.providers = [
        {
          name = "default";
          allowUiUpdates = false;
          options.path = dashboards;
        }
      ];
    };
  };
}
