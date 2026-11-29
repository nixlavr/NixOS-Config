{
  inputs,
  config,
  pkgs,
  ...
}:
{
  # Fonts #
  fonts.fonts = with pkgs; [
    font-awesome
    roboto
    intel-one-mono
    corefonts
    ubuntu-sans
    nerd-fonts.jetbrains-mono
  ];
}
