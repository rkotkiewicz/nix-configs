{ pkgs, ... }:
{
  services.comfyui = {
    enable = true;
    package = pkgs.pkgsRocm.comfyui;
    models = import ./models.nix;
  };
}
