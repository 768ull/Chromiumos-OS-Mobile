# Construção do porte ChromiumOS/Ash

## Situação real

Os APKs `v0.1.x` já publicados são protótipos antigos de diagnóstico Android. Eles não incluem Chromium/Ash, Files, Settings, Terminal ou runtime Linux e não devem ser usados como versão do porte solicitado.

O workflow `.github/workflows/build-android-apk.yml` foi convertido para **validação dos fontes**. Ele não executa Gradle nem publica APK. Não rode `assembleDebug` ou `assembleRelease` esperando obter o porte: isso recompila o protótipo Android antigo.

## Instruções para o APK

Siga o guia principal: [docs/BUILD_APK.md](BUILD_APK.md).

Ele separa:
- o que pode ser executado agora: checkout e compilação experimental do código Chromium/Ash em Linux;
- o que ainda falta para gerar APK: binário e dependências empacotados, serviço que inicia Ash, ponte gráfica Android, integração de toque/teclado e adaptação dos serviços/Terminal.

## Obter o código original

Em computador Linux de desenvolvimento:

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
