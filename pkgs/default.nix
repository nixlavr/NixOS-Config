# Packages that nixpkgs does not have, added to pkgs by ../overlays.
pkgs: {
  grub-theme = pkgs.callPackage ./grub-theme.nix {};
  remote-viewer = pkgs.callPackage ./remote-viewer.nix {};
}
