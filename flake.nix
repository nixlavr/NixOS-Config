{
  description = "Nix Lavr Config";

  nixConfig = {
    extra-substituters = ["https://cache.lantian.pub/lantian"];
    extra-trusted-public-keys = [
      "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
    ];
  };

  inputs = {
    nixpkgs.follows = "nix-cachyos-kernel/nixpkgs";
    nix-cachyos-kernel.url = "github:xddxdd/nix-cachyos-kernel/release";
    onec-devkit.url = "github:NixLavr/1C-NixOS-DevKit";
    luciole.url = "github:noctalia-dev/luciole";
    umbriel.url = "github:noctalia-dev/umbriel";
    noctalia = {
      url = "github:noctalia-dev/noctalia";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    noctalia-official-plugins = {
      url = "github:noctalia-dev/official-plugins";
      flake = false;
    };
    noctalia-community-plugins = {
      url = "github:noctalia-dev/community-plugins";
      flake = false;
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    stylix = {
      url = "github:nix-community/stylix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms = {
      url = "github:AvengeMedia/DankMaterialShell";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    dms-plugins = {
      url = "github:AvengeMedia/dms-plugins";
      flake = false;
    };
    llm-agents.url = "github:numtide/llm-agents.nix";
  };

  outputs = {
    self,
    onec-devkit,
    nixpkgs,
    umbriel,
    home-manager,
    ...
  } @ inputs: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config = {
        allowUnfree = true;
        # Only used to build vue-language-server, which pins this pnpm version.
        permittedInsecurePackages = ["pnpm-11.27.0"];
      };
    };
    mkHome = desktopShell:
      home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {inherit inputs desktopShell;};
        modules = [./home/default.nix];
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
      umbriel = nixpkgs.lib.nixosSystem {
        specialArgs = {inherit inputs self system;};
        modules = [
          ./hosts/umbriel.nix
          umbriel.nixosModules.default
          ./hardware-configuration.nix
          onec-devkit.nixosModules.default
        ];
      };
    };
    homeConfigurations = {
      lavr = mkHome "noctalia";
      lavr-dms = mkHome "dms";
    };
  };
}
