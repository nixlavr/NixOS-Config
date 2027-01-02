{
  config,
  lib,
  pkgs,
  ...
}: let
  cfg = config.mySystem.virtualization;
in {
  options.mySystem.virtualization = {
    docker.enable = lib.mkEnableOption "Docker";
    virtualbox.enable = lib.mkEnableOption "VirtualBox with its extension pack";
    qemu.enable = lib.mkEnableOption "QEMU virtual machines with vm-curator";
  };

  config = lib.mkMerge [
    (lib.mkIf cfg.docker.enable {
      virtualisation.docker.enable = true;
    })
    (lib.mkIf cfg.virtualbox.enable {
      virtualisation.virtualbox.host = {
        enable = true;
        enableExtensionPack = true;
      };
      users.extraGroups.vboxusers.members = [config.mySystem.user.name];
    })
    (lib.mkIf cfg.qemu.enable {
      environment.systemPackages = with pkgs; [
        vm-curator
        qemu
        swtpm # TPM 2.0, for Windows 11
        remote-viewer # SPICE display with a shared clipboard
        passt # faster user networking
      ];

      # EFI firmware under the names vm-curator looks for. The Secure Boot build comes with
      # the Microsoft keys and only starts on q35 machines, hence the separate plain one.
      # ../../../overlays points vm-curator to this folder.
      environment.etc = {
        "ovmf/OVMF_CODE_4M.fd".source = "${pkgs.OVMF.fd}/FV/OVMF_CODE.fd";
        "ovmf/OVMF_VARS_4M.fd".source = "${pkgs.OVMF.fd}/FV/OVMF_VARS.fd";
        "ovmf/OVMF_CODE_4M.secboot.fd".source = "${pkgs.OVMFFull.fd}/FV/OVMF_CODE.ms.fd";
        "ovmf/OVMF_VARS_4M.ms.fd".source = "${pkgs.OVMFFull.fd}/FV/OVMF_VARS.ms.fd";
      };
    })
  ];
}
