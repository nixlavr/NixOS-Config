{
  config,
  inputs,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.theme.stylix;
  inherit (config.myHome) desktop;
in {
  imports = [inputs.stylix.homeModules.default];

  options.myHome.theme.stylix.enable = lib.mkEnableOption "the Stylix theme";

  # The palette and fonts are set in any case, because other modules read them. "enable"
  # decides whether Stylix themes the applications below.
  config = {
    fonts.fontconfig.enable = lib.mkIf cfg.enable true;

    stylix =
      import ../../../theme {inherit pkgs;}
      // {
        inherit (cfg) enable;
        targets = {
          dank-material-shell.enable = desktop.dms.enable;
          font-packages.enable = true;
          fontconfig.enable = true;
          fuzzel.enable = true;
          fzf.enable = true;
          gtk.enable = true;
          kitty.enable = true;
          neovim.enable = true;
          noctalia.enable = desktop.noctalia.enable;
          swaylock.enable = true;
          vscode.enable = true;
        };
      };

    # For dotfiles that name colors by role, like @focused@.
    lib.dotfiles.fillColors = let
      palette = with config.lib.stylix.colors.withHashtag; {
        backdrop = base00;
        unfocused = base01;
        focused = base0D;
        subtle = base02;
        urgent = base08;
        text = base05;
        muted = base04;
        warning = base0A;
      };
    in
      file:
        builtins.replaceStrings (map (name: "@${name}@") (builtins.attrNames palette)) (builtins.attrValues palette)
        (builtins.readFile file);
  };
}
