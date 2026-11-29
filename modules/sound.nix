{
  pkgs,
  config,
  inputs,
  ...
}:
{
security.rtkit.enable = true;
services.pipewire = {
  enable = true;
  pulse.enable = true;
  wireplumber.enable = true;
  # If you want to use JACK applications, uncomment this
  #jack.enable = true;
};

}
