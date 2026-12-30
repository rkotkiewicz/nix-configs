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
in
{
  services.prometheus.exporters.blackbox = {
    enable = true;
    configFile = blackboxConfig;
    # Only the local VictoriaMetrics scrapes it.
    listenAddress = "127.0.0.1";
  };
}
