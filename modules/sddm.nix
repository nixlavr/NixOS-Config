{
  pkgs,
  config,
  inputs,
  ...
}:
{
  services = {
    displayManager.sddm.enable = true;
    displayManager.sddm.wayland.enable = true;
  };
  environment.systemPackages = [
    (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
      [General]
      background = ${../home/assets/wall.png}
    '')
  ];

}
