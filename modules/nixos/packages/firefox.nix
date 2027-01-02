# Firefox and its extensions. The colors, Dark Reader's too, are set in
# ../../home-manager/programs/firefox.nix.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.firefox;
in {
  options.mySystem.packages.firefox.enable = lib.mkEnableOption "Firefox with the Dark Reader extension";

  config = lib.mkIf cfg.enable {
    programs.firefox = {
      enable = true;
      package = pkgs.firefox-bin;
      # Firefox installs it from the official site and keeps it up to date.
      policies.ExtensionSettings."addon@darkreader.org" = {
        installation_mode = "normal_installed";
        install_url = "https://addons.mozilla.org/firefox/downloads/latest/addon@darkreader.org/latest.xpi";
      };
    };
  };
}
