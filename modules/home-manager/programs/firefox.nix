{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.firefox;
  # The profile marked Default=1 in ~/.config/mozilla/firefox/profiles.ini.
  profile = "mozilla/firefox/rq3b2xbi.default-1";
  colors = config.lib.stylix.colors.withHashtag;
  font = config.stylix.fonts;

  darkReaderSettings =
    if config.stylix.polarity == "light"
    then {
      mode = 0;
      lightSchemeBackgroundColor = colors.base00;
      lightSchemeTextColor = colors.base05;
    }
    else {
      mode = 1;
      darkSchemeBackgroundColor = colors.base00;
      darkSchemeTextColor = colors.base05;
    };
  # Dark Reader has no settings file: it keeps them as JSON in the extension storage of
  # the profile. Only the colors are changed there, the rest stays as set in Firefox.
  darkReaderColors = pkgs.writeText "dark-reader-colors.sql" ''
    INSERT INTO storage_sync_data (ext_id, data)
    VALUES ('addon@darkreader.org', '${builtins.toJSON {
      schemeVersion = 2;
      theme = darkReaderSettings;
    }}')
    ON CONFLICT (ext_id) DO UPDATE SET
      data = json_patch(coalesce(data, '{}'), '${builtins.toJSON {theme = darkReaderSettings;}}'),
      sync_change_counter = sync_change_counter + 1;
  '';
in {
  options.myHome.programs.firefox = {
    enable = lib.mkEnableOption "the Stylix colors in Firefox";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf (cfg.enable && cfg.stylix.enable) {
    home.activation.colorDarkReader = lib.hm.dag.entryAfter ["writeBoundary"] ''
      storage=${lib.escapeShellArg "${config.xdg.configHome}/${profile}/storage-sync-v2.sqlite"}
      if [ -f "$storage" ]; then
        run ${lib.getExe pkgs.sqlite} -bail -cmd ".timeout 5000" "$storage" ".read ${darkReaderColors}" \
          || warnEcho "The Dark Reader colors were not updated."
      fi
    '';

    xdg.configFile = {
      "${profile}/user.js".text = ''
        user_pref("toolkit.legacyUserProfileCustomizations.stylesheets", true);
        // Ask sites for their light version (1), so that Dark Reader gives the Stylix colors
        // to those with a dark theme of their own too.
        user_pref("layout.css.prefers-color-scheme.content-override", 1);
      '';

      "${profile}/chrome/userChrome.css".text = with colors; ''
        :root {
          --lwt-accent-color: ${base01} !important;
          --lwt-accent-color-inactive: ${base01} !important;
          --lwt-text-color: ${base05} !important;
          --toolbar-background-color: ${base00} !important;
          --toolbar-text-color: ${base05} !important;
          --toolbar-color-scheme: dark !important;
          --toolbarbutton-icon-fill: ${base05} !important;
          --toolbarbutton-background-color-hover: ${base02} !important;
          --chrome-content-separator-color: ${base02} !important;
          --sidebar-background-color: ${base01} !important;
          --sidebar-text-color: ${base05} !important;
          --sidebar-border-color: ${base02} !important;
          --focus-outline-color: ${base0D} !important;
        }

        #navigator-toolbox {
          background-color: ${base01} !important;
          color: ${base05} !important;
        }

        #urlbar {
          --toolbar-field-background-color: ${base01} !important;
          --toolbar-field-background-color-focus: ${base00} !important;
          --toolbar-field-color: ${base05} !important;
          --toolbar-field-color-focus: ${base05} !important;
          --toolbar-field-border-color: ${base02} !important;
          --toolbar-field-border-color-focus: ${base0D} !important;
          --urlbarview-background-color-selected: ${base02} !important;
          --urlbarview-text-color-selected: ${base05} !important;
          --urlbarview-text-color-action: ${base0D} !important;
        }

        .tabbrowser-tab {
          --tab-background-color-selected: ${base02} !important;
          --tab-border-color-selected: ${base0D} !important;
        }

        .tab-label, #urlbar-input, panel, menupopup {
          font-family: "${font.sansSerif.name}", sans-serif !important;
          font-size: ${toString font.sizes.applications}pt !important;
        }

        panel, menupopup {
          --panel-background: ${base00} !important;
          --panel-color: ${base05} !important;
          --panel-border-color: ${base02} !important;
        }
      '';

      "${profile}/chrome/userContent.css".text = with colors; ''
        @-moz-document url("about:newtab"), url("about:home") {
          :root, body {
            color-scheme: dark !important;
            --newtab-background-color: ${base00} !important;
            --newtab-background-color-secondary: ${base01} !important;
            --newtab-background-card: ${base01} !important;
            --newtab-text-primary-color: ${base05} !important;
            --newtab-text-secondary-text: ${base04} !important;
            --newtab-primary-action-background: ${base0D} !important;
            background-color: ${base00} !important;
            color: ${base05} !important;
          }
        }
      '';
    };
  };
}
