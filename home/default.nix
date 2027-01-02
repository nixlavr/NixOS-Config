{
  config,
  desktopShell,
  inputs,
  lib,
  pkgs,
  ...
}:
let
  useNoctalia = desktopShell == "noctalia";
  fonts = config.stylix.fonts;
  cursor = config.home.pointerCursor;
  stylixColors = config.lib.stylix.colors.withHashtag;
  lutgenColors = map (name: builtins.getAttr name stylixColors) [
    "base00"
    "base01"
    "base02"
    "base03"
    "base04"
    "base05"
    "base06"
    "base07"
    "base08"
    "base09"
    "base0A"
    "base0B"
    "base0C"
    "base0D"
    "base0E"
    "base0F"
  ];
  wallpaper = "${config.home.homeDirectory}/Pictures/wallpapers/wall.png";
  # The shells scale text from a 14 px baseline. A point is 4/3 CSS pixels.
  shellFontScale = fonts.sizes.desktop * 4.0 / (3 * 14);
  niriConfig =
    if useNoctalia then ./dotfiles/niri/noctalia_config.kdl else ./dotfiles/niri/dms_config.kdl;
  noctaliaSettings = builtins.fromTOML (builtins.readFile ./dotfiles/noctalia/config.toml);
  # The plugin's helper needs PyGObject; a full path keeps this Python out of the PATH
  # of apps started from Noctalia.
  phoneConnect =
    let
      python = pkgs.python3.withPackages (ps: [ ps.pygobject3 ]);
    in
    pkgs.runCommand "noctalia-phone-connect" { } ''
      cp -r --no-preserve=mode ${inputs.noctalia-community-plugins}/phone-connect $out
      substituteInPlace $out/messaging-service.luau \
        --replace-fail '"python3"' '"${python}/bin/python3"' \
        --replace-fail 'exec python3' 'exec ${python}/bin/python3'
      substituteInPlace $out/connection-service.luau \
        --replace-fail '"python3"' '"${python}/bin/python3"'
    '';
  noctaliaPlugins = pkgs.linkFarm "noctalia-dotfiles-plugins" {
    battery-power-management = inputs.noctalia-community-plugins + "/battery-power-management";
    phone-connect = phoneConnect;
    printers = inputs.noctalia-community-plugins + "/printers";
    screen_recorder = inputs.noctalia-official-plugins + "/screen_recorder";
    workspace-preview = ./dotfiles/noctalia/plugins/workspace-preview;
  };
  palette = with config.lib.stylix.colors.withHashtag; {
    backdrop = base00;
    unfocused = base01;
    focused = base0D;
    subtle = base02;
    urgent = base08;
    text = base05;
    muted = base04;
    warning = base0A;
  };
  lucioleColors = with config.lib.stylix.colors.withHashtag; {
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
  luciolePalette = {
    colors = lucioleColors;
    dark = lucioleColors;
  };
in
{
  imports = [
    inputs.stylix.homeModules.default
    ./firefox.nix
    ./nvim.nix
    ./telegram.nix
    ./programs.nix
    ./stylix.nix
    ./rofi.nix
    ./window-buttons.nix
    ./vscode.nix
    (if useNoctalia then inputs.noctalia.homeModules.default else inputs.dms.homeModules.default)
  ];

  home = {
    username = "lavr";
    homeDirectory = "/home/lavr";
    stateVersion = "26.05";

    file = {
      "Pictures/brave-bg/brave-catppuccin-macchiato-bg.png".source =
        ./assets/brave-catppuccin-macchiato-bg.png;
      "Pictures/logos" = {
        source = ./assets/logos;
        recursive = true;
      };
    };
  };

  home.activation.recolorStylixWallpaper = lib.hm.dag.entryAfter [ "linkGeneration" ] ''
    wallpaper=${lib.escapeShellArg wallpaper}
    temporary="$wallpaper.tmp.$$.png"
    mkdir -p "$(dirname "$wallpaper")"
    ${lib.getExe pkgs.lutgen} apply --preserve \
      --output "$temporary" \
      ${lib.escapeShellArg (toString config.stylix.image)} \
      -- ${lib.escapeShellArgs lutgenColors}
    mv "$temporary" "$wallpaper"
    rm -f "${config.home.homeDirectory}/Pictures/wallpapers/bloom.jpg"
    ${lib.optionalString useNoctalia ''
      if ${lib.getExe' pkgs.systemd "systemctl"} --user is-active --quiet noctalia.service; then
        ${lib.getExe pkgs.noctalia} msg wallpaper-set "$wallpaper"
      fi
    ''}
  '';

  xdg = {
    enable = true;
    configFile = {
      "drift/config.toml".source = ./dotfiles/drift/config.toml;
      "luciole/colors.toml".source =
        (pkgs.formats.toml { }).generate "luciole-colors.toml" luciolePalette;
      # Base settings; the ones changed in Luciole itself go to settings.toml. Archives
      # open in the default application, Ark (../modules/syspkgs/niri.nix).
      "luciole/config.toml".source = (pkgs.formats.toml { }).generate "luciole-config.toml" {
        browser.browse_archives = false;
      };
      "fastfetch/config.jsonc".text = builtins.replaceStrings [ "@desktopShell@" ] [ desktopShell ] (
        builtins.readFile ./dotfiles/fastfetch/config.jsonc
      );
      "fastfetch/custom_logo.txt".source = ./dotfiles/fastfetch/custom_logo.txt;
      "xfce4/helpers.rc".text = ''
        WebBrowser=firefox
        FileManager=thunar
        TerminalEmulator=kitty
      '';
      "niri/config.kdl".text =
        builtins.replaceStrings (map (name: "@${name}@") (
          builtins.attrNames palette
        )) (builtins.attrValues palette) (builtins.readFile niriConfig)
        + ''

          cursor {
              xcursor-theme ${builtins.toJSON cursor.name}
              xcursor-size ${toString cursor.size}
          }
        ''
        + "\n"
        + builtins.readFile ./dotfiles/niri/blur.kdl
        + "\n"
        + builtins.readFile ./dotfiles/niri/thunar.kdl
        + "\n"
        + builtins.readFile ./dotfiles/niri/binds.kdl;
      "umbriel/config.toml".text =
        builtins.replaceStrings (map (name: "@${name}@") (
          builtins.attrNames palette
        )) (builtins.attrValues palette) (builtins.readFile ./dotfiles/umbriel/config.toml)
        + ''

          [input.cursor]
          theme = ${builtins.toJSON cursor.name}
          size = ${toString cursor.size}
        '';
    }
    // lib.optionalAttrs (!useNoctalia) {
      "dms/firefox.css".source = ./dotfiles/dms/firefox.css;
    };
  };


  # Luciole's Scripts menu: Ark in place of the built-in Compress and Extract.
  xdg.dataFile."luciole/scripts/Ark: сжать".source = pkgs.writeShellScript "ark-compress" ''
    exec ark --add --changetofirstpath --dialog "$@"
  '';
  xdg.dataFile."luciole/scripts/Ark: распаковать сюда".source = pkgs.writeShellScript "ark-extract" ''
    exec ark --batch --autodestination --autosubfolder "$@"
  '';

  programs =
    if useNoctalia then
      {
        noctalia = {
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
          settings = noctaliaSettings // {
            accessibility.font_scale = shellFontScale;
            plugins = noctaliaSettings.plugins // {
              auto_update = "none";
              source = [
                {
                  name = "dotfiles";
                  kind = "path";
                  location = "${noctaliaPlugins}";
                  enabled = true;
                }
              ];
            };
          };
        };
      }
    else
      {
        dank-material-shell = {
          enable = true;
          systemd.enable = true;
          enableDynamicTheming = false;
          managePluginSettings = true;
          plugins.dankBatteryAlerts.src = inputs.dms-plugins + "/DankBatteryAlerts";
          settings = (builtins.fromJSON (builtins.readFile ./dotfiles/dms/settings.json)) // {
            fontScale = shellFontScale;
          };
        };
      };

  systemd.user.services.${if useNoctalia then "noctalia" else "dms"}.Unit = {
    # "|" makes these alternatives instead of requiring both.
    ConditionEnvironment = [
      "|XDG_CURRENT_DESKTOP=niri"
      "|XDG_CURRENT_DESKTOP=umbriel"
    ];
  }
  // lib.optionalAttrs useNoctalia {
    Conflicts = [ "swaync.service" ];
    After = [ "swaync.service" ];
  };
}
