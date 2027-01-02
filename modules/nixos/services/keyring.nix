{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.keyring;
in {
  options.mySystem.keyring.enable = lib.mkEnableOption "GNOME Keyring, password storage for applications";

  config = lib.mkIf cfg.enable {
    # Unlocked with the login password.
    services.gnome = {
      gnome-keyring.enable = true;
      # On by default with the keyring; SSH keys stay as they were.
      gcr-ssh-agent.enable = false;
    };
  };
}
