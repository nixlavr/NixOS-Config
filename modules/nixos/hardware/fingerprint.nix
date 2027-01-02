# Fingerprint sign-in for the ThinkPad E14 Gen 5 reader (Goodix 27c6:550a), which only
# Lenovo's closed driver supports. Enroll a finger with: sudo fprintd-enroll lavr
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.fingerprint;
  driver = pkgs.libfprint-2-tod1-goodix-550a;
  pam = config.security.pam.services;
  afterPassword = service: {
    order = service.rules.auth.unix.order + 10;
    settings = {
      timeout = 15;
      max-tries = 3;
    };
  };
in {
  options.mySystem.fingerprint.enable = lib.mkEnableOption "sign-in with the fingerprint reader";

  config = lib.mkIf cfg.enable {
    services.fprintd = {
      enable = true;
      # Only the services below. The Noctalia lock screen talks to fprintd itself and checks
      # passwords through "login", which therefore must not use the reader too.
      enablePam = false;
      tod = {
        enable = true;
        inherit driver;
      };
    };
    services.udev.packages = [driver];

    # The password comes first, so it works without waiting for the reader. Pressing Enter
    # on an empty password moves on to the finger.
    security.pam.services = {
      sudo = {
        fprintAuth = true;
        rules.auth.fprintd = afterPassword pam.sudo;
      };
      greetd = lib.mkIf config.mySystem.desktop.greeter.enable {
        # By default greetd just includes "login". This is a copy of its rules plus the finger.
        rules.auth = lib.mkForce (
          lib.mapAttrs (_: rule: {inherit (rule) enable order control modulePath settings;}) pam.login.rules.auth
          // {
            fprintd =
              afterPassword pam.login
              // {
                enable = true;
                inherit (pam.login.rules.auth.fprintd) control modulePath;
              };
          }
        );
      };
    };
    services.displayManager.noctalia-greeter.settings.auth.allow_empty_password = true;
  };
}
