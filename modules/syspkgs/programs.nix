{
  pkgs,
  inputs,
  system,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
    gimp
    blender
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
    inputs.onec-devkit.packages.${system}.onec-connect
    inputs.llm-agents.packages.${system}.orca
    inputs.llm-agents.packages.${system}.rea
    inputs.llm-agents.packages.${system}.claude-code
#    inputs.llm-agents.packages.${system}.codex
    inputs.llm-agents.packages.${system}.antigravity-cli
    anydesk
  ];
}
