{
  pkgs,
  config,
  inputs,
  ...
}: {
  imports = [./noctalia-greeter.nix ./grub-theme.nix ./battery.nix ./fingerprint.nix];

  services = {
    gvfs.enable = true;
    printing.enable = true;
    udisks2.enable = true;
    upower.enable = true;
  };

  programs.umbriel.enable = true;
  # Password storage for applications, unlocked with the login password.
  services.gnome = {
    gnome-keyring.enable = true;
    # On by default with the keyring; SSH keys stay as they were.
    gcr-ssh-agent.enable = false;
  };
  # For the Noctalia phone-connect plugin; also opens its ports, 1714-1764.
  programs.kdeconnect.enable = true;
  security.pam.services.swaylock = {};

  environment.sessionVariables = {
    BROWSER = "firefox";
    TERMINAL = "kitty";
  };

  xdg.mime = {
    enable = true;
    defaultApplications = {
      "text/html" = "firefox.desktop";
      "x-scheme-handler/http" = "firefox.desktop";
      "x-scheme-handler/https" = "firefox.desktop";
      "x-scheme-handler/about" = "firefox.desktop";
      "x-scheme-handler/unknown" = "firefox.desktop";
      "application/xhtml+xml" = "firefox.desktop";

      "inode/directory" = "thunar.desktop";

      "image/*" = "org.xfce.ristretto.desktop";

      "x-scheme-handler/terminal" = "kitty.desktop";
    };
  };

  xdg.terminal-exec = {
    enable = true;
    settings = {
      default = ["kitty.desktop"];
    };
  };
}
