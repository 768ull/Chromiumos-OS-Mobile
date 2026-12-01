# Building the native ChromiumOS port

This builds ChromiumOS source, not an Android APK.

## Host requirements

Use a dedicated x86_64 Linux build machine with sudo access, Python 3.8+, Git, curl, xz-utils and the ChromiumOS `repo` tool (from depot_tools). The official developer guide lists Ubuntu 20.04 as its supported host environment and warns that ChromiumOS builds need many gigabytes of RAM. The complete source and build outputs require substantial disk space; a normal GitHub-hosted runner is not an adequate full-image builder.

## Sync source and stage this board

From a Linux build host with this repository checked out:

```bash
export CHROMIUMOS_WORKSPACE="$HOME/chromiumos-x6882"
export REPO_JOBS=8
bash scripts/build-chromiumos.sh sync
```

The script initializes the public Google ChromiumOS manifest (`https://chromium.googlesource.com/chromiumos/manifest`, branch `main`), synchronizes the source, and stages `boards/infinix-x6882/overlay` as `src/overlays/overlay-infinix-x6882`.

## Compile ChromiumOS packages

```bash
bash scripts/build-chromiumos.sh packages
```

This compiles the board package set. It does not prove that the device kernel or boot process works.

## Device image gate

```bash
export X6882_KERNEL_SOURCE=/absolute/path/to/full-x6882-linux-kernel-source
export X6882_KERNEL_DEFCONFIG=/absolute/path/to/matching-x6882_defconfig
bash scripts/build-chromiumos.sh image
```

The script deliberately stops unless the supplied kernel path contains a real source tree (`Makefile`, `arch/arm64`, `drivers`), the matching defconfig exists and the X6882-specific kernel/BSP/boot integration has been validated. Passing those structural checks alone does not prove driver, KVM, ABI, bootloader or partition compatibility; those must be ported and tested before flashing.

## Why a normal Actions job does not build the final image

The ChromiumOS source sync and image build require a dedicated Linux environment, privileged chroot setup and much more storage/memory than a standard hosted runner is designed to provide. The GitHub workflow in this repository performs static validation only. Use a prepared build host for full compilation and keep the resulting image and logs as separate build artifacts.
