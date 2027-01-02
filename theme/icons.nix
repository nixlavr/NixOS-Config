# Icon themes for myTheme.icons. "dark" and "light" are the names for each polarity.
{pkgs}: {
  flat-remix-blue = {
    package = pkgs.flat-remix-icon-theme;
    dark = "Flat-Remix-Blue-Dark";
    light = "Flat-Remix-Blue-Light";
  };
  papirus = {
    package = pkgs.papirus-icon-theme;
    dark = "Papirus-Dark";
    light = "Papirus";
  };
}
