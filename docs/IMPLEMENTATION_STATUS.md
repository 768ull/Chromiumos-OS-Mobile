# Estado real da implementação

## Direção do produto
O produto não é um launcher Android que imita Chromebook. É um porte de código ChromiumOS/ChromeOS para sessão hospedada pelo Android, tendo o Ash original como shell.

As Releases `v0.1.x` anteriores eram protótipos de diagnóstico e não incluíam Chromium/Ash, Settings, Files, Terminal nem runtime Linux. Não são o porte solicitado; a publicação automática desses APKs foi interrompida.

## Feito e testado
- [x] Mapear fontes oficiais de Chromium/Ash, Settings, Files, Platform2 e Terminal/hterm.
- [x] Criar coletor de diretórios upstream e gerar bundle de fontes de 69 MB no GitHub Actions.
- [x] Fixar commit e preservar licenças do doador DroidDesk/Termux:X11.
- [x] Integrar automaticamente Java, Kotlin, AIDL e bibliotecas JNI ARM64 do backend X11.
- [x] Criar `AshX11SurfaceView`, que apresenta a saída X11 e encaminha entrada Android; ela não desenha um desktop substituto.
- [x] Configurar Kotlin Android, AIDL e serviço X11 isolado no Manifest.
- [x] Compilar o APK de teste `standardDebug` com sucesso (7,7 MB).
- [x] Confirmar no APK as bibliotecas `libXlorie.so` e `libproot.so` ARM64.
- [x] Manter a compilação de teste separada das Releases do produto para não distribuir o protótipo como ChromeOS.

## Pendente
- [ ] Obter/compilar o binário Chromium/Ash ARM64 com backend gráfico compatível com X11.
- [ ] Integrar bootstrap Termux ARM64 e controlador do userland rootless; Debian/PRoot fica opcional para apps que precisam de glibc.
- [ ] Empacotar bibliotecas, recursos, fontes e locales necessários ao Chrome/Ash.
- [ ] Iniciar e supervisionar Ash dentro da sessão X11.
- [ ] Adaptar os serviços D-Bus ChromeOS necessários ao Android.
- [ ] Conectar Terminal/hterm original a um shell Linux real.
- [ ] Conectar Settings e Files originais aos backends disponíveis.
- [ ] Testar GPU Mali, display, áudio, Wi-Fi, Bluetooth, bateria, sensores, armazenamento e suspensão no telefone.
- [ ] Gerar APK final assinado e testar instalação/atualização no aparelho.

## Limite de compilação
O runner padrão gratuito do GitHub tem cerca de 14 GB de SSD; Chromium recomenda aproximadamente 100 GB livres para checkout/build e mais de 16 GB RAM. O Actions já demonstrou que consegue coletar fontes selecionadas e compilar o backend Android X11, mas não é adequado para o checkout/build completo do Chromium/Ash.

## Próxima meta verificável
Integrar um binário Ash ARM64 compatível com a sessão X11 e iniciar a interface real. Só depois gerar a Release do APK ChromeOS.
