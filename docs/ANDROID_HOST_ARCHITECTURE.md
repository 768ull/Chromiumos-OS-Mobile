# Arquitetura correta: Android como hospedeiro

## Decisão de arquitetura

O produto será um APK Android. O Android 14 continua inicializado no Infinix HOT 50 e mantém o próprio kernel Linux, os drivers MediaTek/Infinix, HAL, gerenciamento de energia e serviços de hardware. O aplicativo não é um firmware e não pode substituir o kernel do telefone.

Essa escolha preserva os componentes do aparelho que já funcionam no Android: touchscreen, GPU, áudio, câmera, Wi-Fi, Bluetooth, sensores, modem, bateria, USB e armazenamento. O APK usa as APIs Android para acessar esses recursos conforme permissões e políticas do sistema.

## O que fica no host e o que fica no convidado

| Recurso | Responsável |
|---|---|
| Kernel em execução e módulos OEM | Android |
| Driver Mali/MediaTek, display, toque e energia | Android + HAL/vendor |
| Permissões, câmera, microfone, rede e armazenamento | Android |
| UI de gerenciamento e ponte de entrada/saída | APK |
| Root filesystem Linux ARM64 | Ambiente convidado |
| Shell, pacotes e aplicações Linux | Convidado |
| UI ChromiumOS/Ash | Chromium construído para o modo Linux/ChromeOS, quando validado |
| Drivers virtuais do convidado | Backend de VM e kernel convidado |

O guest não recebe automaticamente os módulos do Android, o HAL da Infinix ou acesso direto à GPU Mali. Para usar hardware, o aplicativo precisa de uma ponte explícita por APIs Android ou dispositivos virtuais suportados.

## Backends e limitações

A análise inicial do X6882 está registrada em [Seleção do backend](BACKEND_SELECTION.md). O plano começa por Linux ARM64 rootless, compartilhando o kernel Android, e só considera VM acelerada se o aparelho realmente disponibilizar KVM/GenieZone ao aplicativo. Um projeto de VM de terceiros não é automaticamente compatível com o MT6789.

### Android Virtualization Framework (AVF)

O AVF existe em algumas versões/dispositivos Android 14+, mas suas APIs Java de gerenciamento de VM são APIs de sistema e requerem `android.permission.MANAGE_VIRTUAL_MACHINE`. A documentação AOSP informa que essa permissão é restrita: no Android 14, disponível a apps privilegiados; no Android 15, a apps pré-instalados, com concessão via ADB mencionada apenas para desenvolvimento. Portanto, um APK comum não pode assumir que poderá usar AVF. Consulte a [documentação AOSP do AVF](https://android.googlesource.com/platform/packages/modules/Virtualization/+/HEAD/libs/framework-virtualization/README.md).

### KVM ou MediaTek GenieZone

O projeto detecta apenas a presença e as permissões aparentes de `/dev/kvm`, `/dev/gzvm` e `/dev/vhost-vsock`. Isso não é um teste de criação de VM. O nó pode estar ausente, sem permissão, bloqueado pelo SELinux ou depender de serviços do fabricante. Somente um teste real com o X6882 pode aprovar esse backend.

### Fallback sem VM

Um container rootless/PRoot pode ser investigado como alternativa, mas compartilha o kernel Android e não fornece o isolamento de uma VM. Não pode ser rotulado como Crostini ou como uma instalação completa de ChromiumOS. Emulação por software pode ser lenta e não deve ser escolhida sem medição.

## Como obter a interface ChromiumOS

A documentação do Chromium descreve o modo `linux-chromeos`: a interface ChromeOS/Ash pode ser compilada para Linux e exibida em uma única janela X11, mas serviços do sistema como energia e Bluetooth são substituídos por stubs. É uma rota experimental para a interface, não uma imagem completa do ChromeOS.

A própria documentação informa que o build precisa de OpenGL funcional; há opções de composição por software, mas o fallback SwiftShader é lento. Também documenta `--ash-debug-shortcuts` para testar o modo tablet (atalho Ctrl+Alt+Shift+T no ambiente Linux-ChromeOS) e `--ash-host-window-bounds` para telas virtuais. Isso serve como referência para a sessão gráfica; ainda será necessário implementar a ponte Android de toque, teclado, mouse e vídeo e validar o comportamento no X6882. Consulte [Chrome OS Build Instructions](https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md).

Plano para o projeto:

1. Construir e testar uma sessão Linux ARM64 mínima no X6882.
2. Implementar e validar o backend real (VM acelerada, se liberada pelo aparelho; alternativa rootless apenas com limitações descritas).
3. Integrar transporte de tela e entrada com a Activity Android.
4. Construir a UI ChromiumOS/Ash no modo Linux compatível e iniciar a sessão em janela/sessão gráfica.
5. Integrar gradualmente teclado, mouse, toque, clipboard, áudio, rede, arquivos e tela externa.
6. Só então habilitar “Iniciar ambiente” e distribuir o APK com a imagem convidada como download/instalação separada.

## O que o APK não fará

- Não dará boot no ChromiumOS como firmware do telefone.
- Não substituirá o Android nem o launcher do sistema.
- Não instalará drivers de kernel no telefone.
- Não desbloqueará bootloader nem gravará partições.
- Não prometerá Google Play/ARC, Crostini completo ou aceleração GPU sem implementação e testes correspondentes.

Essa arquitetura é a forma de manter os drivers e componentes originais do telefone funcionando: eles continuam no Android, enquanto o APK hospeda e conecta o ambiente convidado.
