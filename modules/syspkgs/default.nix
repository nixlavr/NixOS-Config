{ pkgs, config, ... }:
{
  imports = [
    ./develop.nix
    ./console-programs.nix
    ./programs.nix
    ./office.nix
  ];
}
