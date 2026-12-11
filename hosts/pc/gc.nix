{ ... }:

{
  programs.nh = {
    enable = true;
    clean.enable = true;
    clean.dates = "daily";
    clean.extraArgs = "--keep-since 7d --keep 5";
    flake = "/home/radek/programowanie/nix-configs";
  };
}
