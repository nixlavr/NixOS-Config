{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.umbriel;
  inherit (config.stylix) cursor;
in {
  options.myHome.desktop.umbriel.enable = lib.mkEnableOption "settings of the Umbriel compositor";

  config = lib.mkIf cfg.enable {
    xdg.configFile."umbriel/config.toml".text =
      config.lib.dotfiles.fillColors ../../../home/dotfiles/umbriel/config.toml
      + ''

        [input.cursor]
        theme = ${builtins.toJSON cursor.name}
        size = ${toString cursor.size}
      '';
  };
}
