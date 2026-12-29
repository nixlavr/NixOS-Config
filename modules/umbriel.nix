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

  programs.umbriel.enable = true;
  security.pam.services.swaylock = {};

  environment.sessionVariables = {
    BROWSER = "firefox";
    TERMINAL = "kitty";
  };

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";

      "inode/directory" = "thunar.desktop";

      "image/*" = "org.xfce.ristretto.desktop";

      "x-scheme-handler/terminal" = "kitty.desktop";
    };
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = ["kitty.desktop"];
    };
  };
}
