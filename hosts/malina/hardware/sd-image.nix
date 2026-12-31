{ lib, ... }:

{
  image.modules.sd-card = {
    fileSystems."/" = {
      device = lib.mkForce "/dev/disk/by-label/NIXOS_SD";
    };

    fileSystems."/boot" = {
      device = lib.mkForce "/dev/disk/by-label/NIXOS_BOOT";
    };

    fileSystems."/boot/firmware" = {
      device = lib.mkForce "/dev/disk/by-label/FIRMWARE";
      options = lib.mkForce [
        "nofail"
        "noauto"
      ];
    };
  };
}
