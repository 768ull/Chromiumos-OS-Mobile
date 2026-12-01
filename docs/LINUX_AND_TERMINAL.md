# Linux environment, applications and Terminal

Linux is not being removed. ChromiumOS itself is a Linux-based system with a Gentoo/Portage package environment. The port must retain that base and the upstream command-line tooling.

## Native host environment

- Linux kernel and ChromiumOS userspace remain the operating system foundation.
- Portage/`emerge` is the native system package manager for ChromiumOS packages.
- Crosh is the ChromeOS command shell.
- The ChromeOS Terminal app is the user entry point for the Linux development environment.

## Linux desktop applications

The intended Chromebook-style environment is Crostini:

`Terminal → Concierge/Cicerone → crosvm → Termina VM → LXD container → Linux applications`

Upstream components include:
- `chromeos-base/crosvm`
- `chromeos-base/vm_host_tools` (Concierge/Cicerone and host orchestration)
- `chromeos-base/crostini_client`
- `chromeos-base/vm_guest_tools`
- `chromeos-base/sommelier`
- `chromeos-base/termina_container_tools`
- Termina and its container guest tools

The architecture uses a VM for isolation, with a Linux container inside it. On ARM64, the guest must be built for ARM64; x86-only binaries do not become ARM binaries automatically. The X6882 port must provide a working KVM or supported MediaTek virtualization backend before Crostini is advertised as functional.

## File/package formats

- `.deb`: first-class target for the Debian Linux container, installed with `apt` inside the container.
- `.tar.gz` / source archives: can be unpacked and built in the Linux environment when dependencies and CPU architecture match.
- `.AppImage`, Flatpak and RPM: possible only when their required runtime, FUSE/portals or a suitable guest distro are installed; not guaranteed by the base port.
- Chromium extensions (`.crx`) and Progressive Web Apps: handled by the Chromium browser and ChromeOS app integration.
- ChromeOS system packages: built/installed through the ChromiumOS Portage/eBuild pipeline, not by double-clicking a Debian package on the host.

Android APK / Google Play support is a separate runtime (ARC/ARCVM) and is not assumed here. Public ChromiumOS source alone does not provide every proprietary Google Play service or licensing component.

## What this port must not do

Do not replace Terminal with a fake prompt running `/system/bin/sh`. Do not launch Linux apps in an Android WebView. Do not remove Portage, crosvm, Termina, Crostini orchestration or the native ChromeOS Files/desktop integration to make an APK smaller.
