{
  monitoring.lokiRetention = "30d";

  services.prometheus = {
    enable = true;
    port = 9090;
    listenAddress = "127.0.0.1";
    retentionTime = "30d";
    extraFlags = [ "--storage.tsdb.retention.size=5GB" ];
    scrapeConfigs = [
      {
        job_name = "node_exporter";
        static_configs = [
          { targets = [ "localhost:9100" ]; }
        ];
      }
      {
        # llama-swap exposes GPU telemetry; keep only those, since its
        # CPU/memory series would duplicate node_exporter under new names.
        job_name = "llama-swap";
        static_configs = [
          { targets = [ "localhost:9292" ]; }
        ];
        metric_relabel_configs = [
          {
            source_labels = [ "__name__" ];
            regex = "llamaswap_gpu_.*";
            action = "keep";
          }
        ];
      }
    ];
    exporters.node.listenAddress = "127.0.0.1";
  };

  systemd.services.loki.serviceConfig.MemoryMax = "1G";
  systemd.services.vector.serviceConfig.MemoryMax = "512M";
}
