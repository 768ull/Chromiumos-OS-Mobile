# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é usar o código original do ChromiumOS/ChromeOS, não imitar a interface com uma Activity Android. O shell alvo é o **Ash original**, com launcher, shelf, status area, configurações e UI de toque/tablet.

## Coletar o código original sem upload manual

O workflow **Collect ChromiumOS Android Port Sources** roda automaticamente quando o coletor de fontes é alterado. Também pode ser iniciado em [Actions → Collect ChromiumOS Android Port Sources](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/collect-port-sources.yml), usando **Run workflow**. O GitHub baixa os diretórios originais e publica o artefato `chromiumos-android-port-sources`.

O mapa dos componentes está em [source/ANDROID_PORT_COMPONENTS.md](source/ANDROID_PORT_COMPONENTS.md) e as instruções para construir o APK estão em [docs/BUILD_APK.md](docs/BUILD_APK.md).

## O que está sendo reunido

- **Chromium/Ash original:** launcher, shelf, status area, gerenciamento de janelas e interface ChromeOS.
- **Settings e Files:** diretórios originais upstream dentro do Chromium.
- **Terminal/hterm e Crosh:** repositório libapps e Platform2.
- **Serviços ChromeOS:** System API, shill, power_manager, cros-disks e Sommelier.
- **Host Android ARM64:** servidor X11/input, bootstrap Termux e fontes de runtime do DroidDesk. Essa base serve para renderizar e hospedar o Ash, não para substituir sua interface. Preservar GPL-3.0, GPL-2.0 e avisos de terceiros.

## Estado verdadeiro do APK

As Releases `v0.1.x` anteriores eram protótipos de diagnóstico Android. Não continham Chromium/Ash, Files, Settings, Terminal nem runtime Linux. Não são o porte solicitado.

O workflow de validação confere os arquivos; o workflow de coleta produz um pacote de fontes. **Nenhum dos dois gera ainda o APK final.** A integração do servidor X11 e do userland Android é a base de hospedagem; ainda precisamos conectar o binário Ash ARM64 real, seus assets e os serviços com backends funcionais.

## Fontes upstream

- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- Host Android X11/Termux: https://github.com/orailnoor/DroidDesk

## Arquitetura do telefone

Android continua como sistema hospedeiro no Infinix HOT 50 X6882. O kernel Linux, os drivers MediaTek/Infinix, HALs e firmware continuam sendo os originais do Android. O APK acessará o hardware por APIs Android permitidas. Não é firmware para gravar no aparelho.

O modo rootless do DroidDesk usa userland Termux nativo; Debian glibc via PRoot é uma opção separada quando necessária. Ambos compartilham o kernel Android e não são Crostini. A virtualização KVM/GenieZone no MT6789 ainda precisa ser comprovada.

O modo upstream `linux-chromeos` contém a UI Ash, mas usa stubs para diversos serviços e apresenta o shell por X11; não é um ChromeOS completo. [Documentação oficial do modo Linux/ChromeOS](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md).

## Compilação do Chromium

O checkout e o build completos do Chromium exigem muito mais armazenamento do que o runner gratuito padrão do GitHub. O workflow gratuito coleta componentes selecionados; ele não finge compilar o Chromium completo em um runner insuficiente.
