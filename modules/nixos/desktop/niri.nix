{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.desktop.niri;
in {
  options.mySystem.desktop.niri.enable = lib.mkEnableOption "the Niri compositor";

  config = lib.mkIf cfg.enable {
    programs.niri.enable = true;
  };
}
