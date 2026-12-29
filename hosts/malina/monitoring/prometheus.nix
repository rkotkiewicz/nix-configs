{ ... }:

{
  services.prometheus.retentionTime = "3d";
  services.prometheus.extraFlags = [ "--storage.tsdb.retention.size=1GB" ];
}
