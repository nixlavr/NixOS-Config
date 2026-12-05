{
  pkgs,
  unstable,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
    git
    vscode
    antigravity-ide
    codex
    cargo
    rustc
    insomnia
    go
    ghidra-bin
    nodejs
    godot-mono
    python3
    mono
    nixfmt-rfc-style
    nixd
    docker-compose
    unrar
    kubernetes-helm
    kubectl
  ];
}
