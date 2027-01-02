{
  imports = [../profiles/home-manager/desktop.nix];

  home = {
    username = "lavr";
    homeDirectory = "/home/lavr";
    stateVersion = "26.05";

    file = {
      "Pictures/brave-bg/brave-catppuccin-macchiato-bg.png".source =
        ./assets/brave-catppuccin-macchiato-bg.png;
      "Pictures/logos" = {
        source = ./assets/logos;
        recursive = true;
      };
    };
  };

  xdg.enable = true;
  programs.home-manager.enable = true;
}
