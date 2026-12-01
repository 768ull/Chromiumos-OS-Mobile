# Runtime convidado

Este diretório define a arquitetura do ambiente que o APK controlará. Nenhuma imagem de sistema está embutida neste momento.

## Estratégia por camadas

1. **Android host:** kernel, drivers OEM, HAL, permissões, energia, rede, áudio, tela e entrada permanecem sob controle do Android.
2. **Runtime provider:** backend de VM somente se o aparelho e o sistema permitirem acesso real ao hypervisor. Caso contrário, uma solução de user-space pode ser avaliada com limitações explícitas.
3. **Linux ARM64 guest:** root filesystem e sessão gráfica independentes, instalados no armazenamento privado/selecionado pelo usuário.
4. **Sessão gráfica:** transporte de vídeo, toque, teclado, mouse, áudio e clipboard entre guest e Activity.
5. **Experiência ChromiumOS:** avaliar o build `linux-chromeos` do Chromium para executar a UI Ash em uma janela X11/Wayland do convidado. Esse modo tem serviços ChromeOS substituídos por stubs; não equivale ao sistema ChromeOS completo.

## Não fazer

- Não carregar módulos de kernel Android dentro do APK.
- Não copiar DTB/DTBO, vendor_dlkm ou firmware do X6882 para fingir que são drivers Linux convidados.
- Não exigir root como requisito inicial.
- Não anunciar Crostini/crosvm/KVM como funcional até o teste no aparelho.
- Não habilitar o botão de iniciar antes de existir um backend implementado e uma imagem convidada compatível.

## Próxima implementação

Começar por um protótipo Linux ARM64 rootless/PRoot que compartilhe o kernel Android, validando ptrace, syscalls, rede e armazenamento. Em paralelo, medir se `/dev/kvm` ou `/dev/gzvm` está realmente acessível; VM acelerada é opcional e não presumida. Depois integrar transporte gráfico nativo e testar o build Ash. A escolha e os critérios estão em `docs/BACKEND_SELECTION.md`.
