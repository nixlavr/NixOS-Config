# App launcher (Mod+D in Umbriel): the layout is in ./dotfiles/rofi/launcher.rasi,
# the colors, font and icons come from Stylix.
{
  config,
  pkgs,
  ...
}: let
  colors = config.lib.stylix.colors.withHashtag;
  inherit (config.stylix) fonts icons;
in {
  programs.rofi = {
    enable = true;
    terminal = "kitty";
    font = "${fonts.sansSerif.name} ${toString (fonts.sizes.popups + 1)}";
    extraConfig = {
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

      ${builtins.readFile ./dotfiles/rofi/launcher.rasi}
    '');
  };
}
