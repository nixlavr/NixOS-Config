# The whole user environment except the shell, Noctalia or DMS, which flake.nix picks.
# mkDefault lets home/default.nix turn off any of it with "= false".
{lib, ...}: let
  on.enable = lib.mkDefault true;
in {
  myHome = {
    theme = {
      stylix = on;
      gtk = on;
      fonts = on;
      qt = on;
      windowButtons = on;
      wallpaper = on;
    };
    desktop = {
      umbriel = on;
      niri = on;
      rofi = on;
      fuzzel = on;
      swaylock = on;
      luciole = on;
      defaultApps = on;
    };
    programs = {
      claude = on;
      desktopTools = on;
      fastfetch = on;
      firefox = on;
      git = on;
      kitty = on;
      neovim = on;
      telegram = on;
      vscode = on;
      zsh = on;
    };
  };
}
