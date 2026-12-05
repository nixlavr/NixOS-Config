{
  pkgs,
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
    waypaper
    swaynotificationcenter
    kitty
    qt6Packages.qt6ct
    kdePackages.ark
    kdePackages.qtstyleplugin-kvantum
    xwayland-satellite
  ];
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
