{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.theme.wallpaper;
  stylixColors = config.lib.stylix.colors.withHashtag;
  lutgenColors = map (digit: stylixColors."base0${digit}") (lib.stringToCharacters "0123456789ABCDEF");
  wallpaper = "${config.home.homeDirectory}/Pictures/wallpapers/wall.png";
in {
  options.myHome.theme.wallpaper.enable = lib.mkEnableOption "the wallpaper in the Stylix colors";

  config = lib.mkIf cfg.enable {
    home.activation.recolorStylixWallpaper = lib.hm.dag.entryAfter ["linkGeneration"] ''
      wallpaper=${lib.escapeShellArg wallpaper}
      temporary="$wallpaper.tmp.$$.png"
      mkdir -p "$(dirname "$wallpaper")"
      ${lib.getExe pkgs.lutgen} apply --preserve \
        --output "$temporary" \
        ${lib.escapeShellArg (toString config.stylix.image)} \
        -- ${lib.escapeShellArgs lutgenColors}
      mv "$temporary" "$wallpaper"
      rm -f "${config.home.homeDirectory}/Pictures/wallpapers/bloom.jpg"
      ${lib.optionalString config.myHome.desktop.noctalia.enable ''
        if ${lib.getExe' pkgs.systemd "systemctl"} --user is-active --quiet noctalia.service; then
          ${lib.getExe pkgs.noctalia} msg wallpaper-set "$wallpaper"
        fi
      ''}
    '';
  };
}
