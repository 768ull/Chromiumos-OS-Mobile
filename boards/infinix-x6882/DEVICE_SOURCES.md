# X6882 device source references

These repositories are additional device-specific references for the Infinix HOT 50 (X6882). They were not part of the three ChromiumOS source copies.

| Source | Branch inspected | Use |
|---|---|---|
| https://github.com/X6882-build/device_infinix_X6882 | `lineage-24.0` | Android device tree / BoardConfig; confirms ARM64, Cortex-A76 and MT6789 platform values |
| https://github.com/X6882-build/device_infinix_X6882-kernel | `lineage-23.0` | Prebuilt Image.gz, DTB/DTBO, modules and kernel headers; not complete kernel source |
| https://github.com/X6882-build/vendor_infinix_X6882 | `lineage-24.0` | Vendor blobs and Android vendor integration references; verify license/redistribution rights before use |
| https://github.com/X6882-build/hardware_transsion | default branch | Transsion/MediaTek Android hardware code reference only |

Branches are recorded explicitly because the device tree and kernel repositories currently use different LineageOS branch names. Do not silently combine mismatched revisions or assume Android vendor files are compatible with ChromiumOS.
