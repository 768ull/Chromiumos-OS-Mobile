#!/usr/bin/env bash
# Package the real linux-chromeos ARM64 executable and runtime resources.
set -euo pipefail
REPO_ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
OUT_DIR="${CHROMIUM_OUT_DIR:-$REPO_ROOT/.cache/chromium/src/out/chromeos-mobile-arm64}"
DEST="${1:-$REPO_ROOT/.cache/ash-runtime-arm64.tar.zst}"
STAGE="$(mktemp -d)"
trap 'rm -rf "$STAGE"' EXIT

CHROME="$OUT_DIR/chrome"
if [[ ! -x "$CHROME" ]]; then
  echo "chrome ausente em $OUT_DIR. Compile primeiro." >&2
  exit 2
fi
command -v readelf >/dev/null 2>&1 || { echo "readelf ausente." >&2; exit 2; }
readelf -h "$CHROME" | grep -Eq 'Machine:.*AArch64' || {
  echo "O binário chrome não é AArch64." >&2
  exit 1
}

ROOTFS="$STAGE/rootfs"
BIN="$ROOTFS/usr/bin"
mkdir -p "$BIN"
install -m 0755 "$CHROME" "$BIN/chrome"

# Chrome locates its PAKs, ICU data, V8 snapshots, locales and bundled shared
# libraries beside the executable. Copy only runtime payloads, not build objects.
shopt -s nullglob
for file in "$OUT_DIR"/*.pak "$OUT_DIR"/*.dat "$OUT_DIR"/*.bin "$OUT_DIR"/*.json "$OUT_DIR"/*.so "$OUT_DIR"/*.so.*; do
  [[ -f "$file" ]] && cp -a "$file" "$BIN/"
done
for folder in locales resources swiftshader; do
  [[ -d "$OUT_DIR/$folder" ]] && cp -a "$OUT_DIR/$folder" "$BIN/"
done

cat > "$ROOTFS/ASH_BUILD_INFO.txt" <<EOF
ChromiumOS linux-chromeos ARM64 runtime
======================================
Source: https://chromium.googlesource.com/chromium/src.git
Source commit: $(git -C "$REPO_ROOT/.cache/chromium/src" rev-parse HEAD)
GN target_os: chromeos
GN target_cpu: arm64
ChromeOS device mode: false (linux-chromeos)
Ozone backend: X11
Executable: /usr/bin/chrome

This payload is a real Chrome/Ash build. ChromeOS hardware daemons are stubbed
in linux-chromeos mode. Debian ARM64/glibc is required; Android's Termux/Bionic
cannot load this glibc executable directly.
EOF

mkdir -p "$(dirname "$DEST")"
tar --zstd -C "$STAGE" -cf "$DEST" rootfs
sha256sum "$DEST" > "$DEST.sha256"
ls -lh "$DEST" "$DEST.sha256"
