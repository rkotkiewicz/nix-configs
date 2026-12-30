{ ... }:

{
  monitoring.lokiRetention = "72h";
  monitoring.lokiListenAddress = "0.0.0.0";

  # Grafana on pc.
  networking.firewall.extraInputRules = "ip saddr 192.168.2.183 tcp dport 3100 accept";

  systemd.services.loki.serviceConfig.MemoryMax = "384M";
}
