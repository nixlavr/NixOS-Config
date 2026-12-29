# Login screen, themed from the same Stylix theme as the desktop.
{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: let
  inherit (config.stylix) cursor fonts image polarity;
  colors = config.lib.stylix.colors.withHashtag;
  # Recolored the same way as the desktop wallpaper in home/default.nix.
  wallpaper = pkgs.runCommand "greeter-wallpaper.png" {} ''
    ${lib.getExe pkgs.lutgen} apply --preserve --output "$out" ${image} \
      -- ${lib.escapeShellArgs (map (d: colors."base0${d}") (lib.stringToCharacters "0123456789ABCDEF"))}
  '';
in {
  imports = [
    inputs.stylix.nixosModules.stylix
    ../home/stylix-theme.nix
  ];

  stylix.targets.font-packages.enable = true;

  services.displayManager.noctalia-greeter = {
    enable = true;
    cursorTheme = {inherit (cursor) package name;};
    settings = {
      session.default = "Umbriel";
      user.default = "lavr";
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
      appearance = {
        # "Synced" is the scheme that uses the palette below.
        scheme = "Synced";
        theme_mode = polarity;
        font_family = fonts.sansSerif.name;
        wallpaper = {
          path = "${wallpaper}";
          fill_mode = "crop";
        };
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

  # The nixpkgs module does not tell the greeter where NixOS keeps session files.
  services.greetd.settings.default_session.command = lib.concatStringsSep " " [
    (lib.getExe' pkgs.coreutils "env")
    "XDG_DATA_DIRS=${config.services.displayManager.sessionData.desktops}/share:/run/current-system/sw/share"
    (lib.getExe' config.services.displayManager.noctalia-greeter.package "noctalia-greeter-session")
  ];
}
