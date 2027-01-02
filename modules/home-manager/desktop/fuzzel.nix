{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.fuzzel;
in {
  options.myHome.desktop.fuzzel.enable = lib.mkEnableOption "the fuzzel launcher";

  config = lib.mkIf cfg.enable {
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
