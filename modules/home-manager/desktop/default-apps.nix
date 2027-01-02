{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.defaultApps;
in {
  options.myHome.desktop.defaultApps.enable = lib.mkEnableOption "default applications for Xfce programs";

  config = lib.mkIf cfg.enable {
    xdg.configFile."xfce4/helpers.rc".text = ''
      WebBrowser=firefox
      FileManager=thunar
      TerminalEmulator=kitty
    '';
  };
}
