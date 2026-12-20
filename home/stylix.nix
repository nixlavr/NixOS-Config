{
  desktopShell,
  pkgs,
  ...
}: {
  fonts.fontconfig.enable = true;

  stylix = {
    enable = true;
    autoEnable = false;
    polarity = "dark";
    base16Scheme = "${pkgs.base16-schemes}/share/themes/catppuccin-mocha.yaml";
    image = ./assets/wall.png;

    cursor = {
      package = pkgs.kdePackages.breeze;
      name = "breeze_cursors";
      size = 24;
    };

    icons = {
      enable = true;
      package = pkgs.papirus-icon-theme;
      dark = "Papirus-Dark";
      light = "Papirus";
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
    targets = {
      dank-material-shell.enable = desktopShell == "dms";
      font-packages.enable = true;
      fontconfig.enable = true;
      fuzzel.enable = true;
      gtk.enable = true;
      kitty.enable = true;
      neovim.enable = true;
      noctalia.enable = desktopShell == "noctalia";
      qt.enable = true;
      swaylock.enable = true;
      vscode.enable = true;
    };
  };
}
