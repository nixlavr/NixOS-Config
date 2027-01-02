{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.swaylock;
in {
  options.myHome.desktop.swaylock = {
    enable = lib.mkEnableOption "the swaylock screen locker";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.swaylock.enable = cfg.stylix.enable;

    programs.swaylock = {
      enable = true;
      settings = {
        font = config.stylix.fonts.sansSerif.name;
        font-size = config.stylix.fonts.sizes.popups;
      };
    };
  };
}
