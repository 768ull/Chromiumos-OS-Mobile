#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_ROOT="${CHROMIUM_SOURCE_ROOT:-$REPO_ROOT/.cache/chromium}"
OUT_DIR="${CHROMIUM_OUT_DIR:-$SOURCE_ROOT/src/out/chromeos-mobile-arm64}"
CHROME_BIN="${CHROMIUM_BINARY:-$OUT_DIR/chrome}"
WIDTH="${ASH_WIDTH:-1080}"
HEIGHT="${ASH_HEIGHT:-2400}"
PROFILE_DIR"="${ASH_PROFILE_DIR:-$HOME/.local/share/chromiumos-mobile-ash}"
if [[ ! -x "$CHROME_BIN" ]]; then
  echo "Binario Ash/Chrome ausente: $CHROME_BIN" >&2
  echo "Compile primeiro com scripts/build_chromium_ash_arm64.sh." >&2
  exit 2
fi
if [[ -z "${DISPLAY:-}" ]]; then
  echo "DISPLAY não definido. linux-chromeos upstream precisa de X11/Xwayland." >&2
  echo "A ponte gráfica Android ainda precisa estar ativa antes de executar Ash." >&2
  exit 2
fi
mkdir -p "$PROFILE_DIR"
exec "$CHROME_BIN" \
  --user-data-dir="$PROFILE_DIR" \
  --no-first-run \
  --use-system-clipboard \
  --ash-debug-shortcuts \
  --ash-host-window-bounds="0+0-${WIDTH}x${HEIGHT}" \
  "$@"
