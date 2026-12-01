# Construir o APK ChromiumOS Mobile

## Fluxo automático

1. **Collect ChromiumOS Android Port Sources** busca os diretórios originais de Ash, Settings, Files, Platform2, Terminal/hterm, servidor X11 e bootstrap ARM64.
2. **Build ChromiumOS Ash ARM64 Runtime** tenta compilar o executável original chrome em modo linux-chromeos, ARM64, Ozone/X11, e empacota binário, bibliotecas e recursos.
3. **Build and publish ChromiumOS Ash Android APK** só roda após o segundo workflow terminar com sucesso. Baixa o payload, incorpora-o ao APK, importa X11/Termux, compila a Activity nativa, assina com a chave release cadastrada nos Secrets (V1/V2/V3/V4) e publica uma pré-versão em Releases.

Abra [GitHub Actions](https://github.com/768ull/Chromiumos-OS-Mobile/actions) para acompanhar os três fluxos. Nenhum upload manual de arquivos de código é necessário.

## Situação validada

A camada X11 + bootstrap ARM64 já compilou no run [46610984949](https://github.com/768ull/Chromiumos-OS-Mobile/actions/runs/46610984949). A Activity e o controlador que iniciam Ash estão sendo validados num build Android subsequente.

O build de Chromium/Ash ARM64 está sendo executado no runner gratuito com espaço de disco temporariamente ampliado. A expansão passou, a verificação de espaço passou e o checkout de Chromium está em andamento; ainda não existe binário Ash confirmado.

## Arquitetura e limites

- O aplicativo usa servidor X11 nativo Android para exibir o desktop e encaminhar toque/teclado.
- Termux fornece userland ARM64; Debian ARM64/PRoot hospeda o chrome glibc.
- Android mantém kernel, drivers MediaTek/Infinix, HALs e firmware.
- O modo upstream linux-chromeos contém Ash original mas tem serviços ChromeOS stub e não é um Chromebook completo.
- PRoot não fornece o sandbox de uma VM; o primeiro build usa no-sandbox.
- Aceleração Mali e integrações OEM ainda precisam de validação no X6882.

O APK final só será publicado pelo workflow encadeado se o Ash ARM64 for realmente compilado e empacotado. Se o checkout/build exceder o disco do runner gratuito, o workflow termina com erro e não publica APK falso.
