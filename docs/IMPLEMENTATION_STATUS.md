# Estado real da implementação

## Direção do produto
O produto não é um launcher Android que imita Chromebook. É um porte de código real ChromiumOS/ChromeOS para sessão hospedada pelo Android, tendo o Ash original como shell.

As Releases `v0.1.x` anteriores eram protótipos Android de diagnóstico e não incluíam Chromium/Ash, Settings, Files, Terminal nem runtime Linux. Não são o porte solicitado; a publicação automática desses APKs foi interrompida.

## Feito
- [x] Inspecionar os snapshots antigos e identificar o Chromium original como fonte correta para Ash.
- [x] Mapear as fontes oficiais de Chromium/Ash, Settings, Files, Platform2 e Terminal/hterm.
- [x] Criar coletor com sparse clone de diretórios originais e commits registrados.
- [x] Criar workflow do GitHub Actions para buscar e empacotar fontes sem upload manual.
- [x] Executar com sucesso a primeira coleta; artefato de fontes gerado no Actions.
- [x] Identificar e fixar o projeto DroidDesk como doador da camada Android X11/input e bootstrap ARM64, preservando suas licenças.
- [x] Incluir no coletor o bootstrap Termux e os fontes do runtime Linux do doador.
- [x] Atualizar os scripts de checkout Chromium para reduzir histórico e instalar o sysroot ARM64 experimental.
- [x] Desativar importação automática de snapshots inteiros dos repositórios antigos.
- [x] Interromper a publicação automática de APKs genéricos.

## Em andamento / pendente
- [ ] Confirmar o artefato da coleta ampliada com bootstrap Termux e runtime.
- [ ] Integrar o X11 server/JNI/Activity e o encaminhamento de toque/teclado ao módulo Android deste projeto.
- [ ] Integrar o bootstrap Termux/rootless e opção Debian glibc/PRoot sem confundir os dois modos.
- [ ] Executar checkout Chromium completo num ambiente Linux com armazenamento apropriado.
- [ ] Compilar Ash ARM64 e verificar ELF AArch64.
- [ ] Empacotar bibliotecas/assets do Chrome/Ash num userland ARM64 executável pelo Android.
- [ ] Adaptar os serviços D-Bus ChromeOS necessários ao Android.
- [ ] Conectar Settings, Files e Terminal/hterm aos backends reais.
- [ ] Validar GPU Mali, display, áudio, Wi-Fi, Bluetooth, bateria, sensores, armazenamento e suspensão no X6882.
- [ ] Gerar e instalar o APK de distribuição no aparelho.

## Bloqueio conhecido
O runner padrão gratuito do GitHub tem cerca de 14 GB de SSD; Chromium recomenda aproximadamente 100 GB livres para checkout/build. O Actions consegue coletar diretórios selecionados (e já provou isso), mas não é suficiente para prometer o build completo Chromium/Ash.

## Próxima meta verificável
Integrar a camada nativa X11/entrada ao APK e iniciar uma sessão Ash ARM64 real. O próximo APK só será publicado depois que abrir essa sessão, não apenas uma tela Android de diagnóstico.
