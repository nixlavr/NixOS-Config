{
  pkgs,
  config,
  inputs,
  ...
}: {
  hardware.bluetooth.enable = true; # Включает поддержку Bluetooth
  hardware.bluetooth.powerOnBoot = true; # Включает адаптер при загрузке
  programs.amnezia-vpn.enable = true;
  networking = {
    wireguard.enable = true;
    networkmanager.enable = true;
    hostName = "NixOS";
    };
  };
}
