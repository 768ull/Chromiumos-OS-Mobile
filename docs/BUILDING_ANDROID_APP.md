# Construir e baixar o aplicativo Android

## Compilação e publicação automática

O workflow `.github/workflows/build-android-apk.yml` é acionado quando os arquivos do aplicativo/Gradle ou o próprio workflow mudam na branch `main`. Também pode ser iniciado manualmente em **Actions → Build and Publish Android Release APK → Run workflow**.

No acionamento manual, é possível informar uma tag como `v0.1.0`. Se deixar o campo vazio, o workflow cria uma tag baseada no número da execução (`v0.1.N`).

## Onde baixar o APK

Depois que todas as etapas terminarem com sucesso:
1. Abra a página principal do repositório.
2. Entre em **Releases** (Versões).
3. Abra a versão mais recente.
4. Baixe `ChromiumOS-Mobile-VERSÃO.apk`.

A Release também publica o arquivo complementar `.apk.idsig` de assinatura V4 e o checksum SHA-256. Para instalação por toque, use o arquivo `.apk`; o `.idsig` não substitui o APK.

## Assinatura

A compilação pública usa a chave de release guardada nos quatro GitHub Secrets descritos em [Signing scope](SIGNING_SCOPE.md). Se algum estiver ausente, se o Base64 estiver inválido ou se a senha/alias não corresponder ao JKS, o workflow falha **antes de publicar**.

O APK usa o mesmo `applicationId` em release (`org.chromiumos.mobile`) e aumenta o `versionCode` por execução. A chave de release deve permanecer a mesma para permitir instalar atualizações sem remover a versão anterior.

## O que esta versão contém

O APK atual é a base do aplicativo hospedeiro e do diagnóstico do Android. A distribuição Linux/Ash e o backend gráfico ainda não estão integrados. A publicação de um APK não significa que o desktop ChromiumOS já esteja funcional dentro dele.
