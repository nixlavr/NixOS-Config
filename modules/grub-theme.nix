# The GRUB theme from ../pkgs/grub-theme.nix with the Stylix colors and font and
# the NixOS logo. Needs Stylix, which ./noctalia-greeter.nix imports.
{
  pkgs,
  lib,
  config,
  ...
}: let
  inherit (config.stylix) fonts;
  colors = config.lib.stylix.colors.withHashtag;
  base = import ../pkgs/grub-theme.nix {inherit pkgs;};

  theme =
    pkgs.runCommand "grub-theme-stylix" {
      nativeBuildInputs = [pkgs.fontconfig pkgs.grub2 pkgs.imagemagick pkgs.librsvg];
      FONTCONFIG_FILE = pkgs.makeFontsConf {fontDirectories = [fonts.sansSerif.package];};
    } ''
      cp -r --no-preserve=mode ${base} "$out"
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

      font=$(fc-match --format='%{file}' ${lib.escapeShellArg "${fonts.sansSerif.name}:style=Regular"})
      grub-mkfont --name Stylix --size 18 --output stylix.pf2 "$font"

      substituteInPlace theme.txt \
        --replace-fail '#24273A' '${colors.base00}' \
        --replace-fail 'selected_item_color = "#CAD3F5"' 'selected_item_color = "${colors.base0D}"' \
        --replace-fail '#CAD3F5' '${colors.base05}' \
        --replace-fail 'item_font = "Unifont Regular 16"' 'item_font = "Stylix Regular 18"' \
        --replace-fail 'id = "__timeout__"' 'id = "__timeout__"
        font = "Stylix Regular 18"'
    '';
in {
  boot.loader.grub = {
    theme = lib.mkForce theme;
    # Behind the menu editor and the GRUB console.
    backgroundColor = colors.base00;
    splashImage = "${theme}/background.png";
  };
}
