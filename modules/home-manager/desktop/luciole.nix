{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.desktop.luciole;
  colors = with config.lib.stylix.colors.withHashtag; {
    primary = base0D;
    on_primary = base00;
    primary_container = base02;
    on_primary_container = base0D;
    secondary = base0E;
    on_secondary = base00;
    secondary_container = base02;
    on_secondary_container = base0E;
    tertiary = base0C;
    on_tertiary = base00;
    tertiary_container = base02;
    on_tertiary_container = base0C;
    error = base08;
    on_error = base00;
    error_container = base02;
    on_error_container = base08;
    surface = base00;
    surface_container_low = base01;
    surface_container = base02;
    surface_container_high = base02;
    surface_container_highest = base03;
    on_surface = base05;
    on_surface_variant = base04;
    outline_variant = base03;
    hover = base0D;
    on_hover = base00;
    shadow = base00;
    scrim = base00;
  };
in {
  options.myHome.desktop.luciole = {
    enable = lib.mkEnableOption "settings of the Luciole file manager";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "luciole/colors.toml" = lib.mkIf cfg.stylix.enable {
        source = (pkgs.formats.toml {}).generate "luciole-colors.toml" {
          inherit colors;
          dark = colors;
        };
      };
      # Base settings; the ones changed in Luciole itself go to settings.toml. Archives
      # open in the default application, Ark (modules/nixos/desktop/wayland.nix).
      "luciole/config.toml".source = (pkgs.formats.toml {}).generate "luciole-config.toml" {
        browser.browse_archives = false;
      };
    };

    # Luciole's Scripts menu: Ark in place of the built-in Compress and Extract.
    xdg.dataFile."luciole/scripts/Ark: сжать".source = pkgs.writeShellScript "ark-compress" ''
      exec ark --add --changetofirstpath --dialog "$@"
    '';
    xdg.dataFile."luciole/scripts/Ark: распаковать сюда".source = pkgs.writeShellScript "ark-extract" ''
      exec ark --batch --autodestination --autosubfolder "$@"
    '';
  };
}
