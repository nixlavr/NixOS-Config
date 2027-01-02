# What the Noctalia battery plugin (piero-93/battery-power-management) needs:
# power profiles, and write access to the charge limit.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.battery;
in {
  options.mySystem.battery.enable = lib.mkEnableOption "power profiles and the battery charge limit";

  config = lib.mkIf cfg.enable {
    services.power-profiles-daemon.enable = true;

    users.groups.battery_ctl = {};
    users.users.${config.mySystem.user.name}.extraGroups = ["battery_ctl"];
    services.udev.extraRules = let
      allow = attribute: ''
        ACTION=="add|change", SUBSYSTEM=="power_supply", KERNEL=="BAT*", TEST=="${attribute}", RUN+="${pkgs.coreutils}/bin/chgrp battery_ctl /sys$devpath/${attribute}", RUN+="${pkgs.coreutils}/bin/chmod 0664 /sys$devpath/${attribute}"'';
    in ''
      ${allow "charge_control_end_threshold"}
      ${allow "charge_control_start_threshold"}
    '';
  };
}
