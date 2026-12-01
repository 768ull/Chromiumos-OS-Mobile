#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"

required=(
  README.md
  docs/ANDROID_HOST_ARCHITECTURE.md
  docs/BUILDING_ANDROID_APP.md
  docs/BUILD_APK.md
  docs/ANDROID_X11_HOST.md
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
  app/src/main/kotlin/org/chromiumos/mobile/graphics/AshX11SurfaceView.kt
  app/src/main/kotlin/org/chromiumos/mobile/runtime/AshSessionController.kt
  app/src/main/kotlin/org/chromiumos/mobile/runtime/AshSessionService.kt
  settings.gradle.kts
  build.gradle.kts
  gradle.properties
  .github/workflows/build-android-apk.yml
  .github/workflows/build-android-x11-host.yml
  .github/workflows/build-android-chromeos-apk.yml
  .github/workflows/build-ash-arm64.yml
  .github/workflows/collect-port-sources.yml
  scripts/fetch_port_components.sh
  scripts/integrate_android_x11_host.sh
  scripts/fetch_chromium_ash.sh
  scripts/build_chromium_ash_arm64.sh
  scripts/package_ash_runtime.sh
  scripts/fetch_chromeos_platform_sources.sh
  scripts/run_chromium_ash.sh
)
for path in "${required[@]}"; do
  test -s "$ROOT/$path" || { echo "Arquivo obrigatório ausente: $path" >&2; exit 1; }
done

for script in \
  fetch_port_components.sh integrate_android_x11_host.sh fetch_chromium_ash.sh \
  build_chromium_ash_arm64.sh package_ash_runtime.sh \
  fetch_chromeos_platform_sources.sh run_chromium_ash.sh; do
  bash -n "$ROOT/scripts/$script"
done

grep -q 'org.jetbrains.kotlin.android' "$ROOT/app/build.gradle.kts"
grep -q 'org.chromiumos.mobile.ash' "$ROOT/app/build.gradle.kts"
grep -q 'X11ServerService' "$ROOT/app/src/main/AndroidManifest.xml"
grep -q 'AshX11SurfaceView' "$ROOT/app/src/main/java/org/chromiumos/mobile/MainActivity.java"
grep -q 'AshSessionService' "$ROOT/app/src/main/java/org/chromiumos/mobile/MainActivity.java"
grep -q 'AshSessionService' "$ROOT/app/src/main/AndroidManifest.xml"
grep -q 'android.permission.INTERNET' "$ROOT/app/src/main/AndroidManifest.xml"
grep -q 'installAshRuntimeFromAsset' "$ROOT/app/src/main/kotlin/org/chromiumos/mobile/runtime/AshSessionController.kt"
grep -q 'workflow_run' "$ROOT/.github/workflows/build-android-chromeos-apk.yml"
grep -q 'ozone_platform_x11 = true' "$ROOT/scripts/build_chromium_ash_arm64.sh"
grep -q 'workflow_dispatch' "$ROOT/.github/workflows/build-ash-arm64.yml"
grep -q 'chromium/src/ash' "$ROOT/source/ANDROID_PORT_COMPONENTS.md"

echo "Validação estática do host Android, controlador Ash e pipeline ARM64 concluída."
echo "A validação não substitui o teste do binário Ash no aparelho."
