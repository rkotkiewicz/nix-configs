{
  services.grafana.provision.datasources.settings.datasources = [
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
      name = "Malina VictoriaMetrics (Pi 3)";
      type = "prometheus";
      uid = "malina-prometheus";
      access = "proxy";
      url = "http://malina:8428";
    }
    {
      name = "Malina Loki (Pi 3)";
      type = "loki";
      uid = "malina-loki";
      access = "proxy";
      url = "http://malina:3100";
    }
  ];
}
