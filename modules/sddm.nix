{
  pkgs,
  config,
  inputs,
  ...
}:
let
  background-package = pkgs.stdenvNoCC.mkDerivation {
    name = "background-image";
    src = ../assets;
    dontUnpack = true;
    installPhase = ''
      cp $src/sddm.jpg $out
    '';
  };
in
{
  services = {
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;
  };
  environment.systemPackages = [
    (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      background = ${background-package}
    '')
  ];

}
