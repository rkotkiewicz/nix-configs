{ ... }:

let
  # Standard blackbox pattern: pass each target as ?target= to the local
  # exporter, keep the real target as the instance label.
  blackboxRelabel = [
    {
      source_labels = [ "__address__" ];
      target_label = "__param_target";
    }
    {
      source_labels = [ "__param_target" ];
      target_label = "instance";
    }
    {
      target_label = "__address__";
      replacement = "127.0.0.1:9115";
    }
  ];
in
{
  # Grafana on pc.
  networking.firewall.extraInputRules = "ip saddr 192.168.2.183 tcp dport 8428 accept";

  services.victoriametrics = {
    enable = true;
    listenAddress = ":8428";
    retentionPeriod = "1";
    prometheusConfig = {
      scrape_configs = [
        {
          job_name = "node_exporter";
          static_configs = [
            { targets = [ "localhost:9100" ]; }
          ];
        }
        {
          job_name = "process-exporter";
          static_configs = [
            { targets = [ "127.0.0.1:9256" ]; }
          ];
        }
        # Shelly probes disabled pending network refactoring; see TODO.md.
        {
          job_name = "blackbox-http";
          metrics_path = "/probe";
          params = {
            module = [ "http_2xx" ];
          };
          static_configs = [
            {
              targets = [
                "http://openwrt.lan/"
                "http://slzb-mr5u.lan/"
                "http://slzb-mr5u.lan:8080/node"
                "http://localhost:8080/"
              ];
            }
          ];
          relabel_configs = blackboxRelabel;
        }
        {
          job_name = "blackbox-tcp";
          metrics_path = "/probe";
          params = {
            module = [ "tcp_connect" ];
          };
          static_configs = [
            # zigbee coordinator port on the SLZB-MR5U; blackbox has no MQTT
            # prober, so this TCP check stands in for the z2m bridge state.
            { targets = [ "slzb-mr5u.lan:6638" ]; }
          ];
          relabel_configs = blackboxRelabel;
        }
      ];
    };
  };
}
