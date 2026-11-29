{
  pkgs,
  config,
  inputs,
  ...
}:
{
  services = {
    gvfs.enable = true;
    udisks2.enable = true;
    desktopManager.plasma6.enable = true;
  };
  environment.plasma6.excludePackages = with pkgs.kdePackages; [
    elisa
    kwalletmanager
    kwallet
    konsole
    khelpcenter
  ];
}
