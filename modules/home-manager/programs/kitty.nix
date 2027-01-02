{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.kitty;
in {
  options.myHome.programs.kitty = {
    enable = lib.mkEnableOption "the kitty terminal";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf cfg.enable {
    stylix.targets.kitty.enable = cfg.stylix.enable;

    programs.kitty = {
      enable = true;
      font = {
        package = lib.mkForce pkgs.jetbrains-mono;
        name = lib.mkForce "JetBrains Mono";
      };
      settings = {
        modify_font = "cell_height 120%";
        window_padding_width = 8;
        cursor_blink_interval = 0;
        cursor_trail = 1;
        cursor_trail_decay = "0.1 0.2";
        cursor_trail_start_threshold = 5;
        confirm_os_window_close = 0;
      };
      # Stylix uses base02 here, too dark for the zsh suggestions in some themes.
      # mkAfter puts it below the Stylix include.
      extraConfig = lib.mkIf cfg.stylix.enable (lib.mkAfter "color8 ${config.lib.stylix.colors.withHashtag.base03}");
    };
  };
}
