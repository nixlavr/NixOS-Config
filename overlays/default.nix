# Applied to the nixpkgs of every host by lib.mkHost.
{inputs}: [
  # The CachyOS kernels.
  inputs.nix-cachyos-kernel.overlays.pinned

  # Packages from ../pkgs.
  (final: _: import ../pkgs final)

  # Changes to packages from nixpkgs.
  (_: prev: {
    # vm-curator writes the firmware path into each VM's launch script, so it has to be
    # one that survives updates and garbage collection, unlike a store path.
    vm-curator = prev.symlinkJoin {
      name = "vm-curator";
      paths = [prev.vm-curator];
      nativeBuildInputs = [prev.makeWrapper];
      postBuild = ''
        wrapProgram $out/bin/vm-curator --set VM_CURATOR_OVMF_DIR /etc/ovmf
      '';
    };
  })
]
