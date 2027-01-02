{inputs}: let
  inherit (inputs.nixpkgs) lib;
  system = "x86_64-linux";

  # Every .nix file under a folder. New modules are picked up by themselves and do
  # nothing until their enable option is set.
  modulesIn = folder:
    lib.filter (lib.hasSuffix ".nix") (map toString (lib.filesystem.listFilesRecursive folder));
in {
  inherit modulesIn;

  # A system from ../hosts/<folder>; "name" is its name in nixosConfigurations.
  mkHost = name: folder:
    lib.nixosSystem {
      specialArgs = {inherit inputs;};
      modules =
        modulesIn ../modules/nixos
        ++ modulesIn ../modules/shared
        ++ [
          ../theme
          folder
          {
            nixpkgs.overlays = import ../overlays {inherit inputs;};
            mySystem.shell.flakeHost = name;
          }
        ];
    };

  # The user environment from ../home, plus the settings of this variant.
  mkHome = settings:
    inputs.home-manager.lib.homeManagerConfiguration {
      pkgs = import inputs.nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          # Only used to build vue-language-server, which pins this pnpm version.
          permittedInsecurePackages = ["pnpm-11.27.0"];
        };
      };
      extraSpecialArgs = {inherit inputs;};
      modules =
        modulesIn ../modules/home-manager
        ++ modulesIn ../modules/shared
        ++ [../theme ../home settings];
    };
}
