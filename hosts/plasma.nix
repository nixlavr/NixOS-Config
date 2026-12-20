{
  pkgs,
  config,
  inputs,
  ...
}: {
  imports = [
    ../modules/default.nix
    ../modules/sddm.nix
    ../modules/syspkgs/default.nix
    ../modules/plasma.nix
    ../modules/syspkgs/games.nix
    ../modules/onec.nix
  ];
  programs.zsh.shellAliases = {
    nw = "sudo nixos-rebuild switch --accept-flake-config --flake $FLAKE#Plasma";
  };
}
