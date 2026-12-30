{ ... }:
let
  # Grafana alert rule: instant Prometheus query -> reduce(last) -> threshold(gt 0).
  alertRule = uid: title: expr: summary: {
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
        datasourceUid = "malina-prometheus";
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
          (alertRule "malina-scrape-down" "Malina scrape target down" "max(up == bool 0)"
            "A scrape target on malina is down"
          )
          (alertRule "malina-failed-unit" "Failed unit on malina"
            "max(node_systemd_unit_state{state=\"failed\"})"
            "A systemd unit on malina is in failed state"
          )
          (alertRule "malina-probe-down" "Blackbox target down" "max(probe_success == bool 0)"
            "A blackbox probe target on malina is unreachable"
          )
        ];
      }
    ];
  };
}
