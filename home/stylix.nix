{desktopShell, ...}: {
  imports = [./stylix-theme.nix ./qt.nix];

  fonts.fontconfig.enable = true;

  stylix.targets = {
    dank-material-shell.enable = desktopShell == "dms";
    font-packages.enable = true;
    fontconfig.enable = true;
    fuzzel.enable = true;
    fzf.enable = true;
    gtk.enable = true;
    kitty.enable = true;
    neovim.enable = true;
    noctalia.enable = desktopShell == "noctalia";
    swaylock.enable = true;
    vscode.enable = true;
  };
}
