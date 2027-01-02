# Only remote-viewer from virt-viewer, which QEMU opens for SPICE. The libvirt part is not
# needed for that, and it would compile Xen and libvirt locally.
{virt-viewer}:
(virt-viewer.override {
  libvirt = null;
  libvirt-glib = null;
}).overrideAttrs (old: {
  mesonFlags = old.mesonFlags ++ ["-Dlibvirt=disabled"];
})
