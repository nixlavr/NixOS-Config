{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.packages.apps;
  llm-agents = inputs.llm-agents.packages.${pkgs.stdenv.hostPlatform.system};
  # It picks the password storage by desktop name and knows neither Umbriel nor Niri;
  # without one it forgets its authorization on every start. A wrapper, because changing
  # the package itself would rebuild it locally.
  claude-desktop = pkgs.symlinkJoin {
    name = "claude-desktop";
    paths = [llm-agents.claude-desktop];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = lib.optionalString config.services.gnome.gnome-keyring.enable ''
      wrapProgram $out/bin/claude-desktop --add-flags --password-store=gnome-libsecret
    '';
  };
in {
  options.mySystem.packages.apps.enable = lib.mkEnableOption "graphical applications";

  config = lib.mkIf cfg.enable {
    services.gvfs.enable = true;
    # Chromium and Electron on Wayland.
    environment.sessionVariables.NIXOS_OZONE_WL = "1";

    environment.systemPackages = with pkgs; [
      gimp
      vesktop

      upscayl

      keepassxc
      qbittorrent

      chromium
      telegram-desktop
      kdePackages.okular
      kitty

      mpv

      firefox-bin
      claude-desktop
      llm-agents.rea

      anydesk
    ];
  };
}
