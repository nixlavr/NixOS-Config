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
        "https://cache.lantian.pub/lantian"
        # "https://cache.nixos.kz"
        #  "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store/"
        # "https://nixos-cache-proxy.cofob.dev"
        "https://cache.nixos.org"
      ];
      trusted-public-keys = [
        "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
        "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
      ];
    };
  };
  nixpkgs.config.permittedInsecurePackages = [
    "pnpm-11.27.0"
  ];
  documentation = {
    enable = true;
    doc.enable = false;
    man.enable = false;
    dev.enable = false;
  };
  nixpkgs.config.allowUnfree = true;
}
