#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"

required=(
  README.md
  docs/ANDROID_HOST_ARCHITECTURE.md
  docs/BUILDING_ANDROID_APP.md
  docs/LINUX_AND_TERMINAL.md
  docs/DEVICE_INFO_COLLECTION.md
  docs/SIGNING_SCOPE.md
  docs/IMPLEMENTATION_STATUS.md
  docs/BACKEND_SELECTION.md
  app/build.gradle.kts
  app/src/main/AndroidManifest.xml
  app/src/main/java/org/chromiumos/mobile/MainActivity.java
  app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java
  app/src/main/java/org/chromiumos/mobile/runtime/GuestRuntimeController.java
  app/src/main/res/values/styles.xml
  settings.gradle.kts
  build.gradle.kts
  gradle.properties
  .github/workflows/build-android-apk.yml
)
for path in "${required[@]}"; do
  test -s "$ROOT/$path" || { echo "Arquivo obrigatório ausente: $path" >&2; exit 1; }
done

grep -q 'com.android.application' "$ROOT/app/build.gradle.kts"
grep -q 'Build.SUPPORTED_ABIS' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q '/dev/kvm' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q '/dev/gzvm' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q 'workflow_dispatch' "$ROOT/.github/workflows/build-android-apk.yml"
grep -q 'linux-chromeos' "$ROOT/docs/ANDROID_HOST_ARCHITECTURE.md"
bash -n "$ROOT/scripts/collect-x6882-facts.sh"
bash -n "$ROOT/scripts/build-chromiumos.sh"

echo "Validação estática da arquitetura Android hospedeira concluída."
