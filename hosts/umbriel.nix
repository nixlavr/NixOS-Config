{lib, ...}: {
  imports = [
    ../modules/default.nix
    ../modules/syspkgs/default.nix
    ../modules/syspkgs/niri.nix
    ../modules/umbriel.nix
    ../modules/onec.nix
  ];
  programs.zsh = {
    autosuggestions.enable = lib.mkForce false;
    ohMyZsh.enable = lib.mkForce false;
    shellAliases.nw = "nh os switch --accept-flake-config -H umbriel $FLAKE";
  };
}
