# Seleção do backend no Infinix HOT 50 X6882

## Conclusão provisória

O caminho inicial mais realista para um APK comum é provar um **ambiente Linux ARM64 rootless**, compartilhando o kernel Android. VM acelerada fica como alternativa experimental, não como requisito presumido.

## Evidência disponível

- O alvo é MediaTek MT6789 / Helio G100. O diagnóstico do próprio APK deverá confirmar o SoC, ABI, firmware e permissões no aparelho real.
- O Android Virtualization Framework usa APIs de sistema e uma permissão restrita; um APK de terceiros não pode depender dele como se fosse API pública normal. AOSP: [AVF framework API](https://android.googlesource.com/platform/packages/modules/Virtualization/+/HEAD/libs/framework-virtualization/README.md).
- O projeto comunitário [DroidVM](https://github.com/Droid-VM/droidvm) lista QEMU/crosvm com Gunyah, GenieZone e KVM, mas informa que exige root e, para MediaTek, lista Dimensity 9000 ou superior com GenieZone habilitado. O MT6789 não aparece entre os SoCs MediaTek suportados publicados. Isso não prova que GenieZone inexista no aparelho, mas impede tratar DroidVM como backend compatível pronto.
- A existência de `/dev/kvm` ou `/dev/gzvm` não garante que o UID do APK possa abrir o dispositivo. Permissões Unix, SELinux, serviços do fabricante e suporte do kernel também contam.

## Plano por ordem

1. **Rootless/PRoot primeiro:** instalar um userland Linux ARM64 em armazenamento privado do app e executar shell/pacotes sobre o kernel Android. Validar ptrace, syscalls, rede, armazenamento e limites de SELinux no X6882.
2. **Display e entrada:** provar uma sessão gráfica Linux com superfície nativa Android, ponte de toque/teclado/mouse e clipboard. Não usar WebView como terminal ou como substituto de desktop.
3. **Ash como experimento separado:** compilar Chromium com `target_os="chromeos"` e `linux-chromeos` para ARM64, se toolchain e memória permitirem. A documentação Chromium informa que a UI fica em uma janela X11 e serviços do sistema são stubs; OpenGL funcional é exigido e SwiftShader é lento.
4. **VM opcional:** somente investigar crosvm/QEMU acelerado se o diagnóstico real e um teste de abertura/criação de VM comprovarem acesso a KVM/GenieZone. Não pedir root como solução automática.
5. **Atualização do APK:** manter código e runtime separados; obter/instalar a imagem convidada em arquivo externo verificável, sem embutir gigabytes no APK.

## O que significa compartilhar o kernel

Em PRoot/rootless, `uname -r` e `/proc/version` mostram o kernel Android hospedeiro. Isso dá ao terminal visibilidade do kernel que já controla o telefone, mas não fornece root, acesso aos módulos, permissões de dispositivo ou direitos para carregar drivers.

Em uma VM, o terminal vê o kernel convidado. A VM não herda automaticamente os drivers físicos do Android.

## Critério de decisão

Não selecionar definitivamente VM ou container até o teste no X6882. A implementação deve detectar e explicar o backend real em execução. Não rotular PRoot como Crostini, nem uma janela Ash em Linux como ChromeOS completo.
