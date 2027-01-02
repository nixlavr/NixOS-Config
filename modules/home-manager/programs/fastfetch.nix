{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.programs.fastfetch;
in {
  options.myHome.programs.fastfetch.enable = lib.mkEnableOption "fastfetch settings";

  config = lib.mkIf cfg.enable {
    xdg.configFile = {
      "fastfetch/config.jsonc".text =
        builtins.replaceStrings ["@desktopShell@"] [config.myHome.desktop.shellName]
        (builtins.readFile ../../../home/dotfiles/fastfetch/config.jsonc);
      "fastfetch/custom_logo.txt".source = ../../../home/dotfiles/fastfetch/custom_logo.txt;
    };
  };
}
