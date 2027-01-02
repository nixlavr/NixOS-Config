# The Stylix colors in Vesktop, a Discord client. Vesktop itself comes with the system.
{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.programs.vesktop;
in {
  options.myHome.programs.vesktop = {
    enable = lib.mkEnableOption "the Vesktop theme in the Stylix colors";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf (cfg.enable && cfg.stylix.enable) {
    stylix.targets.vesktop.enable = true;

    programs.vesktop = {
      enable = true;
      package = null;
      vencord = {
        # Stylix only adds its theme to the enabled ones; the plugins and the rest stay as
        # set in Vesktop.
        mutableSettings = true;
        themes.stylix = lib.mkAfter (builtins.readFile ../../../home/dotfiles/vesktop/theme.css);
      };
    };
  };
}
