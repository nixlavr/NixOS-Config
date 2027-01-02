# Buttons in the title bars that applications draw themselves (GTK, Electron).
# GNOME's default is only the close button.
{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.theme.windowButtons;
  layout = ":minimize,maximize,close";
in {
  options.myHome.theme.windowButtons.enable = lib.mkEnableOption "all three buttons in the title bars of applications";

  config = lib.mkIf cfg.enable {
    dconf.settings."org/gnome/desktop/wm/preferences".button-layout = layout;
    gtk.gtk3.extraConfig.gtk-decoration-layout = layout;
    gtk.gtk4.extraConfig.gtk-decoration-layout = layout;
  };
}
