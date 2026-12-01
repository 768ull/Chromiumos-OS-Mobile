#!/usr/bin/env bash
# Fetch selected upstream sources for the Android-hosted Ash port.
# Large trees stay out of this repository's Git history.
set -euo pipefail

SCRIPT_DIR="$(cd -- "$(dirname -- "$0")" && pwd)"
ROOT="$(cd -- "$SCRIPT_DIR/.." && pwd)"
OUT=""
if [[ "$#" -ge 1 ]]; then
  OUT="$1"
fi
if [[ -z "$OUT" ]]; then
  OUT="$ROOT/.cache/port-sources"
fi
mkdir -p "$OUT"
OUT="$(cd "$OUT" && pwd)"
export GIT_TERMINAL_PROMPT=0

clone_sparse() {
  local name="$1"
  local url="$2"
  local dest="$OUT/$name"
  shift 2

  # The previous run intentionally removes .git. Recreate the sparse clone cleanly.
  rm -rf "$dest"
  git clone --filter=blob:none --depth=1 --sparse "$url" "$dest"
  git -C "$dest" sparse-checkout set "$@"
  git -C "$dest" rev-parse HEAD > "$OUT/$name.REVISION"
  rm -rf "$dest/.git"
  echo "Fetched $name: $(cat "$OUT/$name.REVISION")"
}

echo "== Chromium Ash, Settings and Files source paths =="
clone_sparse chromium-src https://chromium.googlesource.com/chromium/src.git \
  ash \
  chrome/browser/resources/settings \
  chrome/browser/ui/webui/settings \
  ui/file_manager \
  ash/webui/file_manager \
  chrome/browser/ash/file_manager \
  chromeos/ash/components/dbus \
  chromeos/ash/components/system_web_apps

echo "== ChromeOS platform services and System API =="
clone_sparse platform2 https://chromium.googlesource.com/chromiumos/platform2.git \
  system_api \
  crosh \
  vm_tools/sommelier \
  power_manager \
  shill \
  cros-disks

echo "== Original ChromeOS Terminal and hterm =="
clone_sparse libapps https://chromium.googlesource.com/apps/libapps.git \
  terminal \
  hterm

echo "== Android ARM64 X11/PRoot host donor (GPL-3.0) =="
DROIDDESK="$OUT/droiddesk-host"
DROIDDESK_PIN="5dd59ff861cea6995c84d1909e2935f3900e1e37"
rm -rf "$DROIDDESK"
git clone --filter=blob:none --depth=1 --no-checkout https://github.com/orailnoor/DroidDesk.git "$DROIDDESK"
git -C "$DROIDDESK" fetch --depth=1 origin "$DROIDDESK_PIN"
git -C "$DROIDDESK" sparse-checkout init --cone
git -C "$DROIDDESK" sparse-checkout set \
  LICENSE \
  LICENSES \
  app/assets/bootstrap-aarch64.zip \
  app/android/app/src/main/aidl/com/orailnoor/droiddesk/x11 \
  app/android/app/src/main/java/com/termux/x11 \
  app/android/app/src/main/jniLibs/arm64-v8a \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/x11 \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/runtime \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/service
git -C "$DROIDDESK" checkout --detach "$DROIDDESK_PIN"
git -C "$DROIDDESK" rev-parse HEAD > "$OUT/droiddesk-host.REVISION"
rm -rf "$DROIDDESK/.git"
echo "Fetched DroidDesk host: $(cat "$OUT/droiddesk-host.REVISION")"

cat > "$OUT/UPSTREAMS.txt" <<EOF
ChromiumOS Mobile — fetched source provenance
==============================================
Generated at: $(date -u +%Y-%m-%dT%H:%M:%SZ)

chromium/src (Ash, Settings, Files):
  https://chromium.googlesource.com/chromium/src.git
  commit: $(cat "$OUT/chromium-src.REVISION")

chromiumos/platform2 (System API, Crosh, Sommelier, daemons):
  https://chromium.googlesource.com/chromiumos/platform2.git
  commit: $(cat "$OUT/platform2.REVISION")

apps/libapps (Terminal/hterm):
  https://chromium.googlesource.com/apps/libapps.git
  commit: $(cat "$OUT/libapps.REVISION")

DroidDesk (Android ARM64 X11/PRoot host donor):
  https://github.com/orailnoor/DroidDesk
  commit: $(cat "$OUT/droiddesk-host.REVISION")
  License: GPL-3.0; preserve LICENSE, LICENSES and component-specific notices.
  This is only the Android display/runtime donor. It is not the ChromeOS interface.

The chromeos-linux project is a design reference for D-Bus service bridges only.
Its repository has no declared SPDX license, so its source code is not copied.

No firmware/kernel for the Infinix is downloaded. Android keeps ownership of
the phone kernel, vendor drivers and hardware services.
EOF

echo
echo "Source bundle prepared at: $OUT"
du -sh "$OUT"
