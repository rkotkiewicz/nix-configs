{ config, ... }:
{
  services.loki = {
    enable = true;
    extraFlags = [ "-log.level=warn" ];
    configuration = {
      auth_enabled = false;
      server = {
        http_listen_port = 3100;
        http_listen_address = config.monitoring.lokiListenAddress;
      };
      common = {
        path_prefix = "/var/lib/loki";
        replication_factor = 1;
        storage.filesystem = {
          chunks_directory = "/var/lib/loki/chunks";
          rules_directory = "/var/lib/loki/rules";
        };
        ring = {
          kvstore.store = "inmemory";
          instance_addr = "127.0.0.1";
        };
      };
      schema_config.configs = [
        {
          from = "2024-01-01";
          store = "tsdb";
          object_store = "filesystem";
          schema = "v13";
          index = {
            prefix = "index_";
            period = "24h";
          };
        }
      ];
      limits_config = {
        retention_period = config.monitoring.lokiRetention;
        discover_service_name = [ ];
        ingestion_rate_mb = 8;
        ingestion_burst_size_mb = 16;
        per_stream_rate_limit = "5MB";
        per_stream_rate_limit_burst = "15MB";
      };
      compactor = {
        working_directory = "/var/lib/loki/compactor";
        retention_enabled = true;
        delete_request_store = "filesystem";
      };
    };
  };
}
