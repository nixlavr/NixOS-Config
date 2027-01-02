{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.fonts;
in {
  options.mySystem.fonts.enable = lib.mkEnableOption "the system fonts";

  config = lib.mkIf cfg.enable {
    fonts.packages = with pkgs; [
      font-awesome
      roboto
      intel-one-mono
      corefonts
      ubuntu-sans
      nerd-fonts.jetbrains-mono
    ];
  };
}
