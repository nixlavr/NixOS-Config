# Buttons in the title bars that applications draw themselves (GTK, Electron).
# GNOME's default is only the close button.
let
  layout = ":minimize,maximize,close";
in {
  dconf.settings."org/gnome/desktop/wm/preferences".button-layout = layout;
  gtk.gtk3.extraConfig.gtk-decoration-layout = layout;
  gtk.gtk4.extraConfig.gtk-decoration-layout = layout;
}
