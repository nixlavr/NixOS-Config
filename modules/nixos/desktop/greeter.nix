# Login screen, themed from the same Stylix theme as the desktop.
{
  pkgs,
  lib,
  config,
  ...
}: let
  cfg = config.mySystem.desktop.greeter;
  user = config.mySystem.user.name;
  inherit (config.stylix) cursor fonts image polarity;
  colors = config.lib.stylix.colors.withHashtag;
  # Recolored the same way as the desktop wallpaper in modules/home-manager/theme/wallpaper.nix.
  wallpaper = pkgs.runCommand "greeter-wallpaper.png" {} ''
    ${lib.getExe pkgs.lutgen} apply --preserve --output "$out" ${image} \
      -- ${lib.escapeShellArgs (map (d: colors."base0${d}") (lib.stringToCharacters "0123456789ABCDEF"))}
  '';
  greeter = config.services.displayManager.noctalia-greeter.package;
  # The greeter has no logo setting; it loads "noctalia.svg" from its assets.
  assets = pkgs.runCommand "greeter-assets" {} ''
    cp -r --no-preserve=mode ${greeter}/share/noctalia-greeter/assets "$out"
    cp ${pkgs.nixos-icons}/share/icons/hicolor/scalable/apps/nix-snowflake.svg "$out/noctalia.svg"
  '';
in {
  options.mySystem.desktop.greeter = {
    enable = lib.mkEnableOption "the Noctalia login screen";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.mySystem.theme.enable;};
  };

  config = lib.mkIf cfg.enable {
    services.displayManager.noctalia-greeter = {
      enable = true;
      cursorTheme = {inherit (cursor) package name;};
      settings = {
        session.default = "Umbriel";
        user.default = user;
        cursor.size = cursor.size;
        keyboard = {
          layout = "us,ru";
          options = "grp:alt_shift_toggle";
          numlock = true;
        };
        # Same monitor setup as home/dotfiles/umbriel/config.toml.
        output = {
          layout = "eDP-1:0,0; DP-1:1920,0";
          scales = "eDP-1:1; DP-1:1";
          refresh_rate = "eDP-1:60; DP-1:120";
        };
        appearance =
          {
            theme_mode = polarity;
            font_family = fonts.sansSerif.name;
            wallpaper = {
              path = "${
                if cfg.stylix.enable
                then wallpaper
                else image
              }";
              fill_mode = "crop";
              # 0.0 (off) to 1.0.
              blur = 0.75;
            };
          }
          // lib.optionalAttrs cfg.stylix.enable {
            # "Synced" is the scheme that uses this palette.
            scheme = "Synced";
            # Same roles as Stylix's own Noctalia target.
            palette = with colors; {
              primary = base0D;
              on_primary = base00;
              secondary = base0E;
              on_secondary = base00;
              tertiary = base0C;
              on_tertiary = base00;
              error = base08;
              on_error = base00;
              surface = base00;
              on_surface = base05;
              surface_variant = base01;
              on_surface_variant = base04;
              outline = base03;
              shadow = base00;
              hover = base0C;
              on_hover = base00;
            };
          };
      };
    };

    # The greeter asks AccountsService for the avatar. The picture has to be outside
    # the home directory, which the greeter user cannot read.
    services.accounts-daemon.enable = true;
    systemd.tmpfiles.settings."10-greeter-avatar"."/var/lib/AccountsService/users/${user}"."f+" = {
      mode = "0600";
      user = "root";
      group = "root";
      argument = "[User]\nIcon=${../../../home/assets/avatar.jpg}\nSystemAccount=false\n";
    };

    # The nixpkgs module does not tell the greeter where NixOS keeps session files.
    # The assets directory carries the NixOS logo.
    services.greetd.settings.default_session.command = lib.concatStringsSep " " [
      (lib.getExe' pkgs.coreutils "env")
      "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share:/run/current-system/sw/share"
      "NOCTALIA_GREETER_ASSETS_DIR=${assets}"
      (lib.getExe' greeter "noctalia-greeter-session")
    ];
  };
}
