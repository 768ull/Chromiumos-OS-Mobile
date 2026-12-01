# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é usar o código original do ChromiumOS/ChromeOS, não imitar a interface com uma Activity Android. O shell alvo é o **Ash original**, com launcher, shelf, status area, configurações e UI de toque/tablet.

## Criar o APK

Consulte **[Instruções para gerar o APK](docs/BUILD_APK.md)**. Importante: o APK verdadeiro ainda está bloqueado porque a ponte gráfica Android/Ash e o runtime não foram integrados. O workflow disponível valida os fontes, mas não gera um APK; não use as Releases antigas, que eram protótipos genéricos.

## Sobre os APKs anteriores

As Releases `v0.1.x` eram protótipos Android de diagnóstico: não continham Chromium, Ash, Files, Settings, Terminal nem Linux. Não são o porte solicitado. A publicação automática desses APKs genéricos foi interrompida. Uma nova Release só será criada quando o APK iniciar a sessão Ash real.

## Fontes upstream
- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS manifest: https://chromium.googlesource.com/chromiumos/manifest.git
- Serviços Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- crosvm: https://github.com/crosvm/crosvm

## Arquitetura

Android 14 continua como hospedeiro no Infinix HOT 50 X6882: kernel, drivers MediaTek/Infinix, HALs e firmware permanecem sob controle do Android. O primeiro alvo é compilar Chromium com `target_os="chromeos"` para ARM64. O modo oficial `linux-chromeos` inclui a UI Ash original, mas tem stubs para vários serviços e mostra a sessão numa janela X11. A ponte gráfica para Android e os adaptadores de serviços ainda precisam ser feitos.

PRoot compartilha o kernel Android, mas não é Crostini. Crostini depende de crosvm/KVM, Termina, Concierge, Cicerone, Tremplin e Garcon; virtualização no MT6789 ainda não foi comprovada.

## Os snapshots antigos
- `768ull/chromiumos` é overlay antigo de builds especiais, não o Chromium principal.
- Maru é distribuição/overlay antiga com referências R80/AMD64.
- FydeTab Duo é um board RK3588; seus drivers não servem no MT6789.

## Construção
- [Instruções para gerar o APK](docs/BUILD_APK.md)
- [Buscar e compilar Ash ARM64](source/README.md)
- [Mapa dos componentes upstream](source/UPSTREAM_COMPONENTS.md)
- [Arquitetura do porte](docs/CHROMEOS_ANDROID_PORT.md)
- [Status real](docs/IMPLEMENTATION_STATUS.md)

Não é firmware para gravar no aparelho. É porte de componentes ChromiumOS reais para uma sessão hospedada pelo Android.
