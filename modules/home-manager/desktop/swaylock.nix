{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.swaylock;
in {
  options.myHome.desktop.swaylock.enable = lib.mkEnableOption "the swaylock screen locker";

  config = lib.mkIf cfg.enable {
    programs.swaylock = {
      enable = true;
      settings = {
        font = config.stylix.fonts.sansSerif.name;
        font-size = config.stylix.fonts.sizes.popups;
      };
    };
  };
}
