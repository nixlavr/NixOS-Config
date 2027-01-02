{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.anydesk;
in {
  options.myHome.programs.anydesk = {
    enable = lib.mkEnableOption "the AnyDesk remote desktop";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    home.packages = [
      (
        if cfg.stylix.enable
        then pkgs.callPackage ../../../pkgs/anydesk-theme {colors = config.lib.stylix.colors.withHashtag;}
        else pkgs.anydesk
      )
    ];
  };
}
