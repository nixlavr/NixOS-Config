{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.theme.gtk;
in {
  options.myHome.theme.gtk.enable = lib.mkEnableOption "the Stylix theme in GTK applications";

  config = lib.mkIf cfg.enable {
    stylix.targets.gtk.enable = lib.mkDefault config.myHome.theme.stylix.enable;
  };
}
