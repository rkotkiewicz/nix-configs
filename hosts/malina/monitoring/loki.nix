{ ... }:

{
  monitoring.lokiRetention = "72h";
  monitoring.lokiListenAddress = "0.0.0.0";

  systemd.services.loki.serviceConfig.MemoryMax = "384M";
}
