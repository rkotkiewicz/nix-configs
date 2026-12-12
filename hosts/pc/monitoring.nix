{
  monitoring.lokiRetention = "30d";
  monitoring.lokiListenAddress = "127.0.0.1";
  services.prometheus.retentionTime = "30d";
  services.prometheus.listenAddress = "127.0.0.1";
  services.prometheus.exporters.node.listenAddress = "127.0.0.1";
  services.prometheus.extraFlags = [ "--storage.tsdb.retention.size=5GB" ];

  systemd.services.loki.serviceConfig.MemoryMax = "1G";
  systemd.services.vector.serviceConfig.MemoryMax = "512M";
}
