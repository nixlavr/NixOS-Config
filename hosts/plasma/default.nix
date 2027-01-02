{
  imports = [../thinkpad];

  mySystem = {
    desktop = {
      plasma.enable = true;
      sddm.enable = true;
    };
    # Home Manager sets up zsh for the other hosts.
    shell.ohMyZsh.enable = true;
  };
}
