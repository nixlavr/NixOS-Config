# The Stylix colors in Claude Code sessions, the Code tab of the desktop app included.
# It is a Claude Code mod; Claude loads the ones in ~/.claude/skills by itself.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.claude;
  stylixColors = config.lib.stylix.colors.withHashtag;
  palette = pkgs.writeText "palette.js" ''
    export const scheme = ${builtins.toJSON config.lib.stylix.colors.scheme-name}
    export const mode = ${builtins.toJSON (
      if config.stylix.polarity == "light"
      then "light"
      else "dark"
    )}
    export const colors = ${builtins.toJSON (
      lib.genAttrs (map (digit: "base0${digit}") (lib.stringToCharacters "0123456789ABCDEF")) (name: stylixColors.${name})
    )}
  '';
in {
  options.myHome.programs.claude = {
    enable = lib.mkEnableOption "the Stylix colors in Claude Code sessions";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf (cfg.enable && cfg.stylix.enable) {
    home.file.".claude/skills/stylix-theme".source = pkgs.runCommand "claude-stylix-theme" {} ''
      cp -r --no-preserve=mode ${../../../home/dotfiles/claude/stylix-theme} $out
      cp ${palette} $out/hooks/palette.js
    '';
  };
}
