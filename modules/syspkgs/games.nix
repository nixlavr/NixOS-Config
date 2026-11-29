{
  pkgs,
  config,
  ...
}: {
  nixpkgs.config.permittedInsecurePackages = [
    "dotnet-runtime-7.0.20"
  ];

  environment.systemPackages = with pkgs; [
    mangohud
    wine
    goverlay
    heroic
    prismlauncher
    hydralauncher
    # (vintagestory.overrideAttrs (oldAttrs: {
    #   src = ./vs_client_linux-x64_1.20.12.tar.gz;
    # }))
  ];
  programs.steam = {
    enable = true;
  };
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
}
