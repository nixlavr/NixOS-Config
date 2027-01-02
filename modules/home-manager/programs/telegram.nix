# Telegram theme in the Stylix colors. Telegram does not pick it up by itself the first
# time: choose ~/.local/share/telegram-themes/stylix.tdesktop-theme as the chat background.
{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.myHome.programs.telegram;
  stylixColors = config.lib.stylix.colors.withHashtag;

  # percent of the color "a" over the color "b", both "#rrggbb".
  mixColors = percent: a: b: let
    channel = color: start: lib.fromHexString (builtins.substring start 2 color);
    mixed = start: (channel a start * percent + channel b start * (100 - percent)) / 100;
  in
    "#" + lib.concatMapStrings (start: lib.fixedWidthString 2 "0" (lib.toLower (lib.toHexString (mixed start)))) [1 3 5];
  # Telegram takes every color the theme leaves out from its light theme, so the theme
  # has to name all those that show on the dark background.
  telegram = with stylixColors; rec {
    light = color: mixColors 70 color base07;
    hover = color: mixColors 85 color base07;
    outBg = mixColors 35 base0D base00;
    outBgSelected = mixColors 55 base0D base00;
    outAccent = mixColors 50 base0D base07;
    outMuted = mixColors 65 base07 outBg;
    inAccent = light base0D;
    # Telegram's order: red, green, yellow, blue, purple, pink, sea, orange.
    peers = lib.concatStrings (lib.imap1 (i: color: ''
      historyPeer${toString i}NameFg: ${light color};
      historyPeer${toString i}UserpicBg: ${color};
      historyPeer${toString i}UserpicBg2: ${mixColors 75 color base00};
    '') [base08 base0B base0A base0D (mixColors 50 base08 base0D) (mixColors 60 base08 base07) base0C base09]);
    files = lib.concatStrings (lib.imap1 (i: color: ''
      msgFile${toString i}Bg: ${color};
      msgFile${toString i}BgDark: ${mixColors 75 color base00};
      msgFile${toString i}BgOver: ${hover color};
      msgFile${toString i}BgSelected: ${hover color};
    '') [base0D base0B base08 base0A]);
  };
  telegramTheme =
    pkgs.runCommand "stylix-telegram-theme.tdesktop-theme" {
      nativeBuildInputs = [pkgs.imagemagick];
    } ''
      mkdir -p "$TMPDIR/theme"
      cat > "$TMPDIR/theme/colors.tdesktop-theme" <<'EOF'
      windowBg: ${stylixColors.base00};
      windowFg: ${stylixColors.base05};
      windowBgOver: ${stylixColors.base01};
      windowBgRipple: ${stylixColors.base02};
      windowFgOver: ${stylixColors.base05};
      windowSubTextFg: ${stylixColors.base04};
      windowSubTextFgOver: ${stylixColors.base05};
      windowBoldFg: ${stylixColors.base06};
      windowBoldFgOver: ${stylixColors.base06};
      windowBgActive: ${stylixColors.base0D};
      windowFgActive: ${stylixColors.base00};
      windowActiveTextFg: ${stylixColors.base0D};
      imageBg: ${stylixColors.base00};
      imageBgTransparent: ${stylixColors.base01};
      windowShadowFg: #00000066;
      windowShadowFgFallback: ${stylixColors.base00};
      menuBg: ${stylixColors.base01};
      menuBgOver: ${stylixColors.base02};
      menuBgRipple: ${stylixColors.base02};
      menuIconFg: ${stylixColors.base04};
      menuIconFgOver: ${stylixColors.base0D};
      menuFgDisabled: ${stylixColors.base03};
      menuSeparatorFg: ${stylixColors.base02};
      inputBorderFg: ${stylixColors.base03};
      filterInputBorderFg: ${stylixColors.base0D};
      placeholderFg: ${stylixColors.base04};
      placeholderFgActive: ${stylixColors.base0D};
      tooltipBg: ${stylixColors.base02};
      tooltipFg: ${stylixColors.base05};
      tooltipBorderFg: ${stylixColors.base03};
      titleBg: ${stylixColors.base00};
      titleFgActive: ${stylixColors.base05};
      titleFg: ${stylixColors.base04};
      titleButtonFg: ${stylixColors.base04};
      titleButtonBgOver: ${stylixColors.base02};
      titleButtonFgOver: ${stylixColors.base05};
      dialogsBg: ${stylixColors.base00};
      dialogsNameFg: ${stylixColors.base05};
      dialogsDateFg: ${stylixColors.base04};
      dialogsTextFg: ${stylixColors.base04};
      dialogsBgOver: ${stylixColors.base01};
      dialogsNameFgOver: ${stylixColors.base05};
      dialogsTextFgOver: ${stylixColors.base05};
      dialogsBgActive: ${stylixColors.base02};
      dialogsNameFgActive: ${stylixColors.base05};
      dialogsTextFgActive: ${stylixColors.base05};
      dialogsUnreadBg: ${stylixColors.base0D};
      dialogsUnreadFg: ${stylixColors.base00};
      dialogsSentIconFg: ${stylixColors.base0D};
      searchedBarBg: ${stylixColors.base01};
      searchedBarFg: ${stylixColors.base05};
      topBarBg: ${stylixColors.base00};
      sideBarBg: ${stylixColors.base00};
      sideBarBgActive: ${stylixColors.base02};
      sideBarBgRipple: ${stylixColors.base0D}44;
      sideBarTextFg: ${stylixColors.base04};
      sideBarIconFg: ${stylixColors.base04};
      sideBarTextFgActive: ${stylixColors.base0D};
      sideBarIconFgActive: ${stylixColors.base0D};
      sideBarBadgeBg: ${stylixColors.base0D};
      sideBarBadgeBgMuted: ${stylixColors.base02};
      sideBarBadgeFg: ${stylixColors.base00};
      msgInBg: ${stylixColors.base01};
      msgInBgSelected: ${stylixColors.base02};
      msgOutBg: ${telegram.outBg};
      msgOutBgSelected: ${telegram.outBgSelected};
      msgInShadow: #00000033;
      msgOutShadow: #00000033;
      msgServiceBg: ${stylixColors.base02}dd;
      msgServiceBgSelected: ${stylixColors.base03};
      msgServiceFg: ${stylixColors.base06};
      historyTextInFg: ${stylixColors.base06};
      historyTextOutFg: ${stylixColors.base07};
      msgInDateFg: ${stylixColors.base04};
      msgOutDateFg: ${telegram.outMuted};
      msgInReplyBarColor: ${stylixColors.base0D};
      msgOutReplyBarColor: ${telegram.outAccent};
      historyComposeAreaBg: ${stylixColors.base00};
      historyComposeAreaFg: ${stylixColors.base05};
      historyComposeIconFg: ${stylixColors.base04};
      historyComposeIconFgOver: ${stylixColors.base0D};
      historySendIconFg: ${stylixColors.base0D};
      activeButtonBg: ${stylixColors.base0D};
      activeButtonFg: ${stylixColors.base00};
      activeLineFg: ${stylixColors.base0D};
      activeLineFgError: ${stylixColors.base08};
      attentionButtonFg: ${stylixColors.base08};
      boxBg: ${stylixColors.base00};
      boxTextFg: ${stylixColors.base05};
      boxTextFgError: ${stylixColors.base08};
      contactsBg: ${stylixColors.base00};
      contactsNameFg: ${stylixColors.base05};
      contactsStatusFg: ${stylixColors.base04};
      contactsStatusFgOnline: ${stylixColors.base0B};
      introBg: ${stylixColors.base00};
      introTitleFg: ${stylixColors.base05};
      introDescriptionFg: ${stylixColors.base04};
      msgOutServiceFg: ${telegram.outAccent};
      msgOutServiceFgSelected: ${stylixColors.base07};
      historyLinkOutFg: ${telegram.outAccent};
      historyOutIconFg: ${telegram.outAccent};
      historyOutIconFgSelected: ${stylixColors.base07};
      msgFileThumbLinkOutFg: ${telegram.outAccent};
      msgFileThumbLinkOutFgSelected: ${telegram.outAccent};
      msgFileOutBg: ${telegram.outAccent};
      msgFileOutBgSelected: ${telegram.outAccent};
      msgWaveformOutActive: ${telegram.outAccent};
      msgWaveformOutActiveSelected: ${telegram.outAccent};
      historySendingOutIconFg: ${telegram.outMuted};
      msgOutDateFgSelected: ${stylixColors.base07};
      msgOutMonoFg: ${telegram.light stylixColors.base0B};
      msgInMonoFg: ${telegram.light stylixColors.base0B};
      msgWaveformOutInactive: ${mixColors 40 telegram.outAccent telegram.outBg};
      msgWaveformOutInactiveSelected: ${mixColors 40 telegram.outAccent telegram.outBg};
      msgInServiceFg: ${telegram.inAccent};
      msgInServiceFgSelected: ${telegram.inAccent};
      historyLinkInFg: ${telegram.inAccent};
      msgFileThumbLinkInFg: ${telegram.inAccent};
      msgFileInBg: ${stylixColors.base0D};
      msgWaveformInActive: ${stylixColors.base0D};
      msgWaveformInActiveSelected: ${stylixColors.base0D};
      msgFileInBgOver: ${telegram.hover stylixColors.base0D};
      msgFileInBgSelected: ${telegram.hover stylixColors.base0D};
      activeButtonBgOver: ${telegram.hover stylixColors.base0D};
      msgWaveformInInactive: ${stylixColors.base03};
      msgWaveformInInactiveSelected: ${stylixColors.base03};
      msgInDateFgSelected: ${stylixColors.base05};
      historySendingInIconFg: ${stylixColors.base05};
      historyCallArrowInFg: ${stylixColors.base0B};
      historyCallArrowInFgSelected: ${stylixColors.base0B};
      callArrowFg: ${stylixColors.base0B};
      boxTextFgGood: ${stylixColors.base0B};
      secretChatFg: ${stylixColors.base0B};
      msgSelectOverlay: ${stylixColors.base0D}4c;
      msgStickerOverlay: ${stylixColors.base0D}7f;
      msgInShadowSelected: #00000033;
      msgOutShadowSelected: #00000033;
      historyUnreadBarBg: ${stylixColors.base01};
      historyUnreadBarFg: ${telegram.inAccent};
      historyScrollBarBg: ${stylixColors.base03}7a;
      scrollBarBg: ${stylixColors.base03}7a;
      historyScrollBarBgOver: ${stylixColors.base03}bc;
      scrollBarBgOver: ${stylixColors.base03}bc;
      historyScrollBg: ${stylixColors.base02}4c;
      scrollBg: ${stylixColors.base02}4c;
      historyScrollBgOver: ${stylixColors.base02}6b;
      scrollBgOver: ${stylixColors.base02}6b;
      activeButtonBgRipple: ${mixColors 75 stylixColors.base0D stylixColors.base00};
      activeButtonFgOver: ${stylixColors.base00};
      activeButtonSecondaryFg: ${stylixColors.base00};
      activeButtonSecondaryFgOver: ${stylixColors.base00};
      lightButtonBg: ${stylixColors.base00};
      lightButtonBgOver: ${stylixColors.base01};
      lightButtonBgRipple: ${stylixColors.base02};
      lightButtonFg: ${telegram.inAccent};
      lightButtonFgOver: ${telegram.inAccent};
      attentionButtonFgOver: ${telegram.light stylixColors.base08};
      attentionButtonBgOver: ${mixColors 15 stylixColors.base08 stylixColors.base00};
      attentionButtonBgRipple: ${mixColors 25 stylixColors.base08 stylixColors.base00};
      menuSubmenuArrowFg: ${stylixColors.base04};
      smallCloseIconFg: ${stylixColors.base04};
      checkboxFg: ${stylixColors.base04};
      emojiIconFg: ${stylixColors.base04};
      emojiSubIconFgActive: ${stylixColors.base06};
      emojiPanCategories: ${stylixColors.base01};
      emojiPanHeaderBg: ${stylixColors.base00}f2;
      dialogsArchiveFg: ${stylixColors.base05};
      dialogsArchiveFgOver: ${stylixColors.base06};
      boxTitleAdditionalFg: ${stylixColors.base04};
      dialogsSendingIconFg: ${stylixColors.base04};
      profileStatusFgOver: ${stylixColors.base04};
      smallCloseIconFgOver: ${stylixColors.base05};
      dialogsSendingIconFgActive: ${stylixColors.base05};
      boxTitleFg: ${stylixColors.base06};
      sliderBgInactive: ${stylixColors.base02};
      dialogsUnreadBgMuted: ${stylixColors.base03};
      dialogsDraftFg: ${telegram.light stylixColors.base08};
      dialogsDraftFgActive: ${telegram.light stylixColors.base08};
      dialogsSentIconFgOver: ${stylixColors.base0D};
      dialogsOnlineBadgeFgActive: ${stylixColors.base0D};
      searchedTextMatchBg: ${stylixColors.base0A};
      searchedTextCurrentMatchBg: ${stylixColors.base09};
      searchedTextMatchFg: ${stylixColors.base00};
      searchedTextCurrentMatchFg: ${stylixColors.base00};
      stickerPreviewBg: ${stylixColors.base00}dd;
      toastBg: ${stylixColors.base02}f2;
      toastFg: ${stylixColors.base06};
      titleButtonCloseBgOver: ${stylixColors.base08};
      trayCounterBg: ${stylixColors.base08};
      trayCounterBgMute: ${stylixColors.base03};
      introCoverTopBg: ${mixColors 40 stylixColors.base0D stylixColors.base00};
      introCoverBottomBg: ${mixColors 70 stylixColors.base0D stylixColors.base00};
      mainMenuCloudBg: ${mixColors 70 stylixColors.base0D stylixColors.base00};
      rankAdminFg: ${telegram.light stylixColors.base0B};
      rankOwnerFg: ${telegram.light stylixColors.base0E};
      ${telegram.peers}${telegram.files}
      EOF
      ${pkgs.imagemagick}/bin/magick -size 1x1 "xc:${stylixColors.base00}" "$TMPDIR/theme/tiled.png"
      ${pkgs.zip}/bin/zip -q -j "$out" "$TMPDIR/theme/colors.tdesktop-theme" "$TMPDIR/theme/tiled.png"
    '';
in {
  options.myHome.programs.telegram = {
    enable = lib.mkEnableOption "the Telegram theme in the Stylix colors";
    stylix.enable = lib.mkEnableOption "the Stylix colors here" // {default = config.myHome.theme.stylix.enable;};
  };

  config = lib.mkIf (cfg.enable && cfg.stylix.enable) {
    xdg.dataFile."telegram-themes/stylix.tdesktop-theme".source = telegramTheme;
  };
}
