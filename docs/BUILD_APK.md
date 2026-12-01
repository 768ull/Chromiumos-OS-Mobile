# Construir o APK ChromiumOS Mobile

## Estado atual

O APK final do porte ainda não foi gerado. As Releases antigas `v0.1.x` são protótipos Android de diagnóstico e não incluem Ash, Files, Settings, Terminal ou runtime Linux. Não as use como a versão ChromiumOS.

A camada Android X11 + bootstrap ARM64 já foi compilada com sucesso no workflow [46610984949](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949). O teste não contém o executável Ash e não é uma versão de distribuição.

## 1. Buscar as fontes originais sem upload manual

Abra [Actions → Collect ChromiumOS Android Port Sources](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/collect-port-sources.yml). O workflow baixa os diretórios selecionados de Chromium/Ash, Settings, Files, Platform2, Terminal/hterm e o host Android X11/Termux ARM64 e publica o artefato `chromiumos-android-port-sources`.

## 2. Compilar Chromium/Ash ARM64 no GitHub Actions

Abra [Actions → Build ChromiumOS Ash ARM64 Runtime](https://github.com/768ull/Chromiumos-OS-Mobile/actions/workflows/build-ash-arm64.yml). O workflow:
- amplia temporariamente o disco do runner público;
- baixa Chromium e suas dependências com `depot_tools`;
- configura GN com `target_os="chromeos"`, `target_cpu="arm64"`, `is_chromeos_device=false` e Ozone/X11;
- compila `chrome`, verifica ELF AArch64 e empacota recursos/bibliotecas num artefato `chromiumos-ash-arm64-linux-chromeos`, caso o build termine.

A expansão de disco do runner é um recurso comunitário e pode não alcançar os cerca de 100 GB livres recomendados pelo Chromium. Portanto só considere o binário produzido quando o job terminar em verde e o artefato existir.

## 3. Integrar o binário ao runtime Android

O app já importa o servidor X11 e o bootstrap Termux. O controlador foi preparado para executar Chrome em Debian ARM64/PRoot porque o binário linux-chromeos depende de glibc e não pode ser iniciado diretamente no userland Android/Bionic.

Ainda falta instalar o artefato `ash-runtime-arm64.tar.zst` em `/usr` do rootfs Debian, ligar esse runtime ao controlador de sessão/Activity e testar o login-manager Ash em tela inteira. Também faltam backends reais para vários serviços ChromeOS.

## 4. O que já não exige upload seu

Você não precisa enviar ZIPs, bibliotecas nativas, bootstrap ARM64 ou diretórios ChromiumOS manualmente. Os workflows buscam essas partes diretamente dos repositórios públicos e preservam os commits/licenças de origem.

## 5. Limites importantes

- Termux rootless e Debian/PRoot compartilham o kernel Android; não são Crostini ou uma VM.
- O PRoot não fornece o sandbox de namespace/seccomp de um Chromebook; o uso de `--no-sandbox` é uma limitação importante.
- A aceleração Mali, áudio, rede e daemons ChromeOS precisam de integração e testes no X6882.
- Ash em `linux-chromeos` é uma implementação experimental em X11 com stubs para alguns serviços; não é um ChromeOS completo.

## Fontes
- https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md
- https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/linux/build_instructions.md
- https://github.com/orailnoor/DroidDesk
