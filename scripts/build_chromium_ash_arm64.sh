#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_ROOT="${CHROMIUM_SOURCE_ROOT:-$REPO_ROOT/.cache/chromium}"
DEPOT_TOOLS_DIR="${DEPOT_TOOLS_DIR:-$REPO_ROOT/.cache/depot_tools}"
SRC_DIR="$SOURCE_ROOT/src"
OUT_DIR="${CHROMIUM_OUT_DIR:-$SRC_DIR/out/chromeos-mobile-arm64}"
if [[ ! -d "$SRC_DIR/.git" ]]; then
  echo "Chromium source ausente. Execute: bash scripts/fetch_chromium_ash.sh" >&2
  exit 2
fi
if [[ ! -x "$DEPOT_TOOLS_DIR/autoninja" ]]; then
  echo "depot_tools/autoninja ausente: $DEPOT_TOOLS_DIR" >&2
  exit 2
fi
if [[ "$(uname -s)" != "Linux" ]]; then
  echo "Use um host Linux para compilar Chromium." >&2
  exit 2
fi
mkdir -p "$OUT_DIR"
cat > "$OUT_DIR/args.gn" <<'GN_ARGS'
target_os = "chromeos"
target_cpu = "arm64"
is_chromeos_device = false
is_debug = false
is_component_build = false
is_official_build = false
symbol_level = 0
blink_symbol_level = 0
GN_ARGS
export PATH="$DEPOT_TOOLS_DIR:$PATH"
cd "$SRC_DIR"
gn gen "$OUT_DIR"
autoninja -C "$OUT_DIR" chrome
CHROME_BIN="$OUT_DIR/chrome"
if [[ ! -x "$CHROME_BIN" ]]; then
  echo "O build terminou sem produzir $CHROME_BIN" >&2
  exit 1
fi
command -v file >/dev/null 2>&1 || { echo "Instale 'file'." >&2; exit 2; }
file "$CHROME_BIN"
if command -v readelf >/dev/null 2>&1; then
  readelf -h "$CHROME_BIN" | grep -E 'Class:|Machine:'
fi
echo "Saída compilada: $CHROME_BIN"
echo "Build ARM64 experimental; confirme ELF AArch64 antes de usar no X6882."
