# Nota de migração: antiga compilação de imagem nativa

Este documento descrevia um porte para inicializar ChromiumOS diretamente no X6882. Esse caminho não é o objetivo da arquitetura atual.

O projeto agora prepara um **APK Android hospedeiro**. O Android continua sendo o sistema operacional do telefone e conserva seu kernel, seus drivers e seus serviços. A sessão Linux/Ash deverá funcionar como ambiente convidado, condicionada a um backend validado.

Use o documento atual:
- [Construir o aplicativo Android](BUILDING_ANDROID_APP.md)
- [Arquitetura do hospedeiro e ambiente convidado](ANDROID_HOST_ARCHITECTURE.md)

A antiga rotina `scripts/build-chromiumos.sh` foi desativada deliberadamente para impedir que uma imagem ARM64 genérica seja apresentada como instalável no X6882.
