# The switch for everything. Each application also has its own, which follows this one
# unless it is set, for example myHome.programs.kitty.stylix.enable = false.
{
  config,
  inputs,
  lib,
  ...
}: let
  cfg = config.myHome.theme.stylix;
in {
  imports = [inputs.stylix.homeModules.default];

  options.myHome.theme.stylix.enable = lib.mkEnableOption "the Stylix colors in all applications";

  config = {
    # Always on, so that one application can have the colors while the rest do not. With
    # autoEnable off, Stylix itself changes only what the modules here ask for.
    stylix.enable = true;

    # For dotfiles that name colors by role, like @focused@. Without the Stylix colors,
    # the lines that name one are left out, and the program uses its own.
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
      useStylix: file: let
        text = builtins.readFile file;
        placeholders = map (name: "@${name}@") (builtins.attrNames palette);
        isPlain = line: !lib.any (placeholder: lib.hasInfix placeholder line) placeholders;
      in
        if useStylix
        then builtins.replaceStrings placeholders (builtins.attrValues palette) text
        else lib.concatStringsSep "\n" (lib.filter isPlain (lib.splitString "\n" text));
  };
}
