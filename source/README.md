# Código original do ChromiumOS/ChromeOS

Não desenhar uma réplica da área de trabalho em Java/HTML. Usar código upstream:
- Chromium + Ash: https://chromium.googlesource.com/chromium/src.git
- ChromiumOS manifest: https://chromium.googlesource.com/chromiumos/manifest.git
- Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- crosvm: https://github.com/crosvm/crosvm

## Buscar Chromium/Ash
Requisitos: host Linux x86-64, git, Python 3, depot_tools, muito espaço em disco e RAM adequada. O checkout é muito maior que o APK.
```bash
bash scripts/fetch_chromium_ash.sh
```
O script busca `chromium/src`, habilita `target_os = ['chromeos']` no `.gclient` e executa `gclient sync`.

## Compilar Ash ARM64
```bash
bash scripts/build_chromium_ash_arm64.sh
```
A configuração experimental usa `target_os = "chromeos"`, `target_cpu = "arm64"` e `is_chromeos_device = false`. O modo `linux-chromeos` inclui Ash no binário `chrome`, mas deixa serviços ChromeOS como stubs e abre uma janela X11. A compilação ARM64 cruzada ainda precisa ser validada com o toolchain/sysroot atual.

## Executar prova
`scripts/run_chromium_ash.sh` exige o binário e um servidor X11/Xwayland funcional (`DISPLAY`). A ponte gráfica Android ainda não foi implementada. Não usa WebView e não desativa o sandbox automaticamente.

## Terminal e serviços
```bash
bash scripts/fetch_chromeos_platform_sources.sh
```
Baixa Platform2 e libapps com os daemons ChromeOS e o Terminal/hterm original. A UI do Terminal, sozinha, não inicia Crostini.

O checkout completo não fica dentro do APK/GitHub commit porque contém muitos repositórios. Este projeto mantém scripts/configuração; o build acontece em Linux de desenvolvimento. Runtime Chromium/Ash exige binário, assets, bibliotecas e userland muito maior que 20–30 KB.
