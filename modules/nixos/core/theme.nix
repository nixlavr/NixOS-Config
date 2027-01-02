# The same Stylix theme as in Home Manager, for what runs outside the user session.
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.theme;
in {
  imports = [inputs.stylix.nixosModules.stylix];

  options.mySystem.theme.enable = lib.mkEnableOption "the Stylix theme";

  config = lib.mkIf cfg.enable {
    stylix = import ../../../theme {inherit pkgs;} // {targets.font-packages.enable = true;};
  };
}
