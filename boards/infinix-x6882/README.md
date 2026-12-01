# Perfil do Infinix HOT 50 (X6882) — aparelho hospedeiro

| Item | Referência inicial |
|---|---|
| Dispositivo | Infinix HOT 50 (X6882) |
| SoC | MediaTek MT6789 / Helio G100 |
| CPU | ARM64, Cortex-A76 + Cortex-A55 |
| GPU | ARM Mali-G57 MC2 |
| Tela | 1080 × 2460, touchscreen |
| Android informado | Android 14 |
| ABI esperada | `arm64-v8a` |

Este é o perfil de **um Android hospedeiro**, não uma configuração de placa para inicializar ChromiumOS diretamente.

## Regra de arquitetura

O Android permanece responsável pelo kernel Linux em execução, pelos módulos do fabricante, pelo HAL e pelos serviços de hardware da Infinix/MediaTek. O APK não pode carregar livremente drivers de kernel nem substituir os módulos do fabricante.

O aplicativo deve acessar:
- tela e eventos de toque pelas APIs Android;
- áudio pelas APIs Android;
- rede pelas APIs Android;
- arquivos por Storage Access Framework / armazenamento privado;
- câmera e sensores pelas APIs Android, com permissões e consentimento;
- teclado físico, mouse e demais dispositivos de entrada pelos mecanismos Android.

Um sistema Linux convidado verá dispositivos virtuais ou pontes explícitas. Ele não herdará automaticamente os drivers Android, HALs ou acesso direto ao Mali/MediaTek.

## Virtualização: ainda não presumida

O aplicativo coleta indícios de:
- suporte de sistema ao Android Virtualization Framework;
- nós `/dev/kvm` e `/dev/gzvm`;
- leitura/escrita aparente desses nós;
- ABI, versão Android, touchscreen e espaço disponível.

Esses indícios não garantem acesso real ao hypervisor. O AVF usa APIs de sistema e permissões restritas; `/dev/kvm` ou `/dev/gzvm` pode estar ausente ou bloqueado por permissões/SELinux. Só um teste real no aparelho pode validar o backend.

## Origem dos dados de kernel

Os repositórios Android/LineageOS e os binários de kernel investigados anteriormente permanecem como referências para descobrir versão, módulos e compatibilidade. Um `Image.gz`, DTB ou conjunto de módulos pré-compilados não equivale a uma árvore completa de código-fonte, nem autoriza instalar esse kernel dentro do APK.

Veja:
- [Situação do kernel de referência](KERNEL_PORT_STATUS.md)
- [Arquitetura Android hospedeira](../../docs/ANDROID_HOST_ARCHITECTURE.md)
- [Coleta de informações do aparelho](../../docs/DEVICE_INFO_COLLECTION.md)
