{
  pkgs,
  inputs,
  system,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
    gimp
    keepassxc
    qbittorrent
    filezilla
    discord
    telegram-desktop
    kdePackages.okular
    kitty
    thunderbird
    mpv
    chatgpt
    firefox
#    inputs.onec-devkit.packages.${system}.onec-connect
    anydesk
  ];
}
