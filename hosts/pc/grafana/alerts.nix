{ ... }:
let
  # Grafana alert rule: instant Prometheus query -> reduce(last) -> threshold(gt 0).
  alertRule = datasource: uid: title: expr: summary: {
    inherit uid title;
    condition = "C";
    for = "1m";
    data = [
      {
        refId = "A";
        relativeTimeRange = {
          from = 600;
          to = 0;
        };
        datasourceUid = datasource;
        model = {
          inherit expr;
          instant = true;
          refId = "A";
        };
      }
      {
        refId = "B";
        datasourceUid = "__expr__";
        model = {
          expression = "A";
          reducer = "last";
          refId = "B";
          type = "reduce";
        };
      }
      {
        refId = "C";
        datasourceUid = "__expr__";
        model = {
          conditions = [
            {
              evaluator = {
                params = [ 0 ];
                type = "gt";
              };
            }
          ];
          expression = "B";
          refId = "C";
          type = "threshold";
        };
      }
    ];
    noDataState = "NoData";
    execErrState = "Error";
    isPaused = false;
    labels = {
      severity = "critical";
    };
    annotations = {
      inherit summary;
    };
  };
in
{
  services.grafana.provision.alerting.rules.settings = {
    apiVersion = 1;
    groups = [
      {
        name = "malina-health";
        folder = "Malina";
        interval = "1m";
        orgId = 1;
        rules = [
          (alertRule "malina-prometheus" "malina-scrape-down" "Malina scrape target down" "max(up == bool 0)"
            "A scrape target on malina is down"
          )
          (alertRule "malina-prometheus" "malina-failed-unit" "Failed unit on malina"
            "max(node_systemd_unit_state{state=\"failed\"})"
            "A systemd unit on malina is in failed state"
          )
          (alertRule "malina-prometheus" "malina-probe-down" "Blackbox target down"
            "max(probe_success == bool 0)"
            "A blackbox probe target on malina is unreachable"
          )
        ];
      }
      {
        name = "pc-gpu";
        folder = "PC";
        interval = "1m";
        orgId = 1;
        rules = [
          (alertRule "pc-prometheus" "pc-gpu-vram-high" "PC GPU VRAM above 90%"
            "max(llamaswap_gpu_memory_used_bytes / llamaswap_gpu_memory_total_bytes > bool 0.9)"
            "PC GPU VRAM usage above 90%"
          )
          (alertRule "pc-prometheus" "pc-gpu-temp-high" "PC GPU temperature above 85C"
            "max(llamaswap_gpu_temperature_celsius > bool 85)"
            "PC GPU temperature above 85C"
          )
        ];
      }
    ];
  };
}
