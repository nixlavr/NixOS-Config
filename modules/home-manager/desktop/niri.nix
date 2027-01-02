{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.niri;
  inherit (config.stylix) cursor;
  dotfiles = ../../../home/dotfiles/niri;
in {
  options.myHome.desktop.niri = {
    enable = lib.mkEnableOption "settings of the Niri compositor";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."niri/config.kdl".text =
      config.lib.dotfiles.fillColors cfg.stylix.enable (dotfiles + "/${config.myHome.desktop.shellName}_config.kdl")
      + ''

        cursor {
            xcursor-theme ${builtins.toJSON cursor.name}
            xcursor-size ${toString cursor.size}
        }
      ''
      + "\n"
      + builtins.readFile (dotfiles + "/blur.kdl")
      + "\n"
      + builtins.readFile (dotfiles + "/thunar.kdl")
      + "\n"
      + builtins.readFile (dotfiles + "/binds.kdl");
  };
}
