# The look of the system and of Home Manager, in one place.
{pkgs, ...}: {
  myTheme = {
    scheme = "firewatch";
    icons = "flat-remix-blue";
  };

  stylix = {
    # "light" for a light scheme.
    polarity = "dark";
    image = ../home/assets/wall.png;

    cursor = {
      package = pkgs.kdePackages.breeze;
      name = "breeze_cursors";
      size = 24;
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
