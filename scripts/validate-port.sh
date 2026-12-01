#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"

required=(
  README.md
  docs/ANDROID_HOST_ARCHITECTURE.md
  docs/BUILDING_ANDROID_APP.md
  docs/BUILD_APK.md
  docs/LINUX_AND_TERMINAL.md
  docs/DEVICE_INFO_COLLECTION.md
  docs/SIGNING_SCOPE.md
  docs/IMPLEMENTATION_STATUS.md
  docs/BACKEND_SELECTION.md
  docs/CHROMEOS_ANDROID_PORT.md
  source/README.md
  source/UPSTREAM_COMPONENTS.md
  source/ANDROID_PORT_COMPONENTS.md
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
  .github/workflows/collect-port-sources.yml
  scripts/fetch_port_components.sh
  scripts/fetch_chromium_ash.sh
  scripts/build_chromium_ash_arm64.sh
  scripts/fetch_chromeos_platform_sources.sh
  scripts/run_chromium_ash.sh
)
for path in "${required[@]}"; do
  test -s "$ROOT/$path" || { echo "Arquivo obrigatório ausente: $path" >&2; exit 1; }
done

bash -n "$ROOT/scripts/fetch_port_components.sh"
bash -n "$ROOT/scripts/fetch_chromium_ash.sh"
bash -n "$ROOT/scripts/build_chromium_ash_arm64.sh"
bash -n "$ROOT/scripts/fetch_chromeos_platform_sources.sh"
bash -n "$ROOT/scripts/run_chromium_ash.sh"

grep -q 'com.android.application' "$ROOT/app/build.gradle.kts"
grep -q 'Build.SUPPORTED_ABIS' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q '/dev/kvm' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q '/dev/gzvm' "$ROOT/app/src/main/java/org/chromiumos/mobile/runtime/RuntimeCapabilityProbe.java"
grep -q 'workflow_dispatch' "$ROOT/.github/workflows/build-android-apk.yml"
grep -q 'workflow_dispatch' "$ROOT/.github/workflows/collect-port-sources.yml"
grep -q 'linux-chromeos' "$ROOT/docs/ANDROID_HOST_ARCHITECTURE.md"
grep -q 'chromium/src/ash' "$ROOT/source/ANDROID_PORT_COMPONENTS.md"

echo "Validação estática das fontes ChromiumOS e do coletor de componentes concluída."
echo "Este workflow não compila nem publica APK."
