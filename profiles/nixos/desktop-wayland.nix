# For a Wayland compositor with a shell from Home Manager. The host picks the compositor.
{lib, ...}: let
  on.enable = lib.mkDefault true;
in {
  mySystem.desktop.wayland = on;
}
