{
  inputs,
  config,
  pkgs,
  ...
}: {
  users.extraGroups.vboxusers.members = ["lavr"];
  virtualisation = {
    docker.enable = true;
    #    virtualbox.host = {
    #      enable = true;
    #      enableExtensionPack = true;
    #    };
  };
}
