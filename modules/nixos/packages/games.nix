{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.games;
in {
  options.mySystem.packages.games.enable = lib.mkEnableOption "Steam and 32-bit graphics";

  config = lib.mkIf cfg.enable {
    nixpkgs.config.permittedInsecurePackages = [
      "dotnet-runtime-7.0.20"
    ];
    environment.systemPackages = with pkgs; [
      # (vintagestory.overrideAttrs (oldAttrs: {
      #   src = ./vs_client_linux-x64_1.20.12.tar.gz;
      # }))
    ];
    programs.steam.enable = true;
    hardware.graphics = {
      enable = true;
      enable32Bit = true;
    };
  };
}
