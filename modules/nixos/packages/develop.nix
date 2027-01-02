{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.develop;
in {
  options.mySystem.packages.develop.enable = lib.mkEnableOption "development tools";

  config = lib.mkIf cfg.enable {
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
  };
}
