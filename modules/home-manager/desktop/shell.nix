# What the modules of both desktop shells, ./noctalia.nix and ./dms.nix, have in common.
{
  config,
  lib,
  ...
}: let
  inherit (config.myHome) desktop;
in {
  options.myHome.desktop = {
    shellName = lib.mkOption {
      type = lib.types.str;
      readOnly = true;
      default =
        if desktop.dms.enable
        then "dms"
        else "noctalia";
      description = "The enabled shell, as it is called in the file names under home/dotfiles.";
    };
    shellFontScale = lib.mkOption {
      type = lib.types.float;
      readOnly = true;
      # The shells scale text from a 14 px baseline. A point is 4/3 CSS pixels.
      default = config.stylix.fonts.sizes.desktop * 4.0 / (3 * 14);
      description = "Font scale for the shell that matches the Stylix desktop font size.";
    };
  };

  config.assertions = [
    {
      assertion = !(desktop.noctalia.enable && desktop.dms.enable);
      message = "Enable only one of myHome.desktop.noctalia and myHome.desktop.dms.";
    }
  ];
}
