{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.dms;
in {
  imports = [inputs.dms.homeModules.default];

  options.myHome.desktop.dms = {
    enable = lib.mkEnableOption "the Dank Material Shell";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.dank-material-shell.enable = cfg.stylix.enable;

    programs.dank-material-shell = {
      enable = true;
      systemd.enable = true;
      enableDynamicTheming = false;
      managePluginSettings = true;
      plugins.dankBatteryAlerts.src = inputs.dms-plugins + "/DankBatteryAlerts";
      settings =
        (builtins.fromJSON (builtins.readFile ../../../home/dotfiles/dms/settings.json))
        // {
          fontScale = config.myHome.desktop.shellFontScale;
        };
    };
    xdg.configFile."dms/firefox.css".source = ../../../home/dotfiles/dms/firefox.css;

    systemd.user.services.dms.Unit = {
      # "|" makes these alternatives instead of requiring both.
      ConditionEnvironment = [
        "|XDG_CURRENT_DESKTOP=niri"
        "|XDG_CURRENT_DESKTOP=umbriel"
      ];
    };
  };
}
