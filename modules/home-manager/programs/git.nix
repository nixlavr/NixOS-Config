{
  config,
  lib,
  ...
}: let
  cfg = config.myHome.programs.git;
in {
  options.myHome.programs.git.enable = lib.mkEnableOption "git";

  config = lib.mkIf cfg.enable {
    programs.git = {
      enable = true;
      settings.user = {
        name = "nixlavr";
        email = "diegojonas299@gmail.com";
      };
    };
  };
}
