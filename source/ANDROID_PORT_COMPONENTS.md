# Componentes upstream reunidos para o porte Android

Este projeto não deve guardar cópias gigantes de repositórios no histórico Git. O workflow **Collect ChromiumOS Android Port Sources** baixa, em cada execução, apenas os diretórios selecionados e publica um arquivo-fonte temporário como artefato do GitHub Actions. Assim o usuário não precisa fazer upload manual de arquivos grandes.

## Mapa dos códigos originais

| Camada desejada | Código-fonte |
|---|---|
| Desktop Ash, shelf, launcher, status area, window manager | chromium/src/ash/ |
| Configurações ChromeOS | chromium/src/chrome/browser/resources/settings/ e chrome/browser/ui/webui/settings/ |
| Files | chromium/src/ui/file_manager/, ash/webui/file_manager/ e chrome/browser/ash/file_manager/ |
| Terminal/hterm original | apps/libapps/terminal/ e apps/libapps/hterm/ |
| Crosh e interfaces D-Bus | chromiumos/platform2/crosh/ e system_api/ |
| Power, rede, discos e serviços VM | platform2/power_manager/, shill/, cros-disks/, vm_tools/ |
| Projeção gráfica Android (X11) e input | DroidDesk/Termux:X11 (GPL-3.0), somente como camada hospedeira |
| PRoot ARM64 | Bibliotecas e código do DroidDesk, respeitando GPL-2.0/GPL-3.0 e avisos dos componentes |

Fontes oficiais:
- https://chromium.googlesource.com/chromium/src.git
- https://chromium.googlesource.com/chromiumos/platform2.git
- https://chromium.googlesource.com/apps/libapps.git

Doador Android:
- https://github.com/orailnoor/DroidDesk
- Commit fixado: 5dd59ff861cea6995c84d1909e2935f3900e1e37
- Licença principal: GPL-3.0; o repositório também identifica componentes PRoot sob GPL-2.0. Os arquivos LICENSE, LICENSES/ e os avisos individuais devem ser mantidos.

Referência de bridges:
- https://github.com/vitalyavolyn/chromeos-linux
- Não copiamos o código porque o repositório não declara uma licença SPDX. Ele é usado somente para estudar o modelo de adaptação D-Bus em Linux.

## Como buscar as partes sem upload manual

No GitHub:
1. Abra **Actions**.
2. Escolha **Collect ChromiumOS Android Port Sources**.
3. Toque em **Run workflow**.
4. Quando terminar, abra os artefatos da execução e baixe **chromiumos-android-port-sources**.

O bundle contém caminhos de código originais selecionados e um UPSTREAMS.txt que registra os commits exatos usados. Ele não é um APK nem inclui o checkout inteiro de Chromium.

## Como isso será integrado

- O servidor X11 do doador Android será portado para o módulo Android do projeto, com uma Activity/SurfaceView que mostra o display Ash real e encaminha toque/teclado.
- O PRoot será somente o primeiro ambiente ARM64 sem root; ele compartilha o kernel Android e não é Crostini.
- O binário Ash virá do Chromium upstream compilado para ARM64. Os diretórios selecionados do Chromium no bundle não bastam para compilar: o checkout completo e suas dependências são necessários.
- Settings, Files, Terminal e serviços ChromeOS serão conectados aos backends reais gradualmente. UI sem backend não será declarada funcional.
- O telefone continua usando o kernel Android e os drivers OEM da Infinix; não se instala kernel Chromebook nem drivers de outro board.

## Limite de compilação

O runner padrão gratuito de repositório público tem 14 GB SSD e 16 GB RAM; a documentação Chromium recomenda pelo menos 100 GB de disco livre e mais de 16 GB de RAM. Portanto o workflow de coleta parcial cabe no Actions, mas a compilação do Chromium/Ash completo não cabe no runner padrão. A geração final do APK só pode ser automatizada depois de existir um ambiente de build maior e o runtime ARM64 integrado.
