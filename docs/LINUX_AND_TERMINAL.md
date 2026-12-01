# Linux, Terminal e aplicativos

O projeto pretende oferecer um ambiente Linux ARM64 **dentro do aplicativo Android**, mas esse ambiente ainda não está empacotado.

## Terminal

A Activity Android será o gerenciador da sessão e a ponte para tela/entrada. O terminal Linux real deverá executar no ambiente convidado, não como um texto falso nem como `/system/bin/sh` apresentado como se fosse Linux independente.

## Pacotes e aplicativos

Quando uma distribuição convidada Debian ARM64 estiver integrada:
- `.deb`: instalar com `apt` dentro do Debian convidado.
- `.tar.gz` / código-fonte: extrair e compilar quando arquitetura e dependências forem compatíveis.
- AppImage, Flatpak e RPM: dependem do runtime e das bibliotecas que forem incluídas no guest.
- `.crx` e PWAs: dependem do Chromium e da integração de sessão gráfica.

Pacotes do próprio Android continuam sendo instalados pelo Android. Pacotes Linux não podem modificar o kernel ou os drivers OEM do host.

## ChromiumOS/Ash

A intenção é compilar a interface ChromiumOS/Ash com o modo Linux/ChromeOS, se a combinação ARM64 + backend gráfico for viável. A documentação oficial informa que nesse modo partes dos serviços do sistema são stubs e a UI roda em uma janela Linux. Isso não equivale a Crostini nem a um Chromebook completo.

## Virtualização e segurança

Crostini normalmente depende de uma pilha de VM, ferramentas host e guest. Não anunciaremos Concierge/Cicerone, crosvm, Termina, LXD ou KVM como funcionais antes de uma implementação integrada e de testes reais no X6882. Um container rootless é uma alternativa diferente e terá nome/limitações próprios.
