{ ... }:

{
  services.prometheus.exporters.process = {
    enable = true;
    # Only the local Prometheus scrapes it.
    listenAddress = "127.0.0.1";
    settings.process_names = [
      {
        name = "home-assistant";
        cmdline = [ "homeassistant" ];
      }
      {
        name = "mosquitto";
        cmdline = [ "mosquitto" ];
      }
      {
        name = "zigbee2mqtt";
        cmdline = [ "zigbee2mqtt" ];
      }
      # Match the script name, not the container name: conmon also carries
      # "matter-server" as its -n argument.
      {
        name = "matter-server";
        cmdline = [ "MatterServer" ];
      }
      {
        name = "blackbox-exporter";
        cmdline = [ "blackbox_exporter" ];
      }
      {
        name = "prometheus";
        cmdline = [ "bin/prometheus" ];
      }
      {
        name = "node-exporter";
        cmdline = [ "bin/node_exporter" ];
      }
      {
        name = "loki";
        cmdline = [ "bin/loki" ];
      }
      {
        name = "vector";
        cmdline = [ "bin/vector" ];
      }
    ];
  };

  systemd.services.prometheus-process-exporter.serviceConfig.MemoryMax = "64M";

  services.prometheus.scrapeConfigs = [
    {
      job_name = "process-exporter";
      static_configs = [
        {
          targets = [ "127.0.0.1:9256" ];
        }
      ];
    }
  ];
}
