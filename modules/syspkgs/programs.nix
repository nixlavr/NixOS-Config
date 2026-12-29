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
    drawio
    ladybird
    upscayl
    blender
    keepassxc
    qbittorrent
    filezilla
    discord
    chromium
    telegram-desktop
    kdePackages.okular
    kitty
    thunderbird-bin
    mpv
    chatgpt
    firefox-bin
    inputs.onec-devkit.packages.${system}.onec-connect
    inputs.llm-agents.packages.${system}.orca
    inputs.llm-agents.packages.${system}.rea
    inputs.llm-agents.packages.${system}.claude-code
    inputs.onec-devkit.packages.${system}.ovm
    inputs.onec-devkit.packages.${system}.bsl-language-server

    #inputs.onec-devkit.packages.${system}.onec-edt
    #inputs.llm-agents.packages.${system}.antigravity-cli
    anydesk
  ];
}
