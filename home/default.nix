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
  # The shells scale text from a 14 px baseline. A point is 4/3 CSS pixels.
  shellFontScale = fonts.sizes.desktop * 4.0 / (3 * 14);
  niriConfig =
    if useNoctalia then ./dotfiles/niri/noctalia_config.kdl else ./dotfiles/niri/dms_config.kdl;
  noctaliaSettings = builtins.fromTOML (builtins.readFile ./dotfiles/noctalia/config.toml);
  noctaliaPlugins = pkgs.linkFarm "noctalia-dotfiles-plugins" {
    printers = inputs.noctalia-community-plugins + "/printers";
    screen_recorder = inputs.noctalia-official-plugins + "/screen_recorder";
  };
  palette = with config.lib.stylix.colors.withHashtag; {
    backdrop = base00;
    unfocused = base01;
    focused = base0D;
    subtle = base02;
    urgent = base08;
  };
  idleStart = pkgs.writeShellScript "drift-idle" ''
    if ! ${lib.getExe' pkgs.procps "pgrep"} -u "$UID" -x drift >/dev/null; then
      exec ${lib.getExe pkgs.kitty} --class drift-screensaver --start-as=fullscreen \
        ${lib.getExe pkgs.drift}
    fi
  '';
in
{
  imports = [
    inputs.stylix.homeModules.default
    ./programs.nix
    ./stylix.nix
    (if useNoctalia then inputs.noctalia.homeModules.default else inputs.dms.homeModules.default)
  ];

  home = {
    username = "lavr";
    homeDirectory = "/home/lavr";
    stateVersion = "26.05";

    file = {
      "Pictures/wallpapers/bloom.jpg".source = ./assets/bloom.jpg;
      "Pictures/brave-bg/brave-catppuccin-macchiato-bg.png".source =
        ./assets/brave-catppuccin-macchiato-bg.png;
      "Pictures/logos" = {
        source = ./assets/logos;
        recursive = true;
      };
    };
  };

  xdg = {
    enable = true;
    configFile = {
      "drift/config.toml".source = ./dotfiles/drift/config.toml;
      "fastfetch/config.jsonc".text = builtins.replaceStrings [ "@desktopShell@" ] [ desktopShell ] (
        builtins.readFile ./dotfiles/fastfetch/config.jsonc
      );
      "fastfetch/custom_logo.txt".source = ./dotfiles/fastfetch/custom_logo.txt;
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
    }
    // lib.optionalAttrs (!useNoctalia) {
      "dms/firefox.css".source = ./dotfiles/dms/firefox.css;
    };
  };

  services.swayidle = {
    enable = true;
    timeouts = [
      {
        timeout = 120;
        command = toString idleStart;
        resumeCommand = "${lib.getExe' pkgs.procps "pkill"} -u ${config.home.username} -x drift || true";
      }
    ];
  };

  systemd.user.services.swayidle.Unit.ConditionEnvironment = lib.mkForce [
    "WAYLAND_DISPLAY"
    "XDG_CURRENT_DESKTOP=niri"
  ];

  programs =
    if useNoctalia then
      {
        noctalia = {
          enable = true;
          package = pkgs.noctalia;
          systemd.enable = true;
          extraPackages = [
            pkgs.cups
            pkgs.gpu-screen-recorder
            pkgs.system-config-printer
            pkgs.xdg-utils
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

  systemd.user.services.${if useNoctalia then "noctalia" else "dms"}.Unit.ConditionEnvironment =
    "XDG_CURRENT_DESKTOP=niri";
}
