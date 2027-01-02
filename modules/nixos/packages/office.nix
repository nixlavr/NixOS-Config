{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.office;
in {
  options.mySystem.packages.office.enable = lib.mkEnableOption "office applications";

  config = lib.mkIf cfg.enable {
    nixpkgs.config.allowUnsupportedSystem = true;
    environment.systemPackages = with pkgs; [
      onlyoffice-desktopeditors
    ];
  };
}
