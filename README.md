# ChromiumOS Mobile — Infinix HOT 50 (X6882)

**A native, bootable ChromiumOS port for the Infinix HOT 50 (X6882). This is not an Android launcher or an APK-based imitation.**

The system is based on the public ChromiumOS source tree and preserves its native Linux/Gentoo base, ChromeOS desktop shell, launcher, shelf, system tray, settings, Files app, browser and command-line tools. The initial hardware target is the Infinix X6882 (MediaTek MT6789 / ARM64).

## What this repository is building

- A ChromiumOS board target named `infinix-x6882`.
- A device-specific Linux kernel/BSP port for the X6882, using its actual display, touchscreen, GPU, audio, camera, Wi-Fi, Bluetooth, sensors, storage and power hardware.
- The original ChromiumOS/Ash interface: desktop, app launcher, shelf/taskbar, status area, quick settings and tablet/touch interaction. These are to be built from upstream ChromiumOS, not recreated in an Android activity.
- The native Linux/Gentoo/Portage environment.
- Crostini-style Linux applications: crosvm, Termina, Concierge/Cicerone, LXD/container guest tools, Sommelier and Garcon. This depends on working ARM64 virtualization and the required kernel features.
- Crosh and the native ChromeOS Terminal experience.
- Chromebook web apps and Chromium extensions. Linux `.deb` applications are intended to run inside the Debian Linux container; other formats depend on the guest distribution and runtime.

## Source code

The official public ChromiumOS source is synchronized from:

`https://chromium.googlesource.com/chromiumos/manifest`

The three user-maintained source copies are retained under `upstream/`:
- `768ull/maru` — Maru distribution overlay/build conventions.
- `768ull/chromiumos` — ChromiumOS package, kernel and board overlay references.
- `768ull/overlay-fydetab_duo-openfyde` — ARM64 tablet/touch/BSP reference. Its Rockchip-specific kernel and drivers are **not** copied to the MediaTek phone.

Device-specific Android/LineageOS reference sources for X6882 are recorded in `boards/infinix-x6882/DEVICE_SOURCES.md`. They are a hardware reference, not a drop-in ChromiumOS BSP.

## Important port status

The public X6882 kernel repository currently exposes a prebuilt `Image.gz`, DTB/DTBO and prebuilt modules/headers, but the inspected tree does not contain the complete Linux kernel source or a device defconfig. A working ChromiumOS kernel/BSP cannot be honestly claimed until those sources and the required adaptations are available.

For that reason, this repository distinguishes between source sync, package compilation and a **device-bootable image**. The image build is guarded and will stop rather than publish a generic ARM64 image as if it could boot the phone.

## Build

ChromiumOS requires a dedicated x86_64 Linux build host, sudo access, `repo`/depot_tools, substantial memory, storage and a reliable network connection. The official developer guide currently documents Ubuntu 20.04 as its supported host environment and notes that ChromiumOS builds require many GB of RAM.

See:
- [Native port status](boards/infinix-x6882/README.md)
- [Kernel/BSP blocker](boards/infinix-x6882/KERNEL_PORT_STATUS.md)
- [Linux applications and Terminal](docs/LINUX_AND_TERMINAL.md)
- [Build instructions](docs/BUILDING_NATIVE_IMAGE.md)

Run static checks with `scripts/validate-port.sh`. Use `scripts/build-chromiumos.sh sync` to sync the public ChromiumOS sources and stage this board overlay. Do not flash any image until the device-specific kernel, partition layout, boot chain and recovery procedure have been validated.

## Licensing and naming

This is an independent community port based on public ChromiumOS code and separately licensed upstream sources. It is not an official Google, Chromium, ChromeOS, Infinix or MediaTek product. Preserve every upstream license and copyright notice. Google ChromeOS includes proprietary additions that are not part of the public ChromiumOS source tree; this project targets the open-source ChromiumOS codebase.
