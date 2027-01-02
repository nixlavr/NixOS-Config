{
  imports = [
    ../thinkpad
    ../../profiles/nixos/desktop-wayland.nix
  ];

  mySystem = {
    desktop = {
      umbriel.enable = true;
      greeter.enable = true;
    };
    boot.stylixTheme.enable = true;
    keyring.enable = true;
    battery.enable = true;
    fingerprint.enable = true;
  };
}
