{ config, ... }:
{
  sops.secrets.grafana_secret_key = {
    owner = "grafana";
    group = "grafana";
  };

  services.grafana = {
    enable = true;
    provision.enable = true;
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
  };
}
