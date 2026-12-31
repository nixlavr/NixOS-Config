{ pkgs, config, ... }:
{
  programs.zsh.enable = true;
  programs.zsh.autosuggestions.enable = true;
  programs.zsh = {
    ohMyZsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "awesomepanda";
    };
    shellAliases = {
      hw = "nh home switch -b pre-dotfiles -c lavr $FLAKE";
    };
  };

}
