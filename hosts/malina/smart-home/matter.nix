{ ... }:

{
  users.users.matter = {
    isSystemUser = true;
    home = "/var/lib/matter-server";
    createHome = true;
    group = "matter";
    linger = true;
    autoSubUidGidRange = true;
    shell = "/run/current-system/sw/bin/nologin";
    hashedPassword = "!";
  };

  users.groups.matter = { };

  # Create the data directory owned by the matter user before the container starts.
  systemd.tmpfiles.rules = [
    "d /var/lib/matter-server/data 0700 matter matter -"
  ];

  virtualisation.oci-containers.containers.matter-server = {
    image = "ghcr.io/matter-js/matterjs-server:stable";
    labels = {
      "io.containers.autoupdate" = "registry";
    };

    podman.user = "matter";
    extraOptions = [
      "--network=host"
      "--userns=keep-id:uid=1000,gid=1000"
    ];

    volumes = [ "/var/lib/matter-server/data:/data" ];

    environment = {
      PRIMARY_INTERFACE = "eth0";
      LISTEN_ADDRESS = "127.0.0.1";
      LOG_LEVEL = "warning";
    };
  };
}
