# Referência do kernel X6882 — não utilizado como kernel APK

## Relação com a arquitetura atual

O projeto foi redirecionado para um APK Android hospedeiro. Portanto, a ausência de uma árvore de kernel X6882 recompilável **não impede a primeira versão do aplicativo**: o telefone já inicializa o kernel Android do fabricante, que continua controlando o hardware. O APK não compila, troca ou instala esse kernel.

As informações abaixo ficam preservadas como referência técnica. Elas só seriam necessárias para um projeto separado de firmware/boot nativo, que não é o objetivo atual.

## Confirmed hardware data

The X6882 LineageOS device tree identifies an ARM64 MediaTek MT6789 / Helio G100 platform with Cortex-A76/A55 CPU variants and Mali-G57 MC2 graphics. Its `BoardConfig.mk` is an Android build configuration: Android boot header v4, Android dynamic partitions, Android AVB and Android vendor/ramdisk module lists. These settings are not a ChromiumOS board config and cannot be copied verbatim.

The X6882 kernel fork at `X6882-build/device_infinix_X6882-kernel`, branch `lineage-23.0`, was inspected. Its top-level payload contains:
- `Image.gz`
- `dtb/mt6789.dtb`
- `dtbo.img`
- prebuilt modules in `ramdisk/` and `vendor_dlkm/`
- `kernel-headers/`

The inspected X6882 tree contains no kernel `.c` files, no device defconfig and no complete kernel build tree. These prebuilts are hardware evidence, but not source from which to rebuild/reconfigure the X6882 kernel.

## Additional source lead: Android Common Kernel GKI

The community project `https://github.com/riza220201/itel-rs4-kernel` provides build tooling for a Google Android Common Kernel `android12-5.10-lts` source submodule. Its `sources.lock` pins the GKI source at `694b971462ebbf56801d9254362df6552e09c68f` (5.10.272). Its release notes say testers have reported booting its AnyKernel3 kernel on other MT6789 devices including X6882.

Important limitations:
- its documented stock config, KMI CRC (`0x7c24b32d`) and full module compatibility gate are for the Itel RS4, not X6882;
- its Android boot/AnyKernel3 packaging does not provide a ChromiumOS boot image or validated X6882 recovery.

Treat it as a research lead only. Do not copy the RS4 config, KMI value, ramdisk or boot image into this APK project.

## Manufacturer GPL source availability

The official Infinix open-source portal inspected during the earlier kernel research did not list MT6789/X6882 at that time. The exact corresponding kernel source for the installed X6882 firmware remains an outstanding source requirement for any future native firmware work.

## If a separate native firmware port is ever resumed

It would require exact X6882 kernel source/config, vendor-module KMI validation, DTB/DTBO and firmware verification, display/touch/audio/camera/network/sensor/power driver work, virtualization validation, boot-chain/recovery design and device testing. None of those firmware changes belongs inside an ordinary Android APK.

See `DEVICE_SOURCES.md` for source and branch pins. Do not create `PORT_READY` or flash a generic image as part of the current APK project.
