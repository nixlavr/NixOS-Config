{
  pkgs,
  config,
  ...
}: {
  imports = [
    ./develop.nix
    ./console-programs.nix
    ./programs.nix
    ./games.nix
    ./office.nix
  ];
}
