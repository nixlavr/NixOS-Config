{ pkgs, config, ... }:
{
  programs.zsh.enable = true;
  programs.zsh.enableAutosuggestions = true;
  programs.zsh = {
    oh-my-zsh = {
      enable = true;
      plugins = [ "git" ];
      theme = "awesomepanda";
    };
    shellAliases = {
      hw = "home-manager switch --flake $FLAKE#lavr";
    };
  };

}
