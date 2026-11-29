{
  config,
  desktopShell,
  lib,
  pkgs,
  ...
}:
let
  flakeDir = "${config.home.homeDirectory}/NixOS-Config";
in
{
  home.packages = with pkgs; [
    brightnessctl
    drift
    orca
    playerctl
  ];

  programs = {
    home-manager.enable = true;
    git = {
      enable = true;
      settings.user = {
        name = "nixlavr";
        email = "diegojonas299@gmail.com";
      };
    };
    fuzzel = {
      enable = true;
      settings.main = {
        font = lib.mkForce "${config.stylix.fonts.sansSerif.name}:size=12";
        width = 38;
        line-height = 22;
      };
    };
    swaylock = {
      enable = true;
      settings = {
        font = config.stylix.fonts.sansSerif.name;
        font-size = config.stylix.fonts.sizes.popups;
      };
    };

    kitty = {
      enable = true;
      font = {
        package = lib.mkForce pkgs.jetbrains-mono;
        name = lib.mkForce "JetBrains Mono";
      };
      settings = {
        modify_font = "cell_height 120%";
        window_padding_width = 8;
        cursor_blink_interval = 0;
        cursor_trail = 1;
        cursor_trail_decay = "0.1 0.2";
        cursor_trail_start_threshold = 5;
        confirm_os_window_close = 0;
      };
    };

    zsh = {
      enable = true;
      dotDir = config.home.homeDirectory;
      autosuggestion.enable = true;
      oh-my-zsh = {
        enable = true;
        plugins = [ "git" ];
        theme = "awesomepanda";
      };
      history = {
        path = "${config.home.homeDirectory}/.zsh_history";
        size = 5000;
        save = 5000;
        append = true;
        share = true;
        expireDuplicatesFirst = true;
        ignoreAllDups = true;
        ignoreDups = true;
        findNoDups = true;
        saveNoDups = true;
      };
      shellAliases = {
        cls = "clear";
        hw = "home-manager switch -b pre-dotfiles --flake ${flakeDir}#lavr";
        hw-dms = "home-manager switch -b pre-dotfiles --flake ${flakeDir}#lavr-dms";
        nw = "nh os switch ${flakeDir} -H Niri";
        zshconfig = "\${EDITOR:-nano} ${flakeDir}/home/programs.nix";
        niriconf = "\${EDITOR:-nano} ${flakeDir}/home/dotfiles/niri/${desktopShell}_config.kdl";
        fpi = "flatpak install flathub";
        fpu = "flatpak update";
        fps = "flatpak search";
        fpl = "flatpak list";
      };
    };
  };
}
