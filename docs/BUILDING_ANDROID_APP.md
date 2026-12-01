# Construir o aplicativo Android

## Requisitos

- JDK 17
- Android SDK com API 35
- Gradle 8.9
- Linux, macOS ou Windows com ambiente Android configurado

O projeto usa uma Activity Android nativa em Java, sem dependências de interface de terceiros nesta primeira etapa.

## Compilar localmente

Na raiz do repositório:

```bash
gradle --version
gradle --no-daemon assembleDebug
```

O APK de depuração será gerado em:

```
app/build/outputs/apk/debug/app-debug.apk
```

O pacote inicial é apenas o aplicativo hospedeiro e seu diagnóstico. Ele **não** inclui uma distribuição Linux, uma VM, Chromium/Ash ou drivers adicionais. O botão de iniciar ambiente permanece desabilitado até que o backend e a imagem convidada estejam implementados.

## GitHub Actions

O workflow `.github/workflows/build-android-apk.yml` é executado manualmente por `workflow_dispatch`. Ele compila o APK de depuração e publica o arquivo como artifact. Não confundir esse APK de diagnóstico com a futura versão que executará um ambiente convidado.

## Assinatura e atualizações

O APK de depuração usa uma assinatura de depuração. Não é uma chave de lançamento permanente. Para atualizar uma instalação de release sem desinstalar, a mesma keystore de release precisa estar disponível e ser usada em todas as versões, com o mesmo `applicationId`. Consulte [Signing scope](SIGNING_SCOPE.md).

## Construir o ambiente convidado

A compilação do APK é independente da construção do guest. A UI ChromiumOS em Linux usa a modalidade `linux-chromeos` documentada pelo projeto Chromium; ela requer um checkout de Chromium, toolchain Linux e uma sessão gráfica compatível. Essa etapa ainda não está integrada ao APK e não é executada pelo workflow de APK.
