{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.shell;
in {
  options.mySystem.shell = {
    enable = lib.mkEnableOption "zsh and the nw and hw aliases";
    flakeHost = lib.mkOption {
      type = lib.types.str;
      description = "The nixosConfigurations name that nw switches to. Set by lib.mkHost.";
    };
    ohMyZsh.enable = lib.mkEnableOption "oh-my-zsh and suggestions for the whole system, where Home Manager does not set them up";
  };

  config = lib.mkIf cfg.enable {
    environment.sessionVariables.FLAKE = "/home/${config.mySystem.user.name}/.system";
    programs.zsh = {
      enable = true;
      autosuggestions.enable = cfg.ohMyZsh.enable;
      ohMyZsh = {
        inherit (cfg.ohMyZsh) enable;
        plugins = ["git"];
        theme = "awesomepanda";
      };
      shellAliases = {
        nw = "nh os switch --accept-flake-config -H ${cfg.flakeHost} $FLAKE";
        hw = "nh home switch -b pre-dotfiles -c ${config.mySystem.user.name} $FLAKE";
      };
    };
  };
}
