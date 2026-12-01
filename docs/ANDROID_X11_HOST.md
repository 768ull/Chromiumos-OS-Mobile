# Backend gráfico X11 nativo no Android

## O que foi integrado

O projeto agora prepara o backend Android baseado em Termux:X11/DroidDesk, fixado no commit `5dd59ff861cea6995c84d1909e2935f3900e1e37`:

- `LorieView`: SurfaceView/OpenGL que recebe o framebuffer do X server.
- `libXlorie.so` e bibliotecas ARM64 necessárias.
- `X11ServerService`: executa o X server em processo Android separado.
- `X11ServiceClient`: conecta o processo de interface ao servidor por Binder/FD.
- `X11InputController`: encaminha toque, teclado, mouse e gestos.
- `AshX11SurfaceView`: contêiner de tela Android que não desenha uma interface substituta; ele apenas exibe o X11 e encaminha entrada.

O script `scripts/integrate_android_x11_host.sh` baixa o projeto doador no commit fixado, copia os fontes/nativos necessários e mantém os arquivos de licença em `third_party/droiddesk-host/`.

## O que isso ainda não faz

O backend X11 não é o desktop Chromebook. Ainda é preciso fornecer e iniciar o binário Chromium com Ash ARM64 e adaptar os serviços esperados. A Activity principal permanece sem abrir Ash enquanto o executável real e seu runtime não estiverem empacotados.

O script não copia o desktop XFCE/DroidDesk e não inclui a interface Flutter do doador.

## Build de integração

No checkout Linux:

```bash
bash scripts/integrate_android_x11_host.sh
gradle :app:assembleStandardDebug
```

O Gradle compila o Kotlin, Java, AIDL e empacota as bibliotecas `arm64-v8a`. Isso valida a camada Android de vídeo/entrada; não comprova a execução do Ash.

## Licenças

DroidDesk/Termux:X11 usa GPL-3.0; o projeto doador também identifica componentes PRoot sob GPL-2.0. Os avisos e arquivos LICENSE foram preservados. Os fontes Chromium/ChromeOS mantêm suas licenças upstream BSD/GPL/Apache por diretório/componente.

