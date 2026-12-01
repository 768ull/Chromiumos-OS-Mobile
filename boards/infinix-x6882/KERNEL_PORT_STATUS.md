# X6882 kernel and boot-chain status

## Confirmed hardware data

The X6882 LineageOS device tree identifies an ARM64 MediaTek MT6789 / Helio G100 platform with Cortex-A76/A55 CPU variants and Mali-G57 MC2 graphics. Its `BoardConfig.mk` is an Android build configuration: Android boot header v4, Android dynamic partitions, Android AVB and Android vendor/ramdisk module lists. These settings are not a ChromiumOS board config and cannot be copied verbatim.

The X6882 kernel fork at `X6882-build/device_infinix_X6882-kernel`, branch `lineage-23.0`, was inspected. Its top-level payload contains:
- `Image.gz`
- `dtb/mt6789.dtb`
- `dtbo.img`
- prebuilt modules in `ramdisk/` and `vendor_dlkm/`
- `kernel-headers/`

The inspected X6882 tree contains no kernel `.c` files, no device defconfig and no complete kernel build tree. These prebuilts are valuable hardware evidence, but not source from which to rebuild or reconfigure the X6882 kernel.

## Additional source lead: Android Common Kernel GKI

The community project `https://github.com/riza220201/itel-rs4-kernel` provides build tooling for a Google Android Common Kernel `android12-5.10-lts` source submodule. Its `sources.lock` pins the GKI source at `694b971462ebbf56801d9254362df6552e09c68f` (5.10.272). Its release notes say testers have reported booting its AnyKernel3 kernel on other MT6789 devices including X6882.

Important limitations:
- its documented stock config, KMI CRC (`0x7c24b32d`) and full module compatibility gate are for the Itel RS4, not X6882;
- it asks a new device porter to extract that device's stock kernel config and measure its own vendor-module KMI;
- its Android boot/AnyKernel3 packaging does not provide a ChromiumOS boot image, ChromeOS driver integration or validated X6882 recovery.

Treat it as a possible GKI source/build reference only. Do not copy its RS4 config, KMI value, ramdisk or boot image into this project.

## Manufacturer GPL source availability

The official Infinix open-source portal inspected during this work listed MT6769, MT6878 and MT6897 projects but did not list MT6789/X6882. The exact corresponding kernel source for the installed X6882 firmware remains an outstanding source requirement.

## Required before a device-bootable ChromiumOS image

1. Obtain the complete matching X6882 kernel source, or establish that the pinned Android Common GKI source plus the exact X6882 vendor modules is a supported build path. Obtain the X6882 stock config/defconfig and exact kernel build identity.
2. Measure the KMI/module ABI against the X6882's own stock `vendor_dlkm` modules. Never reuse the Itel RS4 CRC as an X6882 value.
3. Identify X6882 DTBs/DTBOs, module load order, firmware files and proprietary vendor components. Verify redistribution rights for every binary blob.
4. Port kernel configuration, drivers, firmware loading and userspace interfaces to ChromiumOS. Android HALs and init scripts do not become ChromeOS drivers automatically.
5. Validate graphics/display (DRM/KMS), touch/input, audio, camera, Wi-Fi, Bluetooth, modem, sensors, battery/charging, USB, storage and suspend/resume.
6. Enable and test ARM64 KVM or a supported MediaTek virtualization backend before promising Crostini VM support. If unavailable, preserve native Linux/Portage and label any non-VM Linux environment accurately.
7. Validate the boot chain, partition map, verified boot/rollback state, recovery and an unbrick path on a test device before generating any flashable package.

See `DEVICE_SOURCES.md` for source and branch pins. The `PORT_READY` gate must remain absent until all above pieces are proven on the X6882.
