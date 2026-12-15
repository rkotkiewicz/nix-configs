{ inputs, ... }:
let
  hardwareModules = inputs.hardware.nixosModules;
  sopsModules = inputs.sops-nix.nixosModules;
  homeManagerModules = inputs.home-manager.nixosModules;
in
{
  imports = [
    ./configuration.nix
    ./hardware-configuration.nix
    ./user.nix
    ./file-systems.nix
    #      ./btrbk.nix
    ./sound.nix
    ./shell.nix
    ./display-server.nix
    ./sshd.nix
    ./solokey2.nix
    #      ./ups.nix
    ./direnv.nix
    ./ai/llama-swap.nix
    ./monitoring.nix
    ./grafana.nix
    #    ./ai/comfyui.nix
    ./ai/karakeep.nix
    ./gc.nix

    ../../common/locale.nix
    ../../common/nix.nix
    ../../common/sops.nix
    ../../common/monitoring.nix

    hardwareModules.common-pc
    hardwareModules.common-pc-ssd
    hardwareModules.common-cpu-amd-pstate
    hardwareModules.common-gpu-amd

    sopsModules.sops

    homeManagerModules.home-manager
    {
      home-manager = {
        useGlobalPkgs = true;
        useUserPackages = true;
        extraSpecialArgs = { inherit inputs; };
        users.radek = {
          imports = [ ./home-manager/home.nix ];
        };
      };
    }
  ];
}
