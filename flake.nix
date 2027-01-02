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

  outputs = inputs: let
    inherit (import ./lib {inherit inputs;}) mkHost mkHome;
  in {
    nixosConfigurations = builtins.mapAttrs mkHost {
      umbriel = ./hosts/umbriel;
      Niri = ./hosts/niri;
      Plasma = ./hosts/plasma;
    };

    homeConfigurations = {
      lavr = mkHome {myHome.desktop.noctalia.enable = true;};
      lavr-dms = mkHome {myHome.desktop.dms.enable = true;};
    };
  };
}
