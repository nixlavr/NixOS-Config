{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.desktop.plasma;
in {
  options.mySystem.desktop.plasma.enable = lib.mkEnableOption "KDE Plasma 6";

  config = lib.mkIf cfg.enable {
    services = {
      gvfs.enable = true;
      udisks2.enable = true;
      desktopManager.plasma6.enable = true;
    };
    environment.plasma6.excludePackages = with pkgs.kdePackages; [
      elisa
      kwalletmanager
      kwallet
      konsole
      khelpcenter
    ];
  };
}
