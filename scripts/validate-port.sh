#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
BOARD="$ROOT/boards/infinix-x6882"
OVERLAY="$BOARD/overlay"

test -s "$ROOT/README.md"
test -s "$BOARD/README.md"
test -s "$BOARD/KERNEL_PORT_STATUS.md"
test -s "$BOARD/DEVICE_SOURCES.md"
test -s "$ROOT/docs/LINUX_AND_TERMINAL.md"
test -s "$ROOT/docs/BUILDING_NATIVE_IMAGE.md"
test -s "$ROOT/docs/DEVICE_INFO_COLLECTION.md"
test -s "$ROOT/assets/branding/chromiumos-mobile-icon.svg"
test -s "$OVERLAY/metadata/layout.conf"
test -s "$OVERLAY/toolchain.conf"
test -s "$OVERLAY/profiles/base/parent"
test -s "$OVERLAY/profiles/base/make.defaults"
test -s "$OVERLAY/profiles/base/packages"
grep -q 'aarch64-cros-linux-gnu' "$OVERLAY/toolchain.conf"
grep -q 'arm64' "$OVERLAY/profiles/base/make.defaults"
grep -q 'chromiumos/manifest' "$ROOT/scripts/build-chromiumos.sh"
grep -q 'X6882_KERNEL_SOURCE' "$ROOT/scripts/build-chromiumos.sh"
if grep -R -n 'assembleDebug\|assembleRelease\|Android APK Build' "$ROOT/.github/workflows"; then
  echo "Workflow Android APK antigo ainda habilitado." >&2
  exit 1
fi
bash -n "$ROOT/scripts/build-chromiumos.sh"
bash -n "$ROOT/scripts/collect-x6882-facts.sh"
echo "Validação estática do porte nativo concluída."
