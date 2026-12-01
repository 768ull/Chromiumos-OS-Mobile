# Assinatura do APK e publicação em Releases

O workflow `.github/workflows/build-android-apk.yml` gera a variante **release**, usando a identidade Android armazenada nos GitHub Secrets. Não usa a chave automática de depuração.

## Secrets necessários

Configure estes quatro nomes em **Settings → Secrets and variables → Actions → Repository secrets**:

- `ANDROID_KEYSTORE_BASE64`: arquivo JKS codificado em Base64, sem senha embutida.
- `ANDROID_KEYSTORE_PASSWORD`: senha do keystore.
- `ANDROID_KEY_ALIAS`: alias da chave dentro do JKS.
- `ANDROID_KEY_PASSWORD`: senha da chave.

O workflow decodifica o JKS apenas no diretório temporário do runner, valida o alias com `keytool`, e não grava o keystore no repositório nem nos artifacts. Não coloque senhas no código ou em logs.

**Atenção:** os nomes acima precisam corresponder exatamente aos nomes cadastrados nos Secrets. O workflow não consegue ler nem listar os valores secretos do GitHub.

## Esquemas de assinatura

O Gradle está configurado para habilitar:
- V1 (JAR signing)
- V2 (APK Signature Scheme v2)
- V3 (APK Signature Scheme v3)
- V4 (APK Signature Scheme v4)

O APK e o arquivo complementar `.idsig` V4 são preparados como assets da Release. A etapa de verificação executa `apksigner verify` antes da publicação.

## Publicação e atualizações

Após a compilação, o workflow cria/atualiza uma GitHub Release com o APK, o `.idsig` e um SHA-256. A página **Releases** do repositório passa a exibir a versão e os arquivos para download.

Todas as versões instaláveis por cima da anterior precisam usar a mesma keystore, o mesmo alias e o mesmo `applicationId` (`org.chromiumos.mobile`). O `versionCode` aumenta a cada execução do workflow.

O repositório não deve inventar nem regenerar uma chave de release desconhecida. Se a chave anterior foi usada em alguma instalação já distribuída, somente a mesma chave permite uma atualização sem desinstalar.

Segredos de APK não assinam kernel, firmware, imagem de VM, ChromiumOS ou partições AVB.
