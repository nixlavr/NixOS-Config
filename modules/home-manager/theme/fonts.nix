{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.theme.fonts;
in {
  options.myHome.theme.fonts.enable = lib.mkEnableOption "the Stylix fonts as the default ones";

  config = lib.mkIf cfg.enable {
    fonts.fontconfig.enable = true;
    stylix.targets = {
      font-packages.enable = lib.mkDefault true;
      fontconfig.enable = lib.mkDefault true;
    };
  };
}
