# The whole user environment.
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
      noctalia = on;
      umbriel = on;
      niri = on;
      rofi = on;
      fuzzel = on;
      swaylock = on;
      luciole = on;
      defaultApps = on;
    };
    programs = {
      anydesk = on;
      chromium = on;
      claude = on;
      desktopTools = on;
      fastfetch = on;
      firefox = on;
      git = on;
      kitty = on;
      neovim = on;
      telegram = on;
      vesktop = on;
      vscode = on;
      zsh = on;
    };
  };
}
