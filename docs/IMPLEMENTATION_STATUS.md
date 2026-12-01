# Estado real da implementação

## Correção da direção
O produto não é um launcher Android que imita Chromebook. É um porte de código real ChromiumOS/ChromeOS para sessão hospedada pelo Android.

Os APKs `v0.1.x` eram protótipos de diagnóstico: não incluíam Chromium, Ash, Settings, Files, Terminal ou runtime. Não são o porte solicitado.

## Feito nesta etapa
- [x] Inspecionar os três snapshots em `upstream/`.
- [x] Confirmar `768ull/chromiumos` como overlay antigo, Maru como distribuição R80/AMD64 e FydeTab Duo como RK3588.
- [x] Identificar fontes oficiais Chromium/Ash, Platform2, Terminal/libapps e crosvm.
- [x] Adicionar scripts de checkout Chromium, Platform2 e libapps.
- [x] Adicionar configuração experimental `linux-chromeos` ARM64.
- [x] Adicionar comando de prova Ash via X11, sem UI substituta.
- [x] Interromper publicação automática de APKs genéricos.

## Pendente
- [ ] Executar checkout Chromium em host Linux.
- [ ] Compilar Ash ARM64 e verificar ELF AArch64.
- [ ] Empacotar bibliotecas/assets em userland glibc ARM64.
- [ ] Implementar ponte gráfica Android ↔ X11/Wayland/Ash.
- [ ] Adaptar Settings, Files e status area às APIs Android.
- [ ] Integrar Terminal/hterm e shell Linux ARM64.
- [ ] Provar KVM/GenieZone/crosvm antes de considerar Crostini.
- [ ] Testar GPU Mali, áudio, câmera, sensores, Wi-Fi, Bluetooth, armazenamento e suspensão.
- [ ] Gerar e instalar APK de distribuição no X6882.

## Próximo teste
Em computador Linux: `bash scripts/fetch_chromium_ash.sh` e depois `bash scripts/build_chromium_ash_arm64.sh`. A primeira meta é o binário original Chrome/Ash ARM64, não outro APK de poucos KB.
