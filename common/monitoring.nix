{ config, lib, ... }:
{
  options.monitoring = {
    lokiRetention = lib.mkOption {
      type = lib.types.str;
      description = "How long Loki retains logs.";
    };
    lokiListenAddress = lib.mkOption {
      type = lib.types.str;
      default = "127.0.0.1";
      description = "Address Loki listens on.";
    };
  };

  config = {
    services.loki = {
      enable = true;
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

    services.vector = {
      enable = true;
      journaldAccess = true;
      settings = {
        data_dir = "/var/lib/vector";
        sources.journald = {
          type = "journald";
          current_boot_only = false;
          since_now = true;
        };
        transforms.add_metadata = {
          type = "remap";
          inputs = [ "journald" ];
          source = ''
            .host = get_hostname!()
            .unit = string(._SYSTEMD_UNIT) ?? "unknown"
            .message = redact(string(.message) ?? "", filters: [
              r'(?i)(password|passwd|token|secret|api[_-]?key)["\s:=]+\S+',
              r'(?i)bearer\s+[a-z0-9._~+/=-]+',
            ])
          '';
        };
        sinks.loki = {
          type = "loki";
          inputs = [ "add_metadata" ];
          endpoint = "http://localhost:3100";
          encoding.codec = "json";
          labels = {
            host = "{{ host }}";
            unit = "{{ unit }}";
            job = "vector";
          };
        };
      };
    };

    services.prometheus = {
      enable = true;
      port = 9090;
      scrapeConfigs = [
        {
          job_name = "node_exporter";
          static_configs = [
            {
              targets = [ "localhost:9100" ];
            }
          ];
        }
      ];
    };

    services.prometheus.exporters.node = {
      enable = true;
      enabledCollectors = [ "systemd" ];
    };
  };
}
