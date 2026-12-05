{
  inputs,
  config,
  pkgs,
  ...
}:
{
  programs.virt-manager.enable = true;

  users.groups.libvirtd.members = [
    "lavr"
    "adbusers"
  ];

  virtualisation = {
    docker.enable = true;
    libvirtd = {
      enable = true;
      qemu = {
        package = pkgs.qemu_kvm;
        runAsRoot = true;
        swtpm.enable = true; # Optional: needed for Windows 11 TPM
      };
    };
    # spiceUSBRedirection.enable = true;
  };
}
