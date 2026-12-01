# Estratégia de runtime para Ash no Android

## Primeiro caminho: Chromium/Ash real
Usar o Chromium oficial com `target_os="chromeos"` em modo `linux-chromeos`.
A documentação upstream confirma que esse modo inclui a UI Ash no binário `chrome`,
mas deixa serviços como power manager e Bluetooth em stubs e mostra a sessão numa
janela X11. É o primeiro marco de shell original, não um ChromeOS completo.

## Userland Linux ARM64 rootless
Um userland ARM64/glibc pode ser iniciado via PRoot sobre o kernel Android.
Processos compartilham o kernel do telefone, mas não recebem root, acesso a módulos,
KVM, GPU ou dispositivos automaticamente. Esse caminho é útil para testar binários
Linux, mas não pode ser chamado de Crostini.

## VM/Crostini
Crostini usa crosvm/KVM, Termina, Concierge, Cicerone, Tremplin, Garcon, vsock e
ferramentas adicionais. Virtualização acelerada no MT6789/X6882 não está comprovada.
Não publicar nem rotular VM/Crostini como funcional antes de iniciar uma VM real
no aparelho e validar a comunicação host/guest.

## Gráficos e entrada
O modo linux-chromeos documentado usa X11 e precisa de OpenGL funcional. No Android
ainda falta implementar e testar ponte X11/Xwayland/Wayland/Surface, eventos de
toque, teclado, mouse, clipboard, rotação e tablet mode. SwiftShader é fallback
lento, não aceleração Mali.

## Adaptadores de serviços
- Ash Settings/status: Android PowerManager, Connectivity, Bluetooth, display e notificações.
- Files: Android Storage Access Framework.
- Terminal: UI Terminal/hterm original + shell Linux ARM64.
- Crosh/Crostini: somente com serviços/virtualização verdadeiros.

## Referências
- https://chromium.googlesource.com/chromium/src/+/HEAD/docs/chromeos_build_instructions.md
- https://chromium.googlesource.com/chromium/src/+/HEAD/ash/README.md
- https://chromium.googlesource.com/chromiumos/docs/+/HEAD/containers_and_vms.md