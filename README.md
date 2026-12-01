# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é portar componentes reais do ChromiumOS/ChromeOS para uma sessão hospedada pelo Android, não imitar Chromebook com uma Activity genérica. A interface final pretendida é o Ash original, com launcher, shelf, status area, configurações, Files e interação por toque/tablet.

## Código original sem upload manual

O workflow **Collect ChromiumOS Android Port Sources** baixa diretórios originais de Chromium/Ash, Settings, Files, Platform2, Terminal/hterm e a camada X11/Termux ARM64. Ele empacota as fontes num artefato temporário.

## Camada Android integrada

O aplicativo agora hospeda uma superfície X11 nativa, encaminha toque/teclado e inclui o bootstrap Termux ARM64. Um serviço Android em primeiro plano mantém o AshSessionController ativo; ele instala o runtime Chromium/Ash dentro de Debian ARM64/PRoot e inicia o processo real quando o payload está no APK. O projeto não desenha uma interface de Chromebook substituta.

O teste anterior [Build Android X11 Host Integration](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949) compilou o servidor X11 e o bootstrap. A integração nova da Activity/controlador está passando por nova compilação.

## Compilar o Ash original

O workflow [Build ChromiumOS Ash ARM64 Runtime](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/build-ash-arm64.yml) busca Chromium e tenta compilar o modo linux-chromeos para ARM64 com Ozone/X11, usando um runner público com disco ampliado. A primeira tentativa de checkout foi corrigida e a nova execução está baixando as dependências.

Se esse build terminar em verde, [Build and publish ChromiumOS Ash Android APK](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/build-android-chromeos-apk.yml) baixa o runtime, incorpora-o ao APK, assina V1/V2/V3/V4 usando os Secrets de release e publica uma pré-versão experimental em Releases.

## Limites conhecidos

- O modo linux-chromeos usa Ash real, mas mantém stubs em vários serviços ChromeOS; não equivale a um Chromebook completo.
- O Chrome Linux usa glibc e será executado em Debian ARM64 via PRoot. PRoot compartilha o kernel Android e não oferece o sandbox de uma VM Chromebook.
- A aceleração Mali, áudio, rede, sensores, bateria e integração OEM precisam ser testados no Infinix HOT 50 X6882.
- Nenhum APK final será anunciado como pronto antes da compilação de Ash e do teste de instalação/abertura.

## Fontes upstream
- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- Host Android X11/Termux: https://github.com/orailnoor/DroidDesk
