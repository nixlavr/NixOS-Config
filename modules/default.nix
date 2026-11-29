{
  pkgs,
  config,
  inputs,
  ...
}:
{
  imports = [
    ../modules/boot.nix
    ../modules/network.nix
    ../modules/nix.nix
    ../modules/sound.nix
    ../modules/user.nix
    ../modules/order.nix
    ../modules/shell.nix
    ../modules/env.nix
    ../modules/fonts.nix
#    ../modules/virtal.nix
  ];
}
