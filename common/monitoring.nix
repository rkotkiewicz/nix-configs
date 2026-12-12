{ config, lib, ... }:
{
  options.monitoring.lokiRetention = lib.mkOption {
    type = lib.types.str;
    description = "How long Loki retains logs.";
  };

  config = {
    services.loki = {
      enable = true;
      configuration = {
        auth_enabled = false;
        server.http_listen_port = 3100;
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
        limits_config.retention_period = config.monitoring.lokiRetention;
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
            .unit = ._SYSTEMD_UNIT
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
    };
  };
}
