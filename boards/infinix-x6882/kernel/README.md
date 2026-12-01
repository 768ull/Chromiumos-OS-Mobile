# Kernel integration workspace

This folder is intentionally not populated with a fabricated X6882 kernel or
copied Android modules. The inspected public kernel fork only provides
prebuilt artifacts and kernel headers. Add the complete, correctly licensed
kernel source, matching defconfig, ChromiumOS kernel ebuild integration and
board-specific patches here when they are available.

The `PORT_READY` gate must not be created until:
- the kernel is built from source for MT6789;
- required drivers, firmware and device trees are integrated;
- KVM/virtualization support is verified if Crostini is enabled;
- boot, recovery, partition layout and rollback behavior are tested on a spare
  X6882 device.

Until then, `scripts/build-chromiumos.sh image` must refuse to publish a
device image.
