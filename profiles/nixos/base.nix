# What every host needs. mkDefault lets a host turn off any of it with "= false".
{lib, ...}: let
  on.enable = lib.mkDefault true;
in {
  mySystem = {
    boot = on;
    network = on;
    nix = on;
    locale = on;
    user = on;
    shell = on;
    fonts = on;
    sound = on;
    flatpak = on;
    packages.console = on;
  };
}
