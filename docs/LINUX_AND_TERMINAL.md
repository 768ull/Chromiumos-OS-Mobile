# Linux, Terminal e aplicativos

O projeto pretende hospedar o Terminal original do ChromeOS, ligado a um ambiente Linux ARM64 real dentro do aplicativo. Essa integração ainda está em desenvolvimento.

## Kernel visto pelo terminal

Há dois caminhos possíveis, que não devem ser confundidos:

- **Userland rootless sobre Android:** executa programas ARM64 usando o kernel Linux que já está rodando no Android. Comandos como `uname -r` mostram o kernel hospedeiro. Isso não concede root, não permite carregar módulos OEM nem transforma o kernel Android em kernel ChromiumOS.
- **Debian ARM64 via PRoot:** quando um binário ou pacote exige glibc, um rootfs Debian pode ser executado com PRoot sobre o mesmo kernel Android. Não é uma VM nem Crostini e não dá acesso privilegiado aos drivers.
- **Máquina virtual:** o Linux convidado usa o kernel virtualizado que acompanha a VM. O Android continua controlando o hardware físico.

## Base Android investigada

O DroidDesk contém um bootstrap ARM64 do Termux e um servidor X11 embutido baseado em Termux:X11. A documentação atual do projeto diz que o modo sem root usa um userland Termux nativo; PRoot é usado quando se configura o ambiente Debian opcional. O coletor do repositório baixa o bootstrap e os componentes nativos relevantes, com as licenças.

Isso é uma base técnica para o terminal Linux e a tela gráfica, não é o desktop ChromeOS. A interface final pretendida continua sendo o Ash original compilado a partir de chromium/src.

## Terminal ChromeOS

A UI Terminal/hterm original vem de `apps/libapps/terminal/` e `apps/libapps/hterm/`. Ela precisa ser conectada a um shell real no userland ARM64 ou no Debian via PRoot; copiar a página Terminal sem o backend não cria um terminal funcional.

## Pacotes e aplicativos

Quando a distribuição Debian ARM64 estiver integrada:
- `.deb`: instalar com `apt` dentro do Debian.
- `.tar.gz` / código-fonte: extrair e compilar se arquitetura e dependências forem compatíveis.
- AppImage, Flatpak e RPM: dependem do runtime e das bibliotecas incluídas.
- `.crx` e PWAs: dependem do Chromium e da integração de sessão gráfica.

Pacotes do Android continuam sendo instalados pelo Android. Pacotes Linux não modificam o kernel nem os drivers OEM do host.

## ChromiumOS/Ash

A intenção é compilar a interface ChromiumOS/Ash no modo Linux/ChromeOS para ARM64. A documentação oficial informa que partes dos serviços ChromeOS ficam em stubs e a UI roda numa janela X11. Isso não equivale a Crostini nem a um Chromebook completo.

## Virtualização e segurança

Crostini depende de uma pilha de VM, ferramentas host e guest. Não anunciaremos Concierge/Cicerone, crosvm, Termina, LXD ou KVM como funcionais antes de implementação e testes reais no X6882. Userland rootless e Debian/PRoot são alternativas distintas e terão suas limitações identificadas.
