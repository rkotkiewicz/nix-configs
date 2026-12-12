{
  monitoring.lokiRetention = "72h";
  services.prometheus.retentionTime = "3d";

  # Allow monitoring access only from the PC.
  networking.firewall.extraInputRules = ''
    ip saddr 192.168.2.183 tcp dport { 3100, 9090, 9100 } accept
  '';
}
