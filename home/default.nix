{
  imports = [../profiles/home-manager/desktop.nix];

  home = {
    username = "lavr";
    homeDirectory = "/home/lavr";
    stateVersion = "26.05";

    file."Pictures/logos" = {
      source = ./assets/logos;
      recursive = true;
    };
  };

  xdg.enable = true;
  programs.home-manager.enable = true;
}
