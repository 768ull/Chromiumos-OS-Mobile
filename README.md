# ChromiumOS Mobile — porte de código aberto para Android

O objetivo é portar componentes reais do ChromiumOS/ChromeOS para uma sessão hospedada pelo Android, não imitar Chromebook com uma Activity genérica. A interface final pretendida é o **Ash original**, com launcher, shelf, status area, configurações, Files e interação por toque/tablet.

## Reunir o código original sem upload manual

O workflow [**Collect ChromiumOS Android Port Sources**](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/collect-port-sources.yml) baixa diretórios originais de Chromium/Ash, Settings, Files, Platform2, Terminal/hterm e a camada X11/Termux ARM64. Ele empacota as fontes em um artefato temporário, sem exigir que você envie arquivos grandes.

## Compilação Android que já passou

O workflow [**Build Android X11 Host Integration**](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949) passou. Ele integrou e compilou o servidor X11 nativo, bibliotecas ARM64 e bootstrap Termux no APK de teste. Esse APK ainda não contém o executável Ash e não foi publicado como versão ChromeOS.

## Compilação do Chromium/Ash ARM64

O workflow [**Build ChromiumOS Ash ARM64 Runtime**](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/build-ash-arm64.yml) tenta buscar o Chromium original e compilar o modo `linux-chromeos` para ARM64 com Ozone/X11. Ele usa um runner gratuito com espaço de disco temporariamente ampliado. O resultado ainda precisa ser confirmado; o tamanho do Chromium pode exceder a capacidade disponível.

## Arquitetura do telefone

Android continua como sistema hospedeiro no Infinix HOT 50 X6882. O kernel Linux, drivers MediaTek/Infinix, HALs e firmware permanecem sendo os originais do telefone. O APK acessará hardware por APIs Android permitidas; não é firmware para gravar no aparelho.

O modo rootless usa userland Termux. Como o binário Chromium/Ash Linux depende de glibc, o plano é executá-lo em Debian ARM64 via PRoot, mantendo o servidor X11 no Android. Ambos compartilham o kernel Android; PRoot não é Crostini e não fornece o sandbox de uma VM.

O modo upstream `linux-chromeos` contém a UI Ash real, mas usa stubs para vários serviços ChromeOS e apresenta o shell por X11; não é um ChromeOS completo. [Documentação oficial do modo Linux/ChromeOS](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md).

## Estado do APK final

Ainda não há APK final do porte. Faltam o binário Ash ARM64, seus recursos e bibliotecas no rootfs Debian, a integração do controlador de sessão com a tela Android e backends reais para os serviços ChromeOS. As Releases antigas `v0.1.x` são protótipos de diagnóstico e não devem ser confundidas com este porte.
