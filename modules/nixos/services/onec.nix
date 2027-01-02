# 1C:Enterprise and its tools, from https://github.com/NixLavr/1C-NixOS-DevKit
{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.onec;
  devkit = inputs.onec-devkit.packages.${pkgs.stdenv.hostPlatform.system};
in {
  imports = [inputs.onec-devkit.nixosModules.default];

  options.mySystem.onec = {
    enable = lib.mkEnableOption "1C:Enterprise";
    client.enable = lib.mkEnableOption "the 1C client" // {default = true;};
    tools.enable = lib.mkEnableOption "the 1C DevKit tools: onec-connect, ovm and the BSL language server" // {default = true;};
  };

  config = lib.mkIf cfg.enable {
    services.envfs.enable = true;
    programs.nix-ld = {
      enable = true;
      libraries = with pkgs; [
        stdenv.cc.cc
        icu # for .NET and OneScript
      ];
    };

    environment.systemPackages = lib.optionals cfg.tools.enable [
      devkit.onec-connect
      devkit.ovm
      devkit.bsl-language-server
    ];

    services.onec = {
      enable = true;
      archiveFile = pkgs.requireFile {
        name = "server64_8_3_27_2130.zip";
        sha256 = "1zf4fs312rrpym1x0hd0mv17hlba1hv0f1wjybpm9x6ssqa32cb8";
        message = ''
          Скачайте дистрибутив 1С с releases.1c.ru и добавьте в стор:
            nix store add-file --name server64_8_3_27_2130.zip /путь/к/архиву
        '';
      };
      language = "ru";
      client = {
        inherit (cfg.client) enable; # in the PATH of every user
        components = ["client_full"];
      };
    };
  };
}
