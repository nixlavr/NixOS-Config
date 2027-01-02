{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.locale;
in {
  options.mySystem.locale.enable = lib.mkEnableOption "the time zone and language";

  config = lib.mkIf cfg.enable {
    time.timeZone = "Asia/Almaty";
    i18n.defaultLocale = "ru_RU.UTF-8";
  };
}
