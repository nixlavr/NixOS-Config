{
  pkgs,
  config,
  inputs,
  ...
}: {
  environment.systemPackages = with pkgs; [
    sddm-astronaut
    kdePackages.qtmultimedia
  ];

  services = {
    gvfs.enable = true;
    printing.enable = true;
    udisks2.enable = true;
    upower.enable = true;

    displayManager.sddm = {
      enable = true;
      package = pkgs.kdePackages.sddm;

      wayland.enable = true;

      theme = "sddm-astronaut-theme";

      extraPackages = with pkgs; [
        sddm-astronaut
        kdePackages.qtmultimedia
      ];
    };
  };

  programs.niri.enable = true;
  security.pam.services.swaylock = {};
}
