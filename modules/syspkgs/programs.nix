{
  pkgs,
  inputs,
  system,
  config,
  lib,
  ...
}: let
  # It picks the password storage by desktop name and knows neither Umbriel nor Niri;
  # without one it forgets its authorization on every start. A wrapper, because changing
  # the package itself would rebuild it locally.
  claude-desktop = pkgs.symlinkJoin {
    name = "claude-desktop";
    paths = [inputs.llm-agents.packages.${system}.claude-desktop];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = lib.optionalString config.services.gnome.gnome-keyring.enable ''
      wrapProgram $out/bin/claude-desktop --add-flags --password-store=gnome-libsecret
    '';
  };
in {
  services.gvfs.enable = true;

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
    inputs.onec-devkit.packages.${system}.onec-connect
    claude-desktop
    inputs.llm-agents.packages.${system}.rea

    inputs.onec-devkit.packages.${system}.ovm
    inputs.onec-devkit.packages.${system}.bsl-language-server

    anydesk
  ];
}
