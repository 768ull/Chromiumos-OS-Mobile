# Instruções para gerar o APK do porte ChromiumOS

## Situação atual — leia antes de compilar

**Ainda não existe um APK do porte ChromiumOS pronto para ser gerado.** O aplicativo Android que está no módulo `app/` é apenas um hospedeiro de diagnóstico e não contém o desktop Ash, Settings, Files, Terminal nem o runtime Linux. Não use `assembleDebug`, `assembleRelease` ou as Releases antigas para tentar obter o sistema: esses comandos só recompilam o protótipo Android genérico.

O workflow chamado **Validate ChromiumOS Android Port Sources** também **não cria APK**. Ele apenas confere a sintaxe dos scripts e a presença dos arquivos de arquitetura.

A publicação de APK só deve ser habilitada depois que a integração real estiver concluída. Isso evita gerar outro arquivo pequeno que instala, mas não contém o sistema Chromebook.

## O que pode ser construído agora: o código original Chromium/Ash

Esta primeira etapa produz o binário Chromium com a configuração experimental ChromeOS/Linux. Ela ainda não produz um APK.

### Requisitos do computador

Use um computador Linux de 64 bits, preferencialmente Ubuntu. A documentação oficial do Chromium recomenda pelo menos 8 GB de RAM, mais de 16 GB é recomendado, e cerca de 100 GB livres em disco para checkout e compilação. O trabalho não deve ser executado no Infinix como se fosse uma compilação Android comum.

### Passo 1 — baixar o repositório

```bash
git clone https://github.com/768ull/Chromiumos-OS-Mobile.git
cd Chromiumos-OS-Mobile
```

### Passo 2 — buscar o Chromium original e suas dependências

```bash
bash scripts/fetch_chromium_ash.sh
```

O script clona `depot_tools`, baixa `chromium/src`, ativa `target_os = ['chromeos']` no checkout e executa `gclient sync`.

### Passo 3 — tentar compilar o alvo ARM64 experimental

```bash
bash scripts/build_chromium_ash_arm64.sh
```

A saída esperada, caso a configuração experimental e o toolchain sejam compatíveis, é:

```text
.cache/chromium/src/out/chromeos-mobile-arm64/chrome
```

Confirme a arquitetura com:

```bash
file .cache/chromium/src/out/chromeos-mobile-arm64/chrome
readelf -h .cache/chromium/src/out/chromeos-mobile-arm64/chrome | grep -E 'Class:|Machine:'
```

O resultado precisa indicar ELF de 64 bits para AArch64. Se o GN ou o Ninja falhar, guarde o log completo: a configuração cross-compile do Chromium/Ash para este alvo ainda é experimental e não deve ser considerada aprovada antes dessa validação.

### Passo 4 — buscar os componentes originais do ChromeOS

```bash
bash scripts/fetch_chromeos_platform_sources.sh
```

Isso baixa os repositórios upstream Platform2 e libapps (Terminal/hterm). Baixar o código não significa que os daemons já estejam adaptados ou funcionando no Android.

## Como gerar o APK completo — etapa ainda bloqueada

O APK verdadeiro só poderá ser gerado depois destes itens estarem implementados e testados:

1. Binário Chromium/Ash ARM64 e bibliotecas/assets necessários, empacotados em um runtime Linux compatível.
2. Serviço Android que inicia e supervisiona a sessão Ash real.
3. Ponte de display para mostrar a sessão Ash na tela do telefone, sem substituir a interface por uma tela desenhada em Java.
4. Integração de toque, teclado, mouse/gestos, rotação, clipboard e ciclo de vida.
5. Integração Android para armazenamento, áudio, rede e permissões, respeitando os drivers e HALs do Infinix.
6. Terminal conectado a um shell Linux real; Settings e Files conectados aos serviços reais disponíveis.
7. Processo de build que empacota esses componentes no APK e valida instalação/atualização no X6882.

**Depois** dessas condições, será criado um workflow manual chamado **Build ChromiumOS Mobile APK**. O procedimento será: abrir o separador **Actions**, escolher esse workflow, tocar em **Run workflow**, selecionar a branch `main` e iniciar. O APK assinado será publicado na secção **Releases** e/ou como artefacto da execução. Esse workflow ainda não existe porque hoje ele produziria somente o protótipo genérico.

## O que executar no GitHub agora

Para verificar que os scripts e documentos estão consistentes:

1. Abra **Actions** no repositório.
2. Escolha **Validate ChromiumOS Android Port Sources**.
3. Toque em **Run workflow** e selecione `main`.
4. Aguarde o resultado verde.

Esse teste valida os arquivos; **não entrega APK**.

## Fontes upstream

- Chromium/Ash: https://chromium.googlesource.com/chromium/src.git
- ChromeOS Platform2: https://chromium.googlesource.com/chromiumos/platform2.git
- Terminal/hterm: https://chromium.googlesource.com/apps/libapps.git
- Guia oficial de build ChromeOS/Linux: https://chromium.googlesource.com/chromium/src/+/main/docs/chromeos_build_instructions.md
- Requisitos de build Linux do Chromium: https://chromium.googlesource.com/chromium/src/+/main/docs/linux/build_instructions.md
