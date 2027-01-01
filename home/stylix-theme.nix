# Theme shared by Home Manager (./stylix.nix) and the login screen
# (../modules/noctalia-greeter.nix).
{pkgs, ...}: {
  stylix = {
    enable = true;
    autoEnable = false;
    polarity = "dark";
    base16Scheme = ./themes/firewatch.yaml;
    image = ./assets/wall.png;

    cursor = {
      package = pkgs.kdePackages.breeze;
      name = "breeze_cursors";
      size = 24;
    };

    icons = {
      enable = true;
      package = pkgs.flat-remix-icon-theme;
      dark = "Flat-Remix-Blue-Dark";
      light = "Flat-Remix-Blue-Light";
    };

    fonts = {
      sansSerif = {
        package = pkgs.ubuntu-classic;
        name = "Ubuntu";
      };
      monospace = {
        package = pkgs.ubuntu-classic;
        name = "Ubuntu Mono";
      };
      sizes = {
        applications = 9;
        desktop = 9;
        popups = 9;
        terminal = 12;
      };
    };
  };
}
