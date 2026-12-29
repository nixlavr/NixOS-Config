{
  pkgs,
  unstable,
  config,
  ...
}: {
  environment.systemPackages = with pkgs; [
    git
    antigravity-cli
    vscode
    cargo
    rustc
    insomnia
    go
    ghidra-bin
    nodejs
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
