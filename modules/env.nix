{
  inputs,
  config,
  pkgs,
  ...
}: {
  environment.sessionVariables = {
    FLAKE = "/home/lavr/.system";
    NIXOS_OZONE_WL = "1";
    NIXPKGS_ALLOW_INSECURE = "1";
  };
}
