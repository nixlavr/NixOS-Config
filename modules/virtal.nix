{
  inputs,
  config,
  pkgs,
  ...
}: let
  # vm-curator writes the firmware path into each VM's launch script, so it has to be
  # one that survives updates and garbage collection, unlike a store path.
  firmwareDir = "ovmf";
  vm-curator = pkgs.symlinkJoin {
    name = "vm-curator";
    paths = [pkgs.vm-curator];
    nativeBuildInputs = [pkgs.makeWrapper];
    postBuild = ''
      wrapProgram $out/bin/vm-curator --set VM_CURATOR_OVMF_DIR /etc/${firmwareDir}
    '';
  };

  # Only remote-viewer, which QEMU opens for SPICE. The libvirt part is not needed here,
  # and it would compile Xen and libvirt locally.
  remote-viewer =
    (pkgs.virt-viewer.override {
      libvirt = null;
      libvirt-glib = null;
    }).overrideAttrs (old: {
      mesonFlags = old.mesonFlags ++ ["-Dlibvirt=disabled"];
    });
in {
  users.extraGroups.vboxusers.members = ["lavr"];
  virtualisation = {
    docker.enable = true;
    #    virtualbox.host = {
    #      enable = true;
    #      enableExtensionPack = true;
    #    };
  };

  environment.systemPackages = [
    vm-curator
    pkgs.qemu
    pkgs.swtpm # TPM 2.0, for Windows 11
    remote-viewer # SPICE display with a shared clipboard
    pkgs.passt # faster user networking
  ];

  # EFI firmware under the names vm-curator looks for. The Secure Boot build comes with
  # the Microsoft keys and only starts on q35 machines, hence the separate plain one.
  environment.etc = {
    "${firmwareDir}/OVMF_CODE_4M.fd".source = "${pkgs.OVMF.fd}/FV/OVMF_CODE.fd";
    "${firmwareDir}/OVMF_VARS_4M.fd".source = "${pkgs.OVMF.fd}/FV/OVMF_VARS.fd";
    "${firmwareDir}/OVMF_CODE_4M.secboot.fd".source = "${pkgs.OVMFFull.fd}/FV/OVMF_CODE.ms.fd";
    "${firmwareDir}/OVMF_VARS_4M.ms.fd".source = "${pkgs.OVMFFull.fd}/FV/OVMF_VARS.ms.fd";
  };
}
