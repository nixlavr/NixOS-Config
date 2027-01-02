# Applications, development, games and 1C.
{lib, ...}: let
  on.enable = lib.mkDefault true;
in {
  mySystem = {
    packages = {
      apps = on;
      firefox = on;
      develop = on;
      office = on;
      games = on;
    };
    virtualization = {
      docker = on;
      qemu = on;
    };
    onec = on;
  };
}
