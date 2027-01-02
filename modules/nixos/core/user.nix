{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.user;
in {
  options.mySystem.user = {
    enable = lib.mkEnableOption "the main user account";
    name = lib.mkOption {
      type = lib.types.str;
      default = "lavr";
      description = "Login name. Other modules use it too.";
    };
    description = lib.mkOption {
      type = lib.types.str;
      default = "Nix Lavr";
      description = "Full name.";
    };
  };

  config = lib.mkIf cfg.enable {
    users.defaultUserShell = pkgs.zsh;
    users.users.${cfg.name} = {
      isNormalUser = true;
      inherit (cfg) description;
      extraGroups = ["wheel" "docker" "networkmanager" "wireshark"];
      packages = with pkgs; [
        tree
      ];
    };
  };
}
