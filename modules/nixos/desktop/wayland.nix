{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.desktop.wayland;
in {
  options.mySystem.desktop.wayland.enable = lib.mkEnableOption "what the Wayland compositors without a desktop of their own share";

  config = lib.mkIf cfg.enable {
    environment = {
      systemPackages = with pkgs; [
        inputs.luciole.packages.${pkgs.stdenv.hostPlatform.system}.default
        wayland
        pavucontrol
        ristretto
        xfce.mousepad
        lutgen
        wl-clipboard
        swaynotificationcenter
        kitty
        kdePackages.ark
        xwayland-satellite
      ];
      sessionVariables = {
        BROWSER = "firefox";
        TERMINAL = "kitty";
      };
    };

    services = {
      gvfs.enable = true; # Mount, trash, and trashcan support
      tumbler.enable = true; # Image thumbnails
      printing.enable = true;
      udisks2.enable = true;
      upower.enable = true;
    };
    programs.xfconf.enable = true;
    security.pam.services.swaylock = {};

    xdg.mime = {
      enable = true;
      defaultApplications =
        {
          "text/html" = "firefox.desktop";
          "x-scheme-handler/http" = "firefox.desktop";
          "x-scheme-handler/https" = "firefox.desktop";
          "x-scheme-handler/about" = "firefox.desktop";
          "x-scheme-handler/unknown" = "firefox.desktop";
          "application/xhtml+xml" = "firefox.desktop";

          "inode/directory" = "thunar.desktop";

          "image/*" = "org.xfce.ristretto.desktop";

          "x-scheme-handler/terminal" = "kitty.desktop";
        }
        # Luciole claims these too and would otherwise open archives itself.
        // lib.genAttrs [
          "application/zip"
          "application/x-7z-compressed"
          "application/vnd.rar"
          "application/x-tar"
          "application/x-compressed-tar"
          "application/x-bzip-compressed-tar"
          "application/x-bzip2-compressed-tar"
          "application/x-xz-compressed-tar"
          "application/x-zstd-compressed-tar"
          "application/gzip"
          "application/x-bzip"
          "application/x-bzip2"
          "application/x-xz"
          "application/zstd"
        ] (_: "org.kde.ark.desktop");
    };
    xdg.terminal-exec = {
      enable = true;
      settings.default = ["kitty.desktop"];
    };
  };
}
