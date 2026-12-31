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
    nw = "nh os switch --accept-flake-config -H Plasma $FLAKE";
  };
}
