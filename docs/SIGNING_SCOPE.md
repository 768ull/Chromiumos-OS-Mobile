# Signing scope

The Android keystore secrets previously configured in GitHub Actions are for APK signing only. They do not sign a bootable ChromiumOS disk image, kernel, firmware or Android/ChromeOS verified-boot metadata.

A native ChromiumOS image uses its own image/boot signing and verification chain. Do not put the Android APK keystore into the board overlay or reuse it as a boot key. Device boot signing, AVB/verified-boot metadata, rollback protection and recovery keys must be designed for the X6882 boot chain after the actual partition layout is known.
