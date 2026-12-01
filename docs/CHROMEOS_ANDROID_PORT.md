# Porte real do ChromiumOS para Android

## Direção
O APK futuro hospeda Chromium/Ash compilado do código aberto. A Activity Android não será a interface Chromebook: será a ponte para display, input, ciclo de vida, armazenamento e serviços.

## Fato upstream
Ash é o shell Aura, window manager e System UI em `chromium/src/ash/`. O build oficial `linux-chromeos` inclui a UI ChromeOS/Ash no binário `chrome`, mas documenta stubs para serviços como energia e Bluetooth e uma sessão em janela X11. É um primeiro alvo de shell original, nao ChromeOS completo.

Fontes:
- https://chromium.googlesource.com/chromium/src/+/HEAD/ash/README.md
- https://chromium.googlesource.com/chromium/src/+/HEAD/docs/chromeos_build_instructions.md

## Por que o APK anterior não servia
A Activity anterior só mostrava diagóstico. Não continha Chromium, Ash, assets, bibliotecas, userland Linux, Files, Settings ou Terminal. Um APK de cerca de 29 KB era apenas scaffolding. A publicação automática desses APKs foi desativada.

## Camadas
1. **Android hospedeiro:** Android 14, kernel e drivers Infinix/MediaTek continuam no controle do Android. APIs públicas Android dão acesso permitido a tela, toque, áudio, rede, camera, sensores e arquivos.
2. **Ash real:** Chromium `target_os="chromeos"` para ARM64 em userland glibc sobre kernel Android.
3. **Display/input:** precisa de ponte X11/Xwayland/Wayland/Surface para a Activity, touches, teclado, mouse, clipboard e rotacão. Ainda não implementada.
4. **Settings/Files:** manter UI upstream e crnar adaptadores para Android Settings, PowerManager, Connectivity, Bluetooth, Storage Access Framework e notificações.
5. **Terminal:** UI Terminal/hterm original + shell Linux ARM64. Crostini real requer crosvm/KVM, Termina, Concierge, Cicerone, Tremplin, Garcon e vsock. PRoot não é Crostini.

## Snapshots antigos
`768ull/chromiumos` é overlay de builds especiais; Maru tem instruções antigas R80/AMD64; FydeTab Duo é Rockchip RK3588 e seus drivers não servem no MT6789.

## Critérios de conclusão
- Checkout Chromium e commit registrado.
- `chrome` ELF AArch64 e dependências empacotadas.
- Sessão Ash visível no Android sem WebView/launcher falso.
- Touch, teclado, mouse, tablet mode e clipboard.
- Settings/Files com backends Android reais.
- Terminal/hterm conectado a shell Linux.
- GPU Mali, áudio, rede, Bluetooth, sensores, energia e armazenamento testados.
- APK só publicado quando iniciar a sessão.

Checkout/compilação Chromium exige host Linux com muito espaço/RAM; não cabe num runner normal de APK. O runtime será separado e verificável.
