# Teste de compilação da camada Android X11

Workflow: **Build Android X11 Host Integration (compile test)**.

Ele baixa o Termux:X11/DroidDesk no commit fixado, copia para o módulo Android os fontes Java/Kotlin/AIDL e as bibliotecas nativas ARM64, preserva as licenças e compila a variante Android de teste.

O teste verifica se o APK contém `libXlorie.so` e `libproot.so`.

**Não é ainda o APK Chromebook:** o workflow não contém o binário Chromium/Ash nem inicia a sessão. Ele só valida que a infraestrutura Android necessária para apresentar a tela X11 e encaminhar toque/teclado foi integrada e empacotada corretamente.

O script de importação pode ser executado em Linux com:

~~~bash
bash scripts/integrate_android_x11_host.sh
gradle :app:assembleStandardDebug
~~~

Fontes doadoras fixadas:
- https://github.com/orailnoor/DroidDesk
- commit `5dd59ff861cea6995c84d1909e2935f3900e1e37`
- GPL-3.0; manter `LICENSE`, `LICENSES/` e avisos de componentes.
