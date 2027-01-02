{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.network;
in {
  options.mySystem.network.enable = lib.mkEnableOption "NetworkManager, Bluetooth and VPN";

  config = lib.mkIf cfg.enable {
    hardware.bluetooth = {
      enable = true;
      powerOnBoot = true;
    };
    programs.amnezia-vpn.enable = true;
    networking = {
      wireguard.enable = true;
      networkmanager.enable = true;
      hostName = "NixOS";
    };
  };
}
