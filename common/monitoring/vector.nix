{ ... }:
{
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
          } else if .unit == "prometheus-blackbox-exporter.service" {
            # Blackbox logs level=ERROR to stderr without a syslog priority, so
            # journald marks it info; read the embedded level but keep the full
            # message so the failing target stays visible.
            p = parse_logfmt(.message) ?? {}
            if is_string(p.level) {
              l = downcase(string!(p.level))
              .level = if l == "warn" { "warning" } else { l }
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
}
