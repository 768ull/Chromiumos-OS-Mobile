# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é usar o código original do ChromiumOS/ChromeOS, não imitar Chromebook com uma Activity genérica. O shell alvo é o **Ash original**, com launcher, shelf, status area, configurações, Files e interface de toque/tablet.

## Fontes originais sem upload manual

O workflow **Collect ChromiumOS Android Port Sources** baixa os diretórios originais e publica um artefato temporário. Abra [Actions → Collect ChromiumOS Android Port Sources](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/collect-port-sources.yml). O bundle ampliado foi gerado com sucesso: 69 MB compactados, incluindo Chromium/Ash, Platform2, Terminal/hterm e a camada Android X11/Termux.

## Integração Android já compilada

O backend nativo X11 foi importado a partir do DroidDesk/Termux:X11, fixado no commit `5dd59ff861cea6995c84d1909e2935f3900e1e37`. O módulo Android agora tem Kotlin, AIDL, o serviço X11 em processo separado, a SurfaceView que será usada para exibir Ash, encaminhamento de toque/teclado e bibliotecas ARM64.

O teste [Build Android X11 Host Integration](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46608896204) passou. O APK de teste compilou com 7,7 MB e o workflow confirmou `libXlorie.so` e `libproot.so` no pacote. **Esse APK de teste não é a versão ChromeOS** e não foi publicado como versão para instalar: o binário Ash ainda não está integrado.

## Próximas partes

- Binário Chromium/Ash ARM64 e recursos/bibliotecas necessários.
- Userland Termux ARM64 e opção Debian/PRoot, ligados ao controlador de sessão.
- Serviços ChromeOS/D-Bus adaptados para Android.
- Terminal/hterm original conectado ao shell Linux real.
- Settings e Files originais conectados aos serviços disponíveis.
- Testes de GPU, áudio, rede, toque, armazenamento e energia no telefone.

## Fontes upstream

- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- Host Android X11/Termux: https://github.com/orailnoor/DroidDesk

## Arquitetura do telefone

Android continua como sistema hospedeiro. O kernel Linux, drivers MediaTek/Infinix, HALs e firmware permanecem sendo os originais do telefone. O APK acessa o hardware por APIs Android permitidas; não é firmware para gravar no aparelho.

O modo rootless do DroidDesk usa userland Termux nativo; Debian glibc via PRoot é opcional quando necessário. Ambos compartilham o kernel Android e não são Crostini. A virtualização KVM/GenieZone no MT6789 ainda precisa ser comprovada.

O modo upstream `linux-chromeos` contém a UI Ash, mas usa stubs para diversos serviços e apresenta o shell por X11; não é um ChromeOS completo. [Documentação oficial do modo Linux/ChromeOS](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md).

## Build completo do Chromium

O checkout e build completos do Chromium exigem muito mais espaço que o runner gratuito padrão do GitHub. Os workflows gratuitos já conseguem coletar fontes selecionadas e compilar a camada Android X11; eles ainda não conseguem produzir por si só o binário Chromium/Ash ARM64 completo.
