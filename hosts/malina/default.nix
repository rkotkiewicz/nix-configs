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

    hardwareModules.raspberry-pi-3
    sopsModules.sops

    ./smart-home
    ./monitoring
    ./podman.nix
    ./avahi.nix
    ./gc.nix
    # smartd needs SMART-capable disks; malina has none (exit status 17).
    # ../../common/smart.nix

    ./disable-docs.nix
  ];
}
