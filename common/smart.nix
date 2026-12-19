{ pkgs, ... }: {
  environment.systemPackages = [
    pkgs.smartmontools
    pkgs.hdparm
  ];

  services.smartd = {
    enable = true;
  };
}
