{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.desktopTools;
in {
  options.myHome.programs.desktopTools.enable = lib.mkEnableOption "small tools the desktop uses";

  config = lib.mkIf cfg.enable {
    home.packages = with pkgs; [
      brightnessctl
      drift
      orca
      playerctl
    ];
    xdg.configFile."drift/config.toml".source = ../../../home/dotfiles/drift/config.toml;
  };
}
