# Estado real da implementação

## Direção
Portar o código ChromiumOS/ChromeOS original para uma sessão hospedada pelo Android. O shell pretendido é o Ash original; não usar uma Activity que imita Chromebook.

## Base Android já validada
- [x] Fontes upstream de Chromium/Ash, Settings, Files, Platform2 e Terminal/hterm coletadas sem upload manual.
- [x] Backend X11 Android ARM64 importado com licenças preservadas.
- [x] Bootstrap Termux ARM64 integrado.
- [x] Debian ARM64/PRoot definido como ambiente glibc para executar o binário Linux; kernel continua sendo o Android.
- [x] SurfaceView X11 nativa integrada à Activity; encaminha pixels e entrada, sem desenhar UI substituta.
- [x] Serviço em primeiro plano para manter o controlador da sessão.
- [x] APK de infraestrutura X11 + bootstrap compilado com sucesso; run [46613291532](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46613291532).
- [x] Validação estática do repositório aprovada no run [46614970961](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46614970961).

## Diagnóstico das duas falhas do Ash ARM64

1. Run [46611483645](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46611483645): o script de checkout falhou com `fetch: command not found`. A causa era expansão escapada de variáveis do shell, corrigida no commit `81a37e9`.
2. Run [46611805060](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46611805060): o checkout do Chromium e a instalação de dependências terminaram, mas o GN acusou `chromiumos_preflight` sem o alvo `wayland_client_integration_tests`. O alvo de teste só é declarado quando `ozone_platform_drm` está habilitado. O runner também terminou a instalação com apenas 50 MB livres em `/`, pois o espaço ampliado estava quase todo no volume do workspace.

## Correções aplicadas para a nova tentativa
- [x] Ativar `ozone_platform_drm = true` para declarar o alvo de pré-verificação Wayland requerido pelo ChromiumOS Ash; manter `ozone_platform_x11 = true` como backend gráfico selecionado na sessão.
- [x] Reservar 8 GB no filesystem raiz do runner, além do volume grande de workspace, para que o APT instale dependências sem esgotar `/`.
- [x] Reduzir dependências opcionais não necessárias para o cross-build ARM64 (ARM hard-float, Android, NaCl, símbolos de depuração e pacotes retrocompatíveis).
- [x] Limpar caches/listas APT e verificar espaço livre separado em `/` e no workspace antes da compilação.
- [x] O workflow novo foi disparado automaticamente: [run com reserva de disco corrigida](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46614971317).

## Em validação
- [ ] Confirmar que o GN resolve o alvo Wayland de preflight na nova configuração.
- [ ] Compilar o binário original Chromium/Ash ARM64 em modo linux-chromeos/Ozone X11.
- [ ] Gerar tarball do runtime com ELF AArch64, bibliotecas e recursos.
- [ ] Integrar o payload ao Debian ARM64/PRoot do APK e iniciar Ash na tela X11 do Android.

## Pendente depois do build Ash
- [ ] Adaptar os serviços D-Bus/ChromeOS necessários ao Android.
- [ ] Conectar Terminal/hterm a um shell Linux real e validar Settings/Files com backends reais.
- [ ] Testar GPU Mali, áudio, Wi-Fi, Bluetooth, bateria, sensores, armazenamento e suspensão no X6882.
- [ ] Testar a instalação/atualização do APK no Infinix HOT 50 X6882.

## Limites
O modo linux-chromeos usa Ash real com stubs para alguns serviços ChromeOS. PRoot não oferece o sandbox de uma VM; o kernel e drivers físicos continuam no Android. A compilação Chromium é pesada, por isso o workflow mede e valida o espaço disponível antes de iniciar o build.
