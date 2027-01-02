{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.nix;
in {
  options.mySystem.nix.enable = lib.mkEnableOption "Nix settings, binary caches and the nixpkgs configuration";

  config = lib.mkIf cfg.enable {
    nix = {
      package = pkgs.nix;
      settings = {
        experimental-features = ["nix-command" "flakes"];
        # Uncommitted changes in this repository are the usual case, not worth a warning.
        warn-dirty = false;
        substituters = lib.mkForce [
          "https://cache.lantian.pub/lantian"
          # "https://cache.nixos.kz"
          # "https://mirrors.tuna.tsinghua.edu.cn/nix-channels/store/"
          # "https://nixos-cache-proxy.cofob.dev"
          "https://cache.nixos.org"
        ];
        trusted-public-keys = [
          "lantian:WVGO7vsRMSEN+h7Lp7kv6SAmrkEXgUGbbXm7jMDjBuQ="
          "cache.nixos.org-1:6NCHdD59X431o0gWypbMrAURkbJ16ZPMQFGspcDShjY="
        ];
      };
    };
    nixpkgs.config = {
      allowUnfree = true;
      permittedInsecurePackages = ["pnpm-11.27.0"];
    };
    documentation = {
      enable = true;
      doc.enable = false;
      man.enable = false;
      dev.enable = false;
    };
    environment.sessionVariables.NIXPKGS_ALLOW_INSECURE = "1";
  };
}
