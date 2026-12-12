{
  monitoring.lokiRetention = "72h";
  monitoring.lokiListenAddress = "0.0.0.0";
  services.prometheus.retentionTime = "3d";
  services.prometheus.extraFlags = [ "--storage.tsdb.retention.size=1GB" ];

  systemd.services.loki.serviceConfig.MemoryMax = "384M";
  systemd.services.vector.serviceConfig.MemoryMax = "128M";

  # Allow monitoring access only from the PC.
  networking.firewall.extraInputRules = ''
    ip saddr 192.168.2.183 tcp dport { 3100, 9090, 9100 } accept
  '';
}
