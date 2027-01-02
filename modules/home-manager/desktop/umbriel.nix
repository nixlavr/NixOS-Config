{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.desktop.umbriel;
  inherit (config.stylix) cursor;
in {
  options.myHome.desktop.umbriel = {
    enable = lib.mkEnableOption "settings of the Umbriel compositor";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile."umbriel/config.toml".text =
      config.lib.dotfiles.fillColors cfg.stylix.enable ../../../home/dotfiles/umbriel/config.toml
      + ''

        [input.cursor]
        theme = ${builtins.toJSON cursor.name}
        size = ${toString cursor.size}
      '';
  };
}
