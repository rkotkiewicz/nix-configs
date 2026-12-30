{ pkgs, ... }:

let
  blackboxConfig = pkgs.writeText "blackbox.yml" ''
    modules:
      http_2xx:
        prober: http
        timeout: 5s
        http:
          preferred_ip_protocol: ip4
      tcp_connect:
        prober: tcp
        timeout: 5s
  '';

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
  services.prometheus.exporters.blackbox = {
    enable = true;
    configFile = blackboxConfig;
    # Only the local Prometheus scrapes it.
    listenAddress = "127.0.0.1";
  };

  services.prometheus.scrapeConfigs = [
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
            # Shelly probes disabled pending network refactoring; the devices
            # do not answer HTTP probes. See TODO.md.
            # "http://Shelly1MiniG4-206EF105E9B0.local/"
            # "http://Shelly1MiniG4-206EF105E564.local/"
            # "http://Shelly1MiniG4-98A316798F04.local/"
            # "http://Shelly1MiniG4-98A3166CA5A0.local/"
            # "http://Shelly1MiniG4-98A3166DC1EC.local/"
            # "http://Shelly1PMMiniG4-E4B0636A4A6C.local/"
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
}
