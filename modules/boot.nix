{
  pkgs,
  config,
  inputs,
  ...
}:
let
  grub-theme = import ../pkgs/grub-theme.nix { inherit pkgs; };
in
{
  # boot.kernelPackages = pkgs.linuxPackages_cachyos;
  boot.supportedFilesystems = [ "ntfs" ];
  boot.loader = {
    efi = {
      canTouchEfiVariables = true;
      efiSysMountPoint = "/boot/efi";
    };
    grub = {
      efiSupport = true;
      device = "nodev";
      useOSProber = true;
      gfxmodeEfi = "1920x1080x32";
      theme = grub-theme;
    };
  };
  boot = {
    plymouth = {
      enable = true;
    };
    consoleLogLevel = 3;
    initrd.verbose = false;
    kernelParams = [
      "quiet"
      "splash"
      "boot.shell_on_fail"
      "udev.log_priority=3"
      "rd.systemd.show_status=auto"
    ];
  };
}
