{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.mySystem.desktop.umbriel;
in {
  imports = [inputs.umbriel.nixosModules.default];

  options.mySystem.desktop.umbriel.enable = lib.mkEnableOption "the Umbriel compositor";

  config = lib.mkIf cfg.enable {
    programs.umbriel.enable = true;
    # For the Noctalia phone-connect plugin; also opens its ports, 1714-1764.
    programs.kdeconnect.enable = true;
  };
}
