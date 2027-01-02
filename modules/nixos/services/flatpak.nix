{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.flatpak;
in {
  options.mySystem.flatpak.enable = lib.mkEnableOption "Flatpak";

  config = lib.mkIf cfg.enable {
    services.flatpak.enable = true;
  };
}
