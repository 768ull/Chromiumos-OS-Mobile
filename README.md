# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é usar o código original do ChromiumOS/ChromeOS, não imitar a interface com uma Activity Android. O shell alvo é o **Ash original**, com launcher, shelf, status area, configurações e UI de toque/tablet.

## Reunir o código original sem upload manual

Abra **[Actions → Collect ChromiumOS Android Port Sources](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/collect-port-sources.yml)** e toque em **Run workflow**. O GitHub baixa os diretórios originais selecionados e publica o artefato `chromiumos-android-port-sources`.

O mapa dos componentes está em [source/ANDROID_PORT_COMPONENTS.md](source/ANDROID_PORT_COMPONENTS.md) e as instruções para construir o APK estão em [docs/BUILD_APK.md](docs/BUILD_APK.md).

## O que está sendo reunido

- **Chromium/Ash original:** launcher, shelf, status area, janela e interface ChromeOS.
- **Settings e Files:** diretórios originais upstream dentro do Chromium.
- **Terminal/hterm e Crosh:** repositório libapps e Platform2.
- **Serviços ChromeOS:** System API, shill, power_manager, cros-disks e Sommelier.
- **Host Android ARM64:** componentes X11/PRoot do DroidDesk, usados apenas como base de tela/entrada; não como desktop final. Licença GPL-3.0, com avisos individuais preservados.

## Estado verdadeiro do APK

As Releases `v0.1.x` anteriores eram protótipos de diagnóstico Android. Não continham Chromium/Ash, Files, Settings, Terminal nem runtime Linux. Não são o porte solicitado.

O workflow de validação confere os arquivos; o workflow de coleta produz um pacote de fontes. **Nenhum dos dois gera ainda o APK final.** O próximo trabalho de integração é trazer a camada X11/entrada para o módulo Android e conectá-la ao binário Ash ARM64 real, com assets e backends funcionais.

## Fontes upstream

- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- Host Android X11/PRoot (GPL-3.0): https://github.com/orailnoor/DroidDesk

## Arquitetura do telefone

Android continua como sistema hospedeiro no Infinix HOT 50 X6882. O kernel Linux, os drivers MediaTek/Infinix, HALs e firmware continuam sendo os originais do Android. O APK acessará o hardware por APIs Android permitidas. Não é firmware para gravar no aparelho.

PRoot compartilha o kernel Android, mas não é Crostini. A virtualização KVM/GenieZone no MT6789 ainda precisa ser comprovada. O modo upstream `linux-chromeos` contém a UI Ash, mas usa stubs para diversos serviços e apresenta o shell por X11; não é um ChromeOS completo.

## Compilação do Chromium

O checkout e o build completos do Chromium exigem um ambiente Linux com muito mais armazenamento do que o runner gratuito padrão do GitHub. Por isso, o workflow gratuito coleta componentes selecionados; ele não finge compilar o Chromium completo em um runner insuficiente.
