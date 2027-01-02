# The GRUB theme from ../../../pkgs/grub-theme.nix with the Stylix colors and the
# NixOS logo.
{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.mySystem.boot.stylixTheme;
  colors = config.lib.stylix.colors.withHashtag;

  theme =
    pkgs.runCommand "grub-theme-stylix" {
      nativeBuildInputs = [pkgs.imagemagick pkgs.librsvg];
    } ''
      cp -r --no-preserve=mode ${pkgs.grub-theme} "$out"
      cd "$out"

      magick -size 640x480 "xc:${colors.base00}" png24:background.png
      for part in select_*.png; do
        magick "$part" -fill "${colors.base02}" -colorize 100 "png32:$part"
      done
      # The icons are one color with transparency.
      magick mogrify -fill "${colors.base05}" -colorize 100 -define png:format=png32 icons/*.png
      rsvg-convert --width 100 --height 100 --keep-aspect-ratio \
        ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg |
        magick png:- -background none -gravity center -extent 100x100 png32:logo.png

      substituteInPlace theme.txt \
        --replace-fail '#24273A' '${colors.base00}' \
        --replace-fail 'selected_item_color = "#CAD3F5"' 'selected_item_color = "${colors.base0D}"' \
        --replace-fail '#CAD3F5' '${colors.base05}'
    '';
in {
  options.mySystem.boot.stylixTheme.enable = lib.mkEnableOption "the GRUB theme in the Stylix colors";

  config = lib.mkIf cfg.enable {
    mySystem.theme.enable = true;
    boot.loader.grub = {
      inherit theme;
      # Behind the menu editor and the GRUB console.
      backgroundColor = colors.base00;
      splashImage = "${theme}/background.png";
    };
  };
}
