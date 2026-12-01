# Assinatura do APK e compatibilidade de instalação

O workflow `.github/workflows/build-android-apk.yml` valida os quatro GitHub Secrets, decodifica o JKS no runner temporário e usa o `apksigner` para assinar os APKs. A chave privada não é gravada no repositório nem publicada.

## Secrets necessários

- `ANDROID_KEYSTORE_BASE64`: JKS codificado em Base64.
- `ANDROID_KEYSTORE_PASSWORD`: senha do keystore.
- `ANDROID_KEY_ALIAS`: alias da chave.
- `ANDROID_KEY_PASSWORD`: senha da chave.

## Esquemas de assinatura

O workflow aplica explicitamente V1, V2, V3 e V4. As assinaturas V1/V2/V3 ficam no APK; a assinatura V4 fica no arquivo complementar `.apk.idsig`. O workflow valida V1, V2 e V3 com `apksigner verify` e exige a presença dos arquivos V4.

## Pacotes distribuídos

A Release contém duas variantes:

- **APK padrão** — pacote `org.chromiumos.mobile`. Serve para atualizar uma instalação existente somente quando ela usa exatamente o mesmo certificado e tem versão anterior compatível.
- **APK standalone** — pacote `org.chromiumos.mobile.separate`. É uma instalação separada para aparelhos que já tenham outro app com o identificador padrão. Não substitui nem atualiza o app conflitante.

As duas variantes usam a mesma chave de release e o mesmo `versionCode`. As futuras atualizações do APK standalone devem continuar usando o pacote `org.chromiumos.mobile.separate` e a mesma chave.

## Erro de conflito do Android

O Android bloqueia uma atualização se o pacote já instalado tem uma assinatura diferente. Não é possível corrigir isso apenas trocando a versão ou a assinatura do APK novo: seria necessário usar o certificado original do aplicativo instalado. A variante standalone permite instalar o ChromiumOS Mobile sem remover esse aplicativo.

A chave usada pelo APK não assina kernel, firmware, imagens de VM ou partições AVB.
