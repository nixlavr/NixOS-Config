{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.fuzzel;
in {
  options.myHome.desktop.fuzzel = {
    enable = lib.mkEnableOption "the fuzzel launcher";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.fuzzel.enable = cfg.stylix.enable;

    programs.fuzzel = {
      enable = true;
      settings.main = {
        font = lib.mkForce "${config.stylix.fonts.sansSerif.name}:size=12";
        width = 38;
        line-height = 22;
      };
    };
  };
}
