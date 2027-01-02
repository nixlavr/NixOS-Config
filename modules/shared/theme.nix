# The theme options that the system and Home Manager share. The choices are in ../../theme.
# Stylix reads everything here even where it is off, so other modules can use its colors,
# fonts and icons. mySystem.theme and myHome.theme decide whether it themes anything.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myTheme;
  ownScheme = ../../theme/schemes + "/${cfg.scheme}.yaml";
  iconThemes = import ../../theme/icons.nix {inherit pkgs;};
in {
  options.myTheme = {
    scheme = lib.mkOption {
      type = lib.types.str;
      example = "nord";
      description = "Color scheme: a file name from theme/schemes or, if it is not there, from the base16-schemes package, without .yaml.";
    };
    icons = lib.mkOption {
      type = lib.types.enum (lib.attrNames iconThemes);
      description = "Icon theme, one of those in theme/icons.nix.";
    };
  };

  config.stylix = {
    autoEnable = false;
    base16Scheme =
      if lib.pathExists ownScheme
      then ownScheme
      else "${pkgs.base16-schemes}/share/themes/${cfg.scheme}.yaml";
    icons = {enable = true;} // iconThemes.${cfg.icons};
  };
}
