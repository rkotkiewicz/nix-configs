{ config, ... }:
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
          access = "proxy";
          url = "http://127.0.0.1:9090";
          isDefault = true;
        }
        {
          name = "Local Loki (PC)";
          type = "loki";
          access = "proxy";
          url = "http://127.0.0.1:3100";
        }
        {
          name = "Malina Prometheus (Pi 3)";
          type = "prometheus";
          access = "proxy";
          url = "http://malina:9090";
        }
        {
          name = "Malina Loki (Pi 3)";
          type = "loki";
          access = "proxy";
          url = "http://malina:3100";
        }
      ];
    };
  };
}
