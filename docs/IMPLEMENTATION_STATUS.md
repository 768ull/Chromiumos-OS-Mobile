# Estado real da implementação

## Direção
Portar o código ChromiumOS/ChromeOS original para uma sessão hospedada pelo Android. O shell pretendido é o Ash original; não usar uma Activity que imita Chromebook.

## Feito
- [x] Mapeamento das fontes Chromium/Ash, Settings, Files, Platform2 e Terminal/hterm.
- [x] Coletor de fontes upstream e artefato com 69 MB gerado no Actions.
- [x] Backend X11 Android ARM64 importado com licenças preservadas.
- [x] Bootstrap Termux ARM64 integrado.
- [x] Debian ARM64/PRoot definido como ambiente glibc para executar o binário Linux; kernel continua sendo o Android.
- [x] SurfaceView X11 nativa integrada à Activity; encaminha pixels e entrada, sem desenhar UI substituta.
- [x] Controlador AshSessionController criado para instalar o payload e iniciar o processo Chrome/Ash.
- [x] Workflow de APK experimental criado para baixar o runtime Ash após build, assinar V1/V2/V3/V4 com os Secrets e publicar pré-release.
- [x] APK de infraestrutura X11 + bootstrap compilado com sucesso no run [46610984949](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949).

## Em validação
- [ ] Compilar novamente Activity + SurfaceView + AshSessionController + importador LinuxRuntime.
- [ ] Compilar o binário original Chromium/Ash ARM64 em modo linux-chromeos/Ozone X11. Workflow: [Build ChromiumOS Ash ARM64 Runtime](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/build-ash-arm64.yml).
- [ ] Gerar tarball de runtime com ELF AArch64, bibliotecas e recursos.

## Pendente depois do build Ash
- [ ] Confirmar instalação do payload no Debian ARM64/PRoot e iniciar Ash na tela X11 do Android.
- [ ] Adaptar os serviços D-Bus/ChromeOS necessários ao Android.
- [ ] Conectar Terminal/hterm a shell Linux real e validar Settings/Files com backends reais.
- [ ] Testar Mali GPU, áudio, Wi-Fi, Bluetooth, bateria, sensores, armazenamento e suspensão no X6882.
- [ ] Testar a instalação/atualização do APK no Infinix HOT 50 X6882.

## Limites
O modo linux-chromeos usa Ash real com stubs para serviços ChromeOS. PRoot não oferece sandbox de VM; o kernel e drivers físicos continuam no Android. A compilação Chromium exige espaço muito maior que o runner padrão, por isso o workflow tenta ampliar o disco público e pode falhar por capacidade.
