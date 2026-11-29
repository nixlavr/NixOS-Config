{
  inputs,
  config,
  pkgs,
  ...
}:
{
  # programs.virt-manager.enable = true;
  # users.groups.libvirtd.members = [
  #   "lavr"
  #   "adbusers"
  # ];
  virtualisation = {
    docker.enable = true;
    # libvirtd.enable = true;
    # spiceUSBRedirection.enable = true;
  };
  virtualisation.virtualbox.host.enable = true;
  users.extraGroups.vboxusers.members = [ "lavr" ];
  # virtualisation.virtualbox.host.enableExtensionPack = true;
  # #k3s
  # networking.firewall.allowedTCPPorts = [
  #   6443
  # ];
  # services.k3s.enable = true;
  # services.k3s.role = "server";

}
