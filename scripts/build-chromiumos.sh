#!/usr/bin/env bash
set -euo pipefail

cat >&2 <<'MSG'
Este script antigo não deve mais inicializar um porte ChromiumOS diretamente no X6882.
A arquitetura atual é um APK Android hospedeiro. O Android continua usando o kernel e
os drivers originais do aparelho. Para preparar o caminho experimental da interface Ash,
consulte docs/ANDROID_HOST_ARCHITECTURE.md e docs/BUILDING_ANDROID_APP.md.
A compilação do APK é feita pelo workflow manual .github/workflows/build-android-apk.yml.
Nenhuma imagem convidada está incluída nesta etapa.
MSG

exit 2
