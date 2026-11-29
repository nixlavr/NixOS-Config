{
  pkgs,
  config,
  ...
}: {
  time.timeZone = "Asia/Almaty";
  i18n.defaultLocale = "ru_RU.UTF-8";
  services.flatpak.enable = true;
}
