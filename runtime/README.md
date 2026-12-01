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

Selecionar e validar o backend no X6882, medir o acesso efetivo a `/dev/kvm` ou `/dev/gzvm`, testar uma VM Linux ARM64 mínima, e somente depois integrar o transporte gráfico e o build Ash.
