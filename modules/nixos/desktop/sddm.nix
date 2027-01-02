{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.desktop.sddm;
  astronaut = with pkgs; [
    sddm-astronaut
    kdePackages.qtmultimedia
  ];
in {
  options.mySystem.desktop.sddm = {
    enable = lib.mkEnableOption "the SDDM login screen";
    theme = lib.mkOption {
      type = lib.types.enum ["breeze" "astronaut"];
      default = "breeze";
      description = "Login screen theme. Breeze comes with Plasma.";
    };
  };

  config = lib.mkIf cfg.enable (lib.mkMerge [
    {
      services.displayManager.sddm = {
        enable = true;
        wayland.enable = true;
      };
    }
    (lib.mkIf (cfg.theme == "breeze") {
      environment.systemPackages = [
        (pkgs.writeTextDir "share/sddm/themes/breeze/theme.conf.user" ''
          [General]
          background = ${../../../home/assets/wall.png}
        '')
      ];
    })
    (lib.mkIf (cfg.theme == "astronaut") {
      environment.systemPackages = astronaut;
      services.displayManager.sddm = {
        package = pkgs.kdePackages.sddm;
        theme = "sddm-astronaut-theme";
        extraPackages = astronaut;
      };
    })
  ]);
}
