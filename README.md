# ChromiumOS Mobile — aplicativo hospedeiro Android

Este repositório está sendo reorganizado para criar um **APK Android que hospeda e controla um ambiente Linux com a experiência ChromiumOS/Ash**, quando o backend compatível estiver disponível.

**O APK não substitui o Android, não inicializa o telefone por fora do Android e não instala drivers no kernel do aparelho.** O Android continua sendo o sistema hospedeiro, usando o kernel, os drivers e os serviços da Infinix/MediaTek. O aplicativo usa as APIs Android para tela, toque, áudio, rede, armazenamento e demais recursos permitidos.

## Objetivo do projeto

- Aplicativo Android nativo, com suporte a toque, orientação retrato/paisagem e telas externas.
- Diagnóstico real do aparelho antes de iniciar qualquer ambiente convidado.
- Backend modular para ambiente Linux ARM64.
- Preparação para executar a interface ChromiumOS/Ash dentro de uma sessão gráfica Linux, sem desenhar uma imitação da interface no Android.
- Integração gradual de teclado, mouse, toque, áudio, rede e armazenamento.
- APK pequeno: código do aplicativo e componentes necessários; imagens de sistema grandes serão instaladas/obtidas separadamente, não copiadas para dentro do APK sem necessidade.

## Hardware inicial

Dispositivo-alvo: **Infinix HOT 50 (X6882), MediaTek MT6789 / Helio G100, ARM64**. O diagnóstico do aplicativo verifica as capacidades realmente expostas pelo Android. A presença de um nó como `/dev/kvm` ou `/dev/gzvm` não prova, sozinha, que um app comum pode abri-lo ou executar uma VM.

Consulte [status da implementação](docs/IMPLEMENTATION_STATUS.md), [arquitetura Android hospedeira](docs/ANDROID_HOST_ARCHITECTURE.md), [seleção do backend](docs/BACKEND_SELECTION.md) e [perfil do aparelho](boards/infinix-x6882/README.md).

## Estado honesto da implementação

- Estrutura do aplicativo Android: em preparação.
- Diagnóstico do Android e dos possíveis backends: incluído no módulo `app`.
- Interface de gerenciamento: não é uma área de trabalho falsa; informa o que está ou não disponível.
- Imagem Linux/ChromiumOS convidada: ainda não integrada.
- Backend de VM/container: ainda precisa ser validado no X6882.
- Integração da sessão Ash e serviços ChromeOS: etapa posterior.
- APK final com ambiente funcional: **ainda não produzido**.

O Android Virtualization Framework não pode ser presumido como disponível para um APK comum: as APIs de VM são APIs de sistema e exigem permissão restrita. Por isso, o projeto detectará capacidades e não fingirá que uma VM foi iniciada quando o sistema não permitir.

## Repositórios de origem mantidos pelo usuário

Os três snapshots continuam preservados em `upstream/`:
- `768ull/maru`
- `768ull/chromiumos`
- `768ull/overlay-fydetab_duo-openfyde`

Eles são referências de código e organização. O overlay FydeTab Duo é voltado a Rockchip RK3588 e **não** fornece drivers para o MT6789.

## Estrutura

- `app/`: aplicativo Android nativo.
- `runtime/`: contratos e documentação dos backends e da sessão convidada.
- `boards/infinix-x6882/`: dados e limitações específicas do aparelho hospedeiro.
- `docs/`: arquitetura, segurança, construção e formatos de aplicativos.
- `scripts/`: validações e preparação de fontes.
- `.github/workflows/build-android-apk.yml`: compilação release assinada e publicação automática em GitHub Releases.

## Preparar e compilar

Veja [construção e download do APK](docs/BUILDING_ANDROID_APP.md) e [configuração da assinatura](docs/SIGNING_SCOPE.md). Após a publicação, o botão **Releases (Versões)** aparece na página do repositório para baixar o APK. A preparação do APK é separada da integração ainda pendente da imagem Linux/Ash convidada.

**Não use este projeto para desbloquear bootloader, gravar partições ou substituir o Android.** O objetivo atual é um aplicativo Android hospedeiro, não um porte de firmware.
