# The same Stylix theme as in Home Manager, for what runs outside the user session.
{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.mySystem.theme;
in {
  imports = [inputs.stylix.nixosModules.stylix];

  options.mySystem.theme.enable = lib.mkEnableOption "the Stylix theme";

  config.stylix = {
    inherit (cfg) enable;
    targets.font-packages.enable = lib.mkDefault true;
  };
}
