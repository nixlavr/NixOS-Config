

{
  description = "Nix Lavr Config";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    onec-devkit.url = "github:NixLavr/1C-NixOS-DevKit";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    onec-devkit,
    nixpkgs,
    home-manager,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config = {
        allowUnFree = true;
      };
    };
  in {
    nixpkgs.config.allowUnfree = true;
    nixosConfigurations = {
      Plasma = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs self system;};
        modules = [
          ./hosts/plasma.nix
          ./hardware-configuration.nix
          onec-devkit.nixosModules.default
        ];
      };
      Niri = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs self system;};
        modules = [
          ./hosts/niri.nix
          ./hardware-configuration.nix
          onec-devkit.nixosModules.default
        ];
      };
    };
    homeConfigurations.lavr = home-manager.lib.homeManagerConfiguration {
      pkgs = nixpkgs.legacyPackages.${system};
      extraSpecialArgs = {inherit inputs;};
      modules = [
        ./home/default.nix
      ];
    };
  };
}
