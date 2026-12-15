{ ... }: {

  fileSystems = {
    "/".options = [
      "compress=zstd"
      "discard=async"
      "noatime"
    ];
    #    "/mnt/raw-nixos".options = [ "compress=zstd" "discard=async" "noatime" ];
    #    "/mnt/raw-backup".options = [ "compress=zstd" "discard=async" "noatime" ];
    "/home" = {
      options = [
        "compress=zstd"
        "discard=async"
        "noatime"
      ];
      depends = [ "/" ];
    };
    #    "/home/radek/Games".options = [ "compress=zstd" "discard=async" "noatime" ];
    "/nix" = {
      options = [
        "compress=zstd"
        "discard=async"
        "noatime"
      ];
      depends = [ "/" ];
    };
    "/mnt/magazyn" = {
      options = [
        "compress=zstd"
        "discard=async"
        "noatime"
      ];
      depends = [ "/" ];
    };
    "/swap" = {
      options = [ "noatime" ];
      depends = [ "/" ];
    };
  };
  swapDevices = [
    {
      device = "/swap/swapfile";
      size = 16384;
    }
  ];
}
