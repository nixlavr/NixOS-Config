{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.zsh;
  flakeDir = "${config.home.homeDirectory}/.system";
  # The Stylix colors; fzf-tab does not read FZF_DEFAULT_OPTS.
  fzfColors = lib.concatStringsSep "," (
    lib.mapAttrsToList (name: color: "${name}:${color}") config.programs.fzf.colors
  );
in {
  options.myHome.programs.zsh = {
    enable = lib.mkEnableOption "zsh with oh-my-zsh, fzf and fzf-tab";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.fzf.enable = cfg.stylix.enable;

    programs = {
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
          ${lib.optionalString cfg.stylix.enable "zstyle ':fzf-tab:*' fzf-flags --color=${fzfColors}"}
          zstyle ':fzf-tab:*' switch-group '<' '>'
          zstyle ':fzf-tab:complete:cd:*' fzf-preview 'ls -1 --color=always $realpath'
        '';
        oh-my-zsh = {
          enable = true;
          plugins = ["git"];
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
          zshconfig = "\${EDITOR:-nano} ${flakeDir}/modules/home-manager/programs/zsh.nix";
          niriconf = "\${EDITOR:-nano} ${flakeDir}/home/dotfiles/niri/${config.myHome.desktop.shellName}_config.kdl";
          fpi = "flatpak install flathub";
          fpu = "flatpak update";
          fps = "flatpak search";
          fpl = "flatpak list";
        };
      };
    };
  };
}
