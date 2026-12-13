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
            .priority_num = to_int(string(.PRIORITY) ?? "6") ?? 6
            .level = if .priority_num >= 7 {
              "debug"
            } else if .priority_num == 6 {
              "info"
            } else if .priority_num == 5 {
              "notice"
            } else if .priority_num == 4 {
              "warning"
            } else if .priority_num == 3 {
              "error"
            } else {
              "critical"
            }
            .syslog_identifier = string(.SYSLOG_IDENTIFIER) ?? "unknown"
            .pid = string(._PID) ?? "unknown"
            .message = strip_ansi_escape_codes(string(.message) ?? "")

            if .unit == "home-assistant.service" {
              p = parse_regex(.message, r'^(?P<ts>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}\.\d{3}[+-]\d{2}:\d{2}) (?P<lvl>[A-Z]+) \((?P<thread>[^)]+)\) \[(?P<logger>[^\]]+)\] (?P<msg>.*)$') ?? {}
              if is_string(p.msg) {
                .level = downcase(string!(p.lvl))
                .message = string!(p.msg)
              }
            } else if .unit == "zigbee2mqtt.service" {
              p = parse_regex(.message, r'^\[(?P<ts>\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2})\] (?P<lvl>[a-zA-Z]+):\s*(?P<msg>.*)$') ?? {}
              if is_string(p.msg) {
                l = downcase(string!(p.lvl))
                .level = if l == "warn" { "warning" } else { l }
                .message = string!(p.msg)
              }
            } else if includes(["grafana.service", "loki.service", "vector.service"], .unit) {
              p = parse_logfmt(.message) ?? {}
              if is_string(p.level) && is_string(p.msg) {
                l = downcase(string!(p.level))
                .level = if l == "warn" { "warning" } else { l }
                .message = string!(p.msg)
              }
            }

            .message = redact(string!(.message), filters: [
              r'(?i)(password|passwd|token|secret|api[_-]?key)["\s:=]+\S+',
              r'(?i)bearer\s+[a-z0-9._~+/=-]+',
            ])
          '';
        };
        # Keep the monitoring stack's own info logs in journald but out of Loki
        # to avoid a query feedback loop and noise.
        transforms.drop_self_info = {
          type = "filter";
          inputs = [ "add_metadata" ];
          condition = ''
            .level != "info" || (.unit != "loki.service" && .unit != "grafana.service" && .unit != "vector.service")
          '';
        };
        sinks.loki = {
          type = "loki";
          inputs = [ "drop_self_info" ];
          endpoint = "http://localhost:3100";
          encoding.codec = "text";
          structured_metadata = {
            level = "{{ level }}";
            syslog_identifier = "{{ syslog_identifier }}";
            pid = "{{ pid }}";
          };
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
