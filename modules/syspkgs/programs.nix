{
  pkgs,
  inputs,
  system,
  config,
  ...
}: {
  services.gvfs.enable = true;

  environment.systemPackages = with pkgs; [
    gimp
    vesktop

    upscayl

    keepassxc
    qbittorrent

    discord
    chromium
    telegram-desktop
    kdePackages.okular
    kitty

    mpv

    firefox-bin
    inputs.onec-devkit.packages.${system}.onec-connect
    inputs.llm-agents.packages.${system}.claude-desktop
    inputs.llm-agents.packages.${system}.rea

    inputs.onec-devkit.packages.${system}.ovm
    inputs.onec-devkit.packages.${system}.bsl-language-server

    anydesk
  ];
}
