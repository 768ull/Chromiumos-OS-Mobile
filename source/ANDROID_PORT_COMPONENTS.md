# Componentes upstream reunidos para o porte Android

Este projeto não guarda cópias gigantes de repositórios no histórico Git. O workflow **Collect ChromiumOS Android Port Sources** baixa diretórios selecionados e publica um arquivo-fonte temporário como artefato do GitHub Actions. Assim, não é necessário enviar os arquivos manualmente.

## Mapa dos códigos originais

| Camada desejada | Código-fonte |
|---|---|
| Desktop Ash, shelf, launcher, status area, window manager | chromium/src/ash/ |
| Configurações ChromeOS | chromium/src/chrome/browser/resources/settings/ e chrome/browser/ui/webui/settings/ |
| Files | chromium/src/ui/file_manager/, ash/webui/file_manager/ e chrome/browser/ash/file_manager/ |
| Terminal/hterm original | apps/libapps/terminal/ e apps/libapps/hterm/ |
| Crosh e interfaces D-Bus | chromiumos/platform2/crosh/ e system_api/ |
| Power, rede, discos e serviços VM | platform2/power_manager/, shill/, cros-disks/, vm_tools/ |
| Tela X11 e input Android ARM64 | DroidDesk/Termux:X11 (GPL-3.0) |
| Termux bootstrap ARM64 | app/assets/bootstrap-aarch64.zip do DroidDesk, com avisos da distribuição |
| Ambiente Debian glibc opcional | proot-distro/PRoot no userland ARM64; não é necessário para todos os modos rootless |

Fontes oficiais:
- https://chromium.googlesource.com/chromium/src.git
- https://chromium.googlesource.com/chromiumos/platform2.git
- https://chromium.googlesource.com/apps/libapps.git

Doador Android:
- https://github.com/orailnoor/DroidDesk
- Commit fixado: 5dd59ff861cea6995c84d1909e2935f3900e1e37
- Licença principal: GPL-3.0; o repositório também identifica componentes PRoot sob GPL-2.0. Os arquivos LICENSE, LICENSES/ e avisos individuais precisam acompanhar os arquivos copiados.

Referência de bridges:
- https://github.com/vitalyavolyn/chromeos-linux
- Não copiamos o código porque o repositório não declara uma licença SPDX. Ele é apenas referência para estudar o modelo de adaptação D-Bus em Linux.

## Como buscar as partes sem upload manual

O workflow dispara automaticamente quando o coletor é atualizado. Também pode ser iniciado manualmente:

1. Abra **Actions**.
2. Escolha **Collect ChromiumOS Android Port Sources**.
3. Toque em **Run workflow**.
4. Ao terminar, abra o artefato **chromiumos-android-port-sources**.

O bundle inclui o código original selecionado, o bootstrap ARM64 e um UPSTREAMS.txt com os commits. Ele não é um APK nem contém o checkout completo do Chromium.

## Arquitetura de integração

- O servidor X11 embutido do doador Android será integrado ao módulo Android para renderizar o shell Ash e encaminhar toque/teclado. Ele não fornecerá uma interface de desktop substituta.
- O bootstrap Termux oferece um userland ARM64 nativo no modo sem root e compartilha o kernel Android. O projeto DroidDesk também contém ferramentas para um Debian glibc via PRoot quando o binário Linux exigir glibc. PRoot é opcional para esse caminho e não é Crostini.
- O binário Ash virá do Chromium upstream compilado para ARM64. Os diretórios selecionados do Chromium não bastam para compilar: o checkout completo e as dependências são necessários.
- Settings, Files, Terminal e serviços ChromeOS serão conectados gradualmente aos backends reais. UI sem backend não será declarada funcional.
- O telefone continua usando o kernel Android e os drivers OEM da Infinix; não se instala kernel Chromebook nem drivers de outro board.

## Limite de compilação

O runner padrão gratuito de repositório público tem 14 GB SSD e 16 GB RAM; a documentação Chromium recomenda pelo menos 100 GB livres e mais de 16 GB RAM. A coleta de fontes selecionadas cabe no Actions, mas a compilação completa Chromium/Ash não cabe no runner padrão. O APK final ainda precisa de um ambiente de build maior e da integração do runtime.
