{
  inputs,
  config,
  pkgs,
  ...
}: {
  services.envfs.enable = true;
  programs.nix-ld = {
    enable = true;
    libraries = with pkgs; [
      stdenv.cc.cc
      icu # <-- Добавьте эту библиотеку для поддержки .NET/OneScript
    ];
  };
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
      enable = true; # добавить клиент в PATH всем пользователям
      components = ["client_full"]; # или [ "client_full" ]
    };
  };
}
