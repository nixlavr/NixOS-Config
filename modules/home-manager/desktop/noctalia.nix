{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.desktop.noctalia;
  baseSettings = builtins.fromTOML (builtins.readFile ../../../home/dotfiles/noctalia/config.toml);
  # The plugin's helper needs PyGObject; a full path keeps this Python out of the PATH
  # of apps started from Noctalia.
  phoneConnect = let
    python = pkgs.python3.withPackages (ps: [ps.pygobject3]);
  in
    pkgs.runCommand "noctalia-phone-connect" {} ''
      cp -r --no-preserve=mode ${inputs.noctalia-community-plugins}/phone-connect $out
      substituteInPlace $out/messaging-service.luau \
        --replace-fail '"python3"' '"${python}/bin/python3"' \
        --replace-fail 'exec python3' 'exec ${python}/bin/python3'
      substituteInPlace $out/connection-service.luau \
        --replace-fail '"python3"' '"${python}/bin/python3"'
    '';
  plugins = pkgs.linkFarm "noctalia-dotfiles-plugins" {
    battery-power-management = inputs.noctalia-community-plugins + "/battery-power-management";
    phone-connect = phoneConnect;
    printers = inputs.noctalia-community-plugins + "/printers";
    screen_recorder = inputs.noctalia-official-plugins + "/screen_recorder";
    workspace-preview = ../../../home/dotfiles/noctalia/plugins/workspace-preview;
  };
in {
  imports = [inputs.noctalia.homeModules.default];

  options.myHome.desktop.noctalia = {
    enable = lib.mkEnableOption "the Noctalia shell";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.noctalia.enable = cfg.stylix.enable;

    programs.noctalia = {
      enable = true;
      package = pkgs.noctalia;
      systemd.enable = true;
      extraPackages = [
        pkgs.cups
        pkgs.glib # gdbus
        pkgs.gpu-screen-recorder
        pkgs.grim
        pkgs.kdePackages.kdeconnect-kde
        pkgs.power-profiles-daemon
        pkgs.system-config-printer
        pkgs.upower
        pkgs.xdg-utils
        pkgs.zenity
      ];
      settings =
        baseSettings
        // {
          # Matches the Stylix desktop font size: Noctalia scales text from a 14 px
          # baseline, and a point is 4/3 CSS pixels.
          accessibility.font_scale = config.stylix.fonts.sizes.desktop * 4.0 / (3 * 14);
          plugins =
            baseSettings.plugins
            // {
              auto_update = "none";
              source = [
                {
                  name = "dotfiles";
                  kind = "path";
                  location = "${plugins}";
                  enabled = true;
                }
              ];
            };
        };
    };

    systemd.user.services.noctalia.Unit = {
      # "|" makes these alternatives instead of requiring both.
      ConditionEnvironment = [
        "|XDG_CURRENT_DESKTOP=niri"
        "|XDG_CURRENT_DESKTOP=umbriel"
      ];
      Conflicts = ["swaync.service"];
      After = ["swaync.service"];
    };
  };
}
