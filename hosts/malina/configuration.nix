# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{
  pkgs,
  ...
}:

{
  nixpkgs.overlays = [
    # Temporary: apply the upstream dependency-relax fixes for yeelight
    # (flit_core<4 vs 4.2.0) and python-roborock (pycryptodome~=3.18 vs 4.6.0)
    # until nixos-unstable syncs them from master.
    (_: prev: {
      pythonPackagesExtensions = prev.pythonPackagesExtensions ++ [
        (_: pythonPrev: {
          yeelight = pythonPrev.yeelight.overridePythonAttrs (_: {
            pythonRelaxBuildSystem = [ "flit-core" ];
          });
          python-roborock = pythonPrev.python-roborock.overridePythonAttrs (old: {
            pythonRelaxDeps = (old.pythonRelaxDeps or [ ]) ++ [ "pycryptodome" ];
          });
        })
      ];
    })
  ];

  boot.loader.generic-extlinux-compatible.enable = true;

  # Boot with the kernel's mainline DTB; the firmware's downstream Pi DTB
  # advertises USB as brcm,bcm2708-usb, which the mainline dwc2 driver ignores.
  boot.loader.generic-extlinux-compatible.useGenerationDeviceTree = true;

  # uboot is opt-in (default off); the Pi firmware needs it to boot.
  hardware.raspberry-pi.firmware = {
    enable = true;
    uboot.enable = true;
  };

  # Load UAS early in the initrd so USB storage enclosures are available.
  boot.initrd.kernelModules = [ "uas" ];

  powerManagement.cpuFreqGovernor = "performance";

  boot.kernel.sysctl = {
    "kernel.sched_autogroup_enabled" = 0;
    "vm.swappiness" = 10;
    "vm.vfs_cache_pressure" = 200;
    "net.ipv6.conf.eth0.accept_ra" = 2;
    "net.ipv6.conf.eth0.accept_ra_rt_info_max_plen" = 64;
    "net.ipv6.conf.eth0.autoconf" = 1;
  };
  boot.kernelPackages = pkgs.linuxPackages_6_12;

  # Hardware watchdog: auto-reboot on system hang; 60s tolerates transient
  # load spikes (e.g. deploy I/O) without false reboots.
  systemd.settings.Manager.RuntimeWatchdogSec = "60s";

  hardware.enableRedistributableFirmware = true;

  networking.hostName = "malina";

  networking.useDHCP = false;
  networking.interfaces.eth0.useDHCP = true;
  networking.dhcpcd.IPv6rs = false;

  nix.settings = {
    download-buffer-size = 524288000; # 500 MiB
    trusted-users = [
      "root"
      "nixos"
    ];
  };

  environment.systemPackages = with pkgs; [
    git
    pam_ssh_agent_auth
    usbutils
  ];

  services.openssh = {
    enable = true;

    settings.PasswordAuthentication = false;
    settings.KbdInteractiveAuthentication = false;
  };

  security.pam = {
    rssh = {
      enable = true;
      settings.auth_key_file = "/etc/ssh/authorized_keys.d/nixos";
    };

    services.sudo.rssh = true;
  };

  # firewall.extraInputRules requires the nftables backend.
  networking.nftables.enable = true;

  networking.firewall.allowedTCPPorts = [
    8080
    8123
    8081
    1883
  ];

  users.users.nixos = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
    openssh.authorizedKeys.keys = [
      "sk-ssh-ed25519@openssh.com AAAAGnNrLXNzaC1lZDI1NTE5QG9wZW5zc2guY29tAAAAIJSTiqfCvDnjUbPlFcp0+JAx6EBP3z5ERb6DTjAFJcFnAAAABHNzaDo= radek@pc"
      "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIBOXmInDpsNfNHyDqYFghEeiui4dcTxHEdRDfCh3ZUFW backup-key-2026-02-12"
    ];
  };

  fileSystems."/boot/firmware" = {
    device = "/dev/disk/by-label/FIRMWARE";
    fsType = "vfat";
    options = [ "nofail" ];
  };

  fileSystems."/boot" = {
    device = "/dev/disk/by-label/NIXOS_BOOT";
    fsType = "ext4";
    options = [ "nofail" ];
  };

  fileSystems."/" = {
    options = [ "noatime" ];
  };

  swapDevices = [
    {
      device = "/swapfile";
      size = 1024;
    }
  ];

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "26.11"; # Did you read the comment?
}
