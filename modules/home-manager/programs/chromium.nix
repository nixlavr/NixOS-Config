# Chromium with a theme of its own. The one Stylix has gives Chromium only the background
# color and leaves the other shades to it, so they do not match the palette.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.chromium;
  inherit (config.lib.stylix) colors;

  # Chromium wants [red green blue].
  rgb = name: map (channel: lib.toInt colors."${name}-rgb-${channel}") ["r" "g" "b"];

  theme = pkgs.writeTextDir "manifest.json" (builtins.toJSON {
    manifest_version = 3;
    name = "Stylix ${colors.scheme-name}";
    version = "1.0";
    theme.colors = lib.mapAttrs (_: rgb) {
      # Behind the tabs.
      frame = "base01";
      frame_inactive = "base01";
      frame_incognito = "base01";
      frame_incognito_inactive = "base01";
      background_tab = "base01";
      background_tab_inactive = "base01";
      tab_background_text = "base04";
      tab_background_text_inactive = "base04";

      # The open tab and the toolbar under it.
      toolbar = "base00";
      toolbar_text = "base05";
      toolbar_button_icon = "base05";
      tab_text = "base06";
      bookmark_text = "base05";
      omnibox_background = "base01";
      omnibox_text = "base05";

      # The new tab page.
      ntp_background = "base00";
      ntp_text = "base05";
      ntp_link = "base0D";
    };
  });
in {
  options.myHome.programs.chromium = {
    enable = lib.mkEnableOption "the Chromium browser";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    programs.chromium = {
      enable = true;
      commandLineArgs = lib.optional cfg.stylix.enable "--load-extension=${theme}";
    };
  };
}
