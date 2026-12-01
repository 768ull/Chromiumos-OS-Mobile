#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
SOURCE_ROOT="$REPO_ROOT/.cache/chromium"
DEPOT_TOOLS_DIR="$REPO_ROOT/.cache/depot_tools"
SRC_DIR="$SOURCE_ROOT/src"
OUT_DIR="$SRC_DIR/out/chromeos-mobile-arm64"
JOBS="${NINJA_BUILD_JOBS:-2}"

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
if [[ ! -f "$SRC_DIR/build/linux/sysroot_scripts/install-sysroot.py" ]]; then
  echo "Script oficial de instalação do sysroot não encontrado." >&2
  exit 2
fi

# Chromium cross-build on x86_64 requires the ARM64 Debian target sysroot.
python3 "$SRC_DIR/build/linux/sysroot_scripts/install-sysroot.py" --arch=arm64

mkdir -p "$OUT_DIR"
cat > "$OUT_DIR/args.gn" <<'GN_ARGS'
target_os = "chromeos"
target_cpu = "arm64"
is_chromeos_device = false
use_sysroot = true
ozone_auto_platforms = false
ozone_platform_x11 = true
# ChromeOS Ash preflight references Wayland integration tests whose GN target
# is declared only when ozone_platform_drm is enabled. X11 remains the runtime
# display selected by --ozone-platform=x11; DRM is enabled for target resolution.
ozone_platform_drm = true
is_debug = false
is_component_build = false
is_official_build = false
symbol_level = 0
blink_symbol_level = 0
v8_symbol_level = 0
GN_ARGS

export PATH="$DEPOT_TOOLS_DIR:$PATH"
cd "$SRC_DIR"
gn gen "$OUT_DIR"
autoninja -C "$OUT_DIR" -j "$JOBS" chrome

CHROME_BIN="$OUT_DIR/chrome"
if [[ ! -x "$CHROME_BIN" ]]; then
  echo "O build terminou sem produzir $CHROME_BIN" >&2
  exit 1
fi
command -v file >/dev/null 2>&1 || { echo "Instale 'file'." >&2; exit 2; }
command -v readelf >/dev/null 2>&1 || { echo "Instale 'binutils' (readelf)." >&2; exit 2; }

file "$CHROME_BIN"
ELF_HEADER="$(readelf -h "$CHROME_BIN")"
printf '%s\n' "$ELF_HEADER" | grep -E 'Class:|Machine:'
if ! printf '%s\n' "$ELF_HEADER" | grep -Eq 'Machine:.*AArch64'; then
  echo "ERRO: o binário não é AArch64; não empacote para o X6882." >&2
  exit 1
fi

echo "Saída compilada e identificada como AArch64: $CHROME_BIN"
echo "Configuração: linux-chromeos ARM64 com Ozone/X11."
