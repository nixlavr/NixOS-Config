{
  pkgs,
  config,
  ...
}: {
  nixpkgs.config.allowUnsupportedSystem = true;
  environment.systemPackages = with pkgs; [
    onlyoffice-desktopeditors
  ];
}
