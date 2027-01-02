{
  imports = [
    ../thinkpad
    ../../profiles/nixos/desktop-wayland.nix
  ];

  mySystem.desktop = {
    niri.enable = true;
    sddm = {
      enable = true;
      theme = "astronaut";
    };
  };
}
