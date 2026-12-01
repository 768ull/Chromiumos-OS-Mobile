# X6882 device source references

These are additional device-specific references for the Infinix HOT 50 (X6882). They are not part of the three ChromiumOS source copies.

## Android/LineageOS device sources

The local manifest in `https://github.com/X6882-build/local_manifest` (branch `lineage-24.0`) pins these project paths:

| Project | Build branch | Path in Android source | Use |
|---|---|---|---|
| https://github.com/X6882-build/device_infinix_X6882-2 | `lineage-24.0-rebase` | `device/infinix/X6882` | Android device tree / BoardConfig |
| https://github.com/javas-prjkt/vendor_infinix_X6882 | `lineage-24.0` | `vendor/infinix/X6882` | Vendor blobs and Android vendor integration; verify redistribution rights |
| https://github.com/javas-prjkt/device_infinix_X6882-kernel | `lineage-23.0` | `device/infinix/X6882-kernel` | Prebuilt Image.gz, DTB/DTBO, modules and kernel headers; not full kernel source |
| https://github.com/X6882-build/android_hardware_mediateklos | `lineage-24.0` | `hardware/mediatek` | Android MediaTek hardware reference |
| https://github.com/MillenniumOSS/android_device_mediatek_sepolicy_vndr | `seventeen` | `device/mediatek/sepolicy_vndr` | Android vendor SELinux policy reference |

The device and kernel branches differ. Keep those pins visible; do not combine moving default branches or assume Android init/HAL files are ChromiumOS equivalents.

## Additional GKI kernel-build reference

- Project: https://github.com/riza220201/itel-rs4-kernel
- Reference source: Google Android Common Kernel `android12-5.10-lts`
- The project's pinned `sources.lock` lists common commit `694b971462ebbf56801d9254362df6552e09c68f` (5.10.272).
- Its release notes report community testing on other MT6789 devices, including the X6882, but its ABI/KMI gate is built against the Itel RS4 modules, not this Infinix phone.

This is a useful GKI build recipe, not proof that its kernel or config is compatible with X6882, and not a ChromiumOS kernel port. The X6882's own boot image/config, module KMI, DTB and all vendor modules still need to be checked.

## Manufacturer source portal

The official Infinix open-source portal currently lists projects for MT6769, MT6878 and MT6897, but the page inspected did not list MT6789/X6882. Keep checking the portal or request the exact GPL kernel source for the X6882 firmware build.

https://opensource.dev.infinixmobility.com/
