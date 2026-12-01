# Estado real da implementação

## Direção do produto
O produto não é um launcher Android que imita Chromebook. É um porte de código real ChromiumOS/ChromeOS para sessão hospedada pelo Android, tendo o Ash original como shell.

As Releases `v0.1.x` anteriores eram protótipos de diagnóstico e não incluíam Chromium/Ash, Settings, Files, Terminal nem runtime Linux. Não são o porte solicitado; a publicação automática desses APKs foi interrompida.

## Feito e validado
- [x] Mapear fontes oficiais Chromium/Ash, Settings, Files, Platform2 e Terminal/hterm.
- [x] Criar coletor upstream e gerar bundle ampliado de fontes com 69 MB no Actions.
- [x] Fixar o commit do DroidDesk/Termux:X11 e preservar suas licenças.
- [x] Integrar Java, Kotlin, AIDL e bibliotecas JNI ARM64 para X11.
- [x] Criar a SurfaceView X11 nativa para apresentar pixels e encaminhar input Android.
- [x] Integrar o bootstrap Termux ARM64 e o controlador Linux baseado no código upstream do DroidDesk.
- [x] Adaptar o início da sessão para Debian ARM64 via PRoot, pois Chromium Linux usa glibc e Termux usa Bionic.
- [x] Compilar o APK de infraestrutura X11 + Termux no Actions; run [46610984949](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949) passou e confirmou as bibliotecas nativas e bootstrap dentro do APK.
- [x] Criar script para compilar Chromium/Ash ARM64 com Ozone/X11 e empacotar o runtime.

## Em andamento
- [ ] Compilar o binário original Chromium/Ash ARM64 com GN `target_os=chromeos`, `target_cpu=arm64`, `is_chromeos_device=false` e Ozone/X11.
- [ ] Validar o build Linux/ChromeOS e empacotar binário, recursos e bibliotecas necessários.
- [ ] Instalar o payload dentro do Debian ARM64 do aplicativo e ligar a sessão Ash ao X11 Android.

## Pendente depois do binário Ash
- [ ] Adaptar serviços D-Bus/ChromeOS necessários ao Android.
- [ ] Conectar Terminal/hterm original a um shell Linux real.
- [ ] Conectar Settings e Files originais aos backends disponíveis.
- [ ] Testar Mali GPU, display, áudio, Wi-Fi, Bluetooth, bateria, sensores, armazenamento e suspensão no X6882.
- [ ] Validar segurança (o modo PRoot não oferece sandbox equivalente a um Chromebook/VM).
- [ ] Gerar APK final assinado e testar instalação/atualização no telefone.

## Build Chromium no plano gratuito
O workflow usa um runner público GitHub Actions com disco temporariamente ampliado, mas esse mecanismo é experimental e ainda pode ficar aquém dos cerca de 100 GB recomendados pelo Chromium. A execução do workflow de Ash deve ser tratada como tentativa verificável, não como garantia de sucesso.

## Próxima meta verificável
Obter um `chrome` ELF AArch64 em modo linux-chromeos/X11, empacotá-lo com os recursos glibc e executar o Ash real no X11 do Android. Somente depois criar a Release do APK ChromeOS.
