# Construir e baixar o aplicativo Android

## Compilação e publicação automática

O workflow `.github/workflows/build-android-apk.yml` compila duas variantes release e publica uma GitHub Release automaticamente. Ele roda após alterações no aplicativo/Gradle na branch `main` ou manualmente em **Actions → Build and Publish Android Release APK → Run workflow**.

## Onde baixar

Abra **Releases (Versões)** no repositório e escolha a versão mais recente. Cada versão publica:

- `ChromiumOS-Mobile-VERSÃO.apk`: pacote padrão `org.chromiumos.mobile`.
- `ChromiumOS-Mobile-VERSÃO-standalone.apk`: pacote separado `org.chromiumos.mobile.separate`.
- Arquivos `.idsig` de assinatura V4 e checksum SHA-256.

**Para evitar o conflito com outro aplicativo já instalado, baixe o arquivo que termina em `-standalone.apk`.** Ele instala como um aplicativo separado e não apaga o app que está no telefone. Futuras atualizações dessa instalação devem sempre usar a variante standalone.

O APK padrão só pode atualizar um pacote `org.chromiumos.mobile` que tenha exatamente o mesmo certificado de assinatura. Se o Android disser que há conflito, não desinstale o app antigo até ter certeza de que ele pode ser removido.

## Limite funcional desta compilação

O APK atual é a base do aplicativo hospedeiro e do diagnóstico do Android. O desktop ChromiumOS/Ash e o ambiente Linux ainda não foram integrados. A publicação do APK não significa que o desktop ChromiumOS já esteja funcional dentro dele.
