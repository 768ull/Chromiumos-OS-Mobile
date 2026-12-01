# Read-only X6882 hardware inventory

Before designing the final device kernel, collect facts from the exact phone/firmware being ported. This helper uses ADB and intentionally avoids a full `getprop` dump, IMEI, Android ID, accounts, contacts and user files.

On a Linux build computer:
1. Enable USB debugging on the X6882 and connect it by USB.
2. Install Android platform-tools (`adb`).
3. From this repository run:

```bash
bash scripts/collect-x6882-facts.sh
```

The script writes `build-info/x6882-device-facts/device-facts.txt` and, only when readable without root, `kernel-config.gz`. Inspect the output before sharing it. Some fields may be unavailable on production firmware.

The most useful facts are the exact kernel release, DT compatible strings, partition names, module list, boot slot/verified-boot state and (if exported by the kernel) its config. This inventory does not unlock the bootloader, change partitions or flash anything.
