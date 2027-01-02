{
  config,
  lib,
  ...
}: let
  cfg = config.mySystem.sound;
in {
  options.mySystem.sound.enable = lib.mkEnableOption "sound through PipeWire";

  config = lib.mkIf cfg.enable {
    security.rtkit.enable = true;
    services.pipewire = {
      enable = true;
      pulse.enable = true;
      wireplumber.enable = true;
      # If you want to use JACK applications, uncomment this
      # jack.enable = true;
    };
  };
}
