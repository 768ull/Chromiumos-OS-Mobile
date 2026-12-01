# Construção do porte ChromiumOS/Ash

## Estado atual
Os APKs `v0.1.x` já publicados são protótipos antigos de diagnóstico Android. Eles não incluem Chromium/Ash, Files, Settings, Terminal ou runtime Linux e não devem ser usados como versão do porte solicitado.

O workflow `.github/workflows/build-android-apk.yml` agora apenas valida os scripts e documentos do porte. Ele não compila nem publica um APK genérico.

## Obter o código original
No computador Linux de desenvolvimento, com espaço em disco e RAM adequados:

```bash
bash scripts/fetch_chromium_ash.sh
bash scripts/build_chromium_ash_arm64.sh
bash scripts/fetch_chromeos_platform_sources.sh
```

O primeiro resultado exigido é o binário original `chrome` contendo Ash, compilado para ARM64 e confirmado como ELF AArch64. A configuração de cross-build é experimental e precisa ser validada com o toolchain/sysroot upstream atual.

## Executar uma prova de Ash
`scripts/run_chromium_ash.sh` exige um binário funcional e um servidor X11/Xwayland (`DISPLAY`). A ponte gráfica Android ainda não está implementada. Não é um APK pronto para o telefone.

## Quando publicar APK
Só criar Release depois de o APK hospedar e iniciar a sessão Ash real no X6882, com assets/bibliotecas do Chromium e ponte de display/input. O runtime será muito maior que os APKs anteriores, e pode ser distribuído como pacote verificável separado do APK hospedeiro.