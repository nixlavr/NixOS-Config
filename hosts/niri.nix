{
  pkgs,
  config,
  inputs,
  ...
}: {
  imports = [
    ../modules/default.nix
    ../modules/syspkgs/default.nix
    ../modules/syspkgs/niri.nix
    ../modules/niri.nix
    ../modules/onec.nix
  ];
  programs.zsh.shellAliases = {
    nw = "nh os switch $FLAKE -H Plasma";
  };
}
