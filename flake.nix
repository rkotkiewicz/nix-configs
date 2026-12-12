{
  description = "My NixOS configuration";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    hardware = {
      url = "github:nixos/nixos-hardware";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    sops-nix = {
      url = "github:Mic92/sops-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    deploy-rs = {
      url = "github:serokell/deploy-rs";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    firefox-addons = {
      url = "git+https://gitlab.com/rycee/nur-expressions?dir=pkgs/firefox-addons";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    plasma-manager = {
      url = "github:nix-community/plasma-manager";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.home-manager.follows = "home-manager";
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      home-manager,
      hardware,
      sops-nix,
      deploy-rs,
      firefox-addons,
      plasma-manager,
      ...
    }@inputs:
    let
      malinaPkgs = import nixpkgs { system = "aarch64-linux"; };
      # Use the nixpkgs deploy-rs binary with the input's lib so the aarch64
      # activation binary is fetched from cache.nixos.org (deploy-rs README).
      deployPkgs = import nixpkgs {
        system = "aarch64-linux";
        overlays = [
          inputs.deploy-rs.overlays.default
          (_final: prev: {
            deploy-rs = {
              inherit (malinaPkgs) deploy-rs;
              lib = prev.deploy-rs.lib;
            };
          })
        ];
      };
    in
    {

      nixosConfigurations = {
        pc = nixpkgs.lib.nixosSystem {
          specialArgs = {
            inherit inputs;
          };

          system = "x86_64-linux";

          modules = [ ./hosts/pc ];
        };

        malina = nixpkgs.lib.nixosSystem {
          specialArgs = { inherit inputs; };

          system = "aarch64-linux";

          modules = [ ./hosts/malina ];
        };
      };

      deploy.nodes.malina = {
        hostname = "malina";
        profiles.system = {
          sshUser = "nixos";
          user = "root";
          sshOpts = [ "-A" ];
          path = deployPkgs.deploy-rs.lib.activate.nixos self.nixosConfigurations.malina;
        };
      };

      formatter = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system: nixpkgs.legacyPackages.${system}.nixfmt-tree
      );

      checks = nixpkgs.lib.genAttrs [ "x86_64-linux" "aarch64-linux" ] (
        system: deploy-rs.lib.${system}.deployChecks self.deploy
      );
    };
}
