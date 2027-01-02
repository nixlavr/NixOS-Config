# App launcher (Mod+D in Umbriel): the layout is in home/dotfiles/rofi/launcher.rasi,
# the colors, font and icons come from Stylix.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.desktop.rofi;
  colors =
    if cfg.stylix.enable
    then config.lib.stylix.colors.withHashtag
    else {
      base00 = "#1e1e1e";
      base02 = "#333333";
      base05 = "#d4d4d4";
      base0D = "#6a9fd6";
    };
  inherit (config.stylix) fonts icons;
in {
  options.myHome.desktop.rofi = {
    enable = lib.mkEnableOption "the rofi launcher";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    programs.rofi = {
      enable = true;
      settings = {
        terminal = "kitty";
        font = "${fonts.sansSerif.name} ${toString (fonts.sizes.popups + 1)}";
        modes = "drun";
        show-icons = true;
        icon-theme = icons.dark;
        display-drun = builtins.fromJSON ''"\uf002"''; # magnifier, from the Nerd Font
        drun-display-format = "{name}";
      };
      theme = toString (pkgs.writeText "launcher.rasi" ''
        * {
            bg: ${colors.base00};
            se: ${colors.base02};
            fg: ${colors.base05};
            ac: ${colors.base0D};
            on-ac: ${colors.base00};
            icon-font: "JetBrainsMono Nerd Font Propo 12";
        }

        ${builtins.readFile ../../../home/dotfiles/rofi/launcher.rasi}
      '');
    };
  };
}
