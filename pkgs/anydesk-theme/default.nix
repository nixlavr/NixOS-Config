# AnyDesk in the given colors: a copy of the program that loads theme.c before GTK.
{
  lib,
  anydesk,
  gtk3,
  patchelf,
  pkg-config,
  runCommandCC,
  writeText,
  # base00 to base0F, each "#rrggbb"
  colors,
}: let
  names = map (digit: "base0${digit}") (lib.stringToCharacters "0123456789ABCDEF");
  header = writeText "colors.h" (lib.concatMapStrings (name: ''
      #define ${lib.toUpper name} "${colors.${name}}"
    '')
    names);
  css = writeText "anydesk.css" (
    lib.concatMapStrings (name: "@define-color ${name} ${colors.${name}};\n") names
    + builtins.readFile ./theme.css
  );
in
  runCommandCC "anydesk-stylix-${anydesk.version}" {
    nativeBuildInputs = [patchelf pkg-config];
    buildInputs = [gtk3];
    meta = {inherit (anydesk.meta) description license mainProgram platforms;};
  } ''
    cp -r --no-preserve=ownership ${anydesk} $out
    chmod -R u+w $out

    mkdir -p $out/lib
    cp ${header} colors.h
    cp ${./theme.c} theme.c
    $CC -shared -fPIC -O2 -Wall -I. -DTHEME_CSS='"${css}"' $(pkg-config --cflags gtk+-3.0) \
      theme.c -o $out/lib/anydesk-theme.so

    patchelf --add-needed $out/lib/anydesk-theme.so $out/bin/.anydesk-wrapped
    substituteInPlace $out/bin/anydesk $out/lib/systemd/system/anydesk.service \
      --replace-fail ${anydesk} $out
  ''
