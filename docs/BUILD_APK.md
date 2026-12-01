# Construir o APK ChromiumOS Mobile

## Estado real

O APK funcional do porte ainda não foi gerado. As Releases antigas eram protótipos Android de diagnóstico e não incluíam Ash, Files, Settings, Terminal ou runtime Linux.

O workflow **Validate ChromiumOS Android Port Sources** valida scripts e documentos; não gera APK. O workflow **Collect ChromiumOS Android Port Sources** baixa componentes originais selecionados e publica um bundle-fonte, não um APK.

## Coletar as fontes automaticamente

1. Abra **Actions** no repositório.
2. Escolha **Collect ChromiumOS Android Port Sources**.
3. Toque em **Run workflow** na branch main.
4. Ao terminar, abra o artefato **chromiumos-android-port-sources**.

Isso baixa Ash, Settings, Files, System API, Platform2, Terminal/hterm e a camada Android X11/PRoot a partir dos repositórios públicos. Você não precisa enviar esses arquivos manualmente.

## Preparar o binário real Ash ARM64

A compilação completa do Chromium não cabe no runner gratuito padrão do GitHub. Para o primeiro build ARM64, use um host Linux com pelo menos 100 GB livres e mais de 16 GB RAM, como recomenda a documentação upstream.

~~~bash
git clone https://github.com/768ull/Chromiumos-OS-Mobile.git
cd Chromiumos-OS-Mobile
bash scripts/fetch_chromium_ash.sh
bash scripts/build_chromium_ash_arm64.sh
~~~

O script tenta compilar experimentalmente o modo linux-chromeos com target_os="chromeos", target_cpu="arm64" e is_chromeos_device=false. Ele instala o sysroot Linux ARM64 e verifica o cabeçalho ELF. O resultado precisa identificar AArch64. Esta compilação ainda deve ser validada com o Chromium do commit que for baixado.

Busque também os serviços e o Terminal:

~~~bash
bash scripts/fetch_chromeos_platform_sources.sh
~~~

## O que falta antes do APK final

- Integrar ao app Android o servidor X11 nativo embutido do DroidDesk, mantendo GPL-3.0, GPL-2.0 quando aplicável e todos os avisos.
- Criar uma SurfaceView nativa que exiba a sessão Ash e encaminhe toque, teclado, mouse e clipboard.
- Empacotar um userland glibc ARM64 com todas as bibliotecas e recursos do Chrome.
- Iniciar o binário chrome com os argumentos do modo linux-chromeos.
- Adaptar os serviços D-Bus do ChromeOS para Android; validar Settings, Files e Terminal com backends reais.
- Testar tela, GPU Mali, áudio, Wi-Fi, Bluetooth, bateria, sensores e armazenamento no Infinix HOT 50 X6882.
- Só então assinar e publicar o APK.

O PRoot compartilha o kernel Android, não dá root e não é Crostini. O modo upstream linux-chromeos é uma sessão Ash experimental em X11 com stubs para vários serviços; não é ChromeOS completo.

## Limite do GitHub Actions gratuito

A documentação do GitHub lista o runner Linux padrão para repositórios públicos com 4 CPUs, 16 GB RAM e 14 GB SSD. A documentação do Chromium recomenda pelo menos 100 GB livres para checkout e compilação e mais de 16 GB RAM. Por isso, a coleta de fontes selecionadas cabe no Actions, mas compilar o Chromium/Ash completo no runner gratuito padrão não é uma promessa realista.

## Fontes
- https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/chromeos_build_instructions.md
- https://chromium.googlesource.com/chromium/src/+/refs/heads/main/docs/linux/build_instructions.md
- https://github.com/orailnoor/DroidDesk
