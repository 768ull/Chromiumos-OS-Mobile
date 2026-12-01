# Infinix X6882 native board port

| Item | Target |
|---|---|
| Device | Infinix HOT 50 (X6882) |
| SoC | MediaTek MT6789 / Helio G100 |
| CPU | ARM64, Cortex-A76 + Cortex-A55 |
| GPU | ARM Mali-G57 MC2 |
| Display | 1080 × 2460, touchscreen |
| Board name | `infinix-x6882` |
| ChromiumOS architecture | `arm64` |

This is a native ChromiumOS board port. The target is to boot ChromiumOS directly on the phone; Android is not the host UI and an APK is not the product.

## How the three supplied repositories are used

1. `upstream/maru`: distribution and ChromiumOS build/overlay conventions. Its existing Maru board is not the X6882 board.
2. `upstream/chromiumos`: package and board configuration references. The checked-in overlay is not an X6882 device port.
3. `upstream/overlay-fydetab_duo-openfyde`: ARM64 tablet/touch/BSP organization and ChromiumOS tablet configuration examples. It targets Rockchip RK3588, so its kernel config, device tree and drivers must not be installed on MT6789.

## Native user experience to retain

Build the upstream ChromiumOS desktop and Ash shell: launcher/app list, shelf, status area, quick settings, Files, browser, settings and touch/tablet behaviors. Do not replace them with an Android launcher. Keep Crosh and the ChromeOS Terminal entry point. Keep the Linux/Portage host environment and add Crostini components only when the device kernel can provide a supported virtualization backend.

## Current engineering state

- Board overlay skeleton: added in `overlay/`.
- ChromiumOS public manifest/build flow: scripted in `scripts/build-chromiumos.sh`.
- Linux/Crostini component plan: `docs/LINUX_AND_TERMINAL.md`.
- Kernel source and boot integration: blocked; see `KERNEL_PORT_STATUS.md`.

A successful generic ARM64 package build is not proof that the phone can boot. Do not flash a generic image to the X6882.
