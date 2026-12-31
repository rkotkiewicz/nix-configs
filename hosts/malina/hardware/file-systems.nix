{ ... }:

{
  fileSystems = {
    "/" = {
      options = [ "noatime" ];
    };

    "/boot" = {
      options = [ "nofail" ];
    };

    "/boot/firmware" = {
      device = "/dev/disk/by-uuid/8295-9A79";
      fsType = "vfat";
      options = [ "nofail" ];
    };
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 1024;
    }
  ];
}
