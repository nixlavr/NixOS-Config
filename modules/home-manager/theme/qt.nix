# Qt apps in the Breeze style with the Stylix colors. Stylix's own Qt target only
# supports Kvantum, so it stays off in ./stylix.nix.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.theme.qt;
  inherit (config.stylix) fonts icons;
  inherit (config.lib.stylix) colors;
  hex = colors.withHashtag;

  # Palette for every Qt app. The order is that of QPalette::ColorRole.
  palette = {
    text,
    accent,
    accentText,
  }: [
    text # WindowText
    hex.base01 # Button
    hex.base03 # Light
    hex.base02 # Midlight
    hex.base00 # Dark
    hex.base02 # Mid
    text # Text
    hex.base07 # BrightText
    text # ButtonText
    hex.base00 # Base
    hex.base00 # Window
    hex.base00 # Shadow
    accent # Highlight
    accentText # HighlightedText
    hex.base0D # Link
    hex.base0E # LinkVisited
    hex.base01 # AlternateBase
    hex.base00 # NoRole
    hex.base01 # ToolTipBase
    hex.base05 # ToolTipText
    hex.base04 # PlaceholderText
    hex.base0D # Accent, Qt 6 only
  ];
  normal = palette {
    text = hex.base05;
    accent = hex.base0D;
    accentText = hex.base00;
  };
  disabled = palette {
    text = hex.base03;
    accent = hex.base02;
    accentText = hex.base04;
  };
  qtctColors = count: let
    line = list: lib.concatStringsSep ", " (lib.take count list);
  in
    pkgs.writeText "qtct-stylix-colors.conf" ''
      [ColorScheme]
      active_colors=${line normal}
      inactive_colors=${line normal}
      disabled_colors=${line disabled}
    '';

  qtctSettings = count: {
    Appearance = {
      style = "Breeze";
      custom_palette = true;
      color_scheme_path = "${qtctColors count}";
      icon_theme = icons.dark;
      standard_dialogs = "default";
    };
    Fonts = {
      fixed = ''"${fonts.monospace.name},${toString fonts.sizes.applications}"'';
      general = ''"${fonts.sansSerif.name},${toString fonts.sizes.applications}"'';
    };
  };

  # Color scheme for KDE apps, and for what Breeze itself reads: focus and hover.
  rgb = name: lib.concatMapStringsSep "," (c: colors."${name}-rgb-${c}") ["r" "g" "b"];
  colorSet = background: alternate: {
    BackgroundNormal = rgb background;
    BackgroundAlternate = rgb alternate;
    DecorationFocus = rgb "base0D";
    DecorationHover = rgb "base0D";
    ForegroundNormal = rgb "base05";
    ForegroundActive = rgb "base0D";
    ForegroundInactive = rgb "base04";
    ForegroundLink = rgb "base0D";
    ForegroundVisited = rgb "base0E";
    ForegroundNegative = rgb "base08";
    ForegroundNeutral = rgb "base0A";
    ForegroundPositive = rgb "base0B";
  };
  colorScheme = {
    General = {
      ColorScheme = "Stylix";
      Name = "Stylix";
    };
    "Colors:Window" = colorSet "base00" "base01";
    "Colors:View" = colorSet "base00" "base01";
    "Colors:Button" = colorSet "base01" "base02";
    "Colors:Header" = colorSet "base01" "base00";
    "Colors:Tooltip" = colorSet "base01" "base00";
    "Colors:Complementary" = colorSet "base01" "base00";
    "Colors:Selection" =
      colorSet "base0D" "base0D"
      // lib.genAttrs [
        "ForegroundNormal"
        "ForegroundActive"
        "ForegroundInactive"
        "ForegroundLink"
        "ForegroundVisited"
      ] (_: rgb "base00");
    WM = {
      activeBackground = rgb "base01";
      activeForeground = rgb "base05";
      inactiveBackground = rgb "base00";
      inactiveForeground = rgb "base04";
    };
  };
  toINI = lib.generators.toINI {};
in {
  options.myHome.theme.qt.enable = lib.mkEnableOption "Qt applications in Breeze with the Stylix colors";

  config = lib.mkIf (cfg.enable && config.myHome.theme.stylix.enable) {
    qt = {
      enable = true;
      platformTheme.name = "qtct";
      style.name = "breeze";
      qt5ctSettings = qtctSettings 21;
      qt6ctSettings = qtctSettings 22;
    };

    xdg.dataFile."color-schemes/Stylix.colors".text = toINI colorScheme;
    xdg.configFile."kdeglobals".text = toINI (colorScheme
      // {
        Icons.Theme = icons.dark;
        KDE.widgetStyle = "Breeze";
        UiSettings.ColorScheme = "Stylix";
      });
  };
}
