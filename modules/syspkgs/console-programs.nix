{
  pkgs,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
    fastfetch
    unzip
    home-manager
    wget
    htop
    nh
  ];
}
