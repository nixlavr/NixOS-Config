{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.console;
in {
  options.mySystem.packages.console.enable = lib.mkEnableOption "command line tools";

  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      fastfetch
      unzip
      home-manager
      wget
      htop
      nh
    ];
  };
}
