{
  pkgs,
  config,
  inputs,
  lib,
  ...
}: {
  services.flatpak.enable = true;
  nix = {
    package = pkgs.nix;
    settings = {
      experimental-features = [
        "nix-command"
        "flakes"
      ];
      substituters = lib.mkForce [
        # "https://cache.nixos.kz"
        #  "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store/"
        # "https://nixos-cache-proxy.cofob.dev"
        "https://cache.nixos.org"
      ];
    };
  };
  documentation = {
    enable = true;
    doc.enable = false;
    man.enable = false;
    dev.enable = false;
  };
  nixpkgs.config.allowUnfree = true;
}
