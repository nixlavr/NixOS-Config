{
  config,
  desktopShell,
  lib,
  pkgs,
  ...
}:
let
  flakeDir = "${config.home.homeDirectory}/.system";
  # The Stylix colors; fzf-tab does not read FZF_DEFAULT_OPTS.
  fzfColors = lib.concatStringsSep "," (
    lib.mapAttrsToList (name: color: "${name}:${color}") config.programs.fzf.colors
  );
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
      # Stylix uses base02 here, too dark for the zsh suggestions in some themes.
      # mkAfter puts it below the Stylix include.
      extraConfig = lib.mkAfter "color8 ${config.lib.stylix.colors.withHashtag.base03}";
    };

    # Ctrl+R searches the history, Ctrl+T files, Alt+C folders. Also used by fzf-tab below.
    fzf = {
      enable = true;
      enableZshIntegration = true;
    };

    zsh = {
      enable = true;
      dotDir = config.home.homeDirectory;
      autosuggestion.enable = true;
      # After oh-my-zsh (800), which sets up completion and binds Tab itself.
      # Before fzf (910), which then passes Tab on to fzf-tab.
      initContent = lib.mkOrder 900 ''
        source ${pkgs.zsh-fzf-tab}/share/fzf-tab/fzf-tab.plugin.zsh
        zstyle ':completion:*' menu no
        zstyle ':completion:*:descriptions' format '[%d]'
        zstyle ':completion:*' list-colors ''${(s.:.)LS_COLORS}
        zstyle ':fzf-tab:*' fzf-flags --color=${fzfColors}
        zstyle ':fzf-tab:*' switch-group '<' '>'
        zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
      '';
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
        hw = "nh home switch -b pre-dotfiles -c lavr ${flakeDir}";
        hw-dms = "nh home switch -b pre-dotfiles -c lavr-dms ${flakeDir}";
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
