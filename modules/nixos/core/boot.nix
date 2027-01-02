{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.boot;
in {
  options.mySystem.boot = {
    enable = lib.mkEnableOption "GRUB, Plymouth and the CachyOS kernel";
    stylix.enable = lib.mkEnableOption "the Stylix colors in the GRUB menu" // {default = config.mySystem.theme.enable;};
  };

  config = lib.mkIf cfg.enable {
    boot = {
      kernelPackages = pkgs.cachyosKernels.linuxPackages-cachyos-latest;
      supportedFilesystems = ["ntfs"];
      loader = {
        efi = {
          canTouchEfiVariables = true;
          efiSysMountPoint = "/boot/efi";
        };
        grub = {
          efiSupport = true;
          device = "nodev";
          useOSProber = true;
          gfxmodeEfi = "1920x1080x32";
          # ./grub-theme.nix replaces it.
          theme = lib.mkDefault pkgs.grub-theme;
        };
      };
      plymouth.enable = true;
      consoleLogLevel = 3;
      kernelParams = [
        "quiet"
        "splash"
        "boot.shell_on_fail"
        "udev.log_priority=3"
        "rd.systemd.show_status=auto"
      ];
    };
  };
}
