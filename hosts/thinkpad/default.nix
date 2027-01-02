# The laptop itself, a ThinkPad E14 Gen 5. All the hosts next to it are this machine with
# a different desktop.
{
  imports = [
    ./hardware-configuration.nix
    ../../profiles/nixos/base.nix
    ../../profiles/nixos/workstation.nix
  ];

  # The NixOS release whose defaults for stored data this system uses. Not the installed
  # version: leave it as it is when updating.
  system.stateVersion = "27.05";
}
