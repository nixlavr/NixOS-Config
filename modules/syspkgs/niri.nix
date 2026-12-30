{
  pkgs,
  lib,
  config,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    inputs.luciole.packages.${system}.default
    wayland
    pavucontrol
    kdePackages.gwenview
    ristretto
    xfce.mousepad
    lutgen
    sddm-astronaut
    wl-clipboard
    swaynotificationcenter
    kitty
    qt6Packages.qt6ct
    kdePackages.ark
    kdePackages.qtstyleplugin-kvantum
    xwayland-satellite
  ];
  # Luciole claims these too and would otherwise open archives itself.
  xdg.mime.defaultApplications = lib.genAttrs [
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
  # programs.thunar.enable = true;
  # programs.thunar.plugins = with pkgs.xfce; [
  #   thunar-archive-plugin
  #   thunar-volman
  #  ];

  # Essential services for mounting, trash, and thumbnails
  services.gvfs.enable = true; # Mount, trash, and trashcan support
  services.tumbler.enable = true; # Image thumbnails
  programs.xfconf.enable = true;
}
