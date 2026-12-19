{ inputs, ... }:
let
  hardwareModules = inputs.hardware.nixosModules;
  sopsModules = inputs.sops-nix.nixosModules;
in
{
  imports = [
    ./configuration.nix

    ./hardware-configuration.nix

    ../../common/locale.nix
    ../../common/nix.nix
    ../../common/sops.nix
    ../../common/monitoring.nix

    hardwareModules.raspberry-pi-3
    sopsModules.sops

    ./home-assistant.nix
    ./monitoring.nix
    ./uptime-kuma.nix
    ./zigbee2mqtt.nix
    ./matter.nix
    ./mosquitto.nix
    ./podman.nix
    ./avahi.nix
    ./gc.nix
    ../../common/smart.nix

    ./disable-docs.nix
  ];
}
