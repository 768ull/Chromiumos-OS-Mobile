#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")/.." && pwd)"
OUT="${1:-$ROOT/build-info/x6882-device-facts}"
ADB_SERIAL="${ADB_SERIAL:-}"

command -v adb >/dev/null 2>&1 || { echo "Instale Android platform-tools (adb) no computador de build." >&2; exit 1; }

if [[ -z "$ADB_SERIAL" ]]; then
  mapfile -t devices < <(adb devices | awk 'NR>1 && $2=="device" {print $1}')
  [[ "${#devices[@]}" -eq 1 ]] || {
    echo "Conecte somente o X6882 ou defina ADB_SERIAL com o serial escolhido." >&2
    exit 1
  }
  ADB_SERIAL="${devices[0]}"
fi

adb -s "$ADB_SERIAL" get-state >/dev/null
mkdir -p "$OUT"

# Deliberately collect only hardware/build facts. Do not collect IMEI, contacts,
# accounts, user files, Android ID or the full getprop dump.
props=(
  ro.product.model
  ro.product.device
  ro.board.platform
  ro.hardware
  ro.build.version.release
  ro.build.version.incremental
  ro.vendor.build.security_patch
  ro.boot.slot_suffix
  ro.boot.verifiedbootstate
  ro.boot.vbmeta.device_state
  ro.boot.dynamic_partitions
  ro.boot.bootdevice
)

{
  echo "X6882 read-only hardware inventory"
  echo "Collected: $(date -u +%FT%TZ)"
  echo
  for key in "${props[@]}"; do
    printf '%s=' "$key"
    adb -s "$ADB_SERIAL" shell getprop "$key" | tr -d '\r'
  done
  echo
  echo "[uname]"
  adb -s "$ADB_SERIAL" shell uname -a | tr -d '\r'
  echo
  echo "[proc-version]"
  adb -s "$ADB_SERIAL" shell cat /proc/version 2>/dev/null | tr -d '\r' || true
  echo
  echo "[selinux]"
  adb -s "$ADB_SERIAL" shell getenforce 2>/dev/null | tr -d '\r' || true
  echo
  echo "[loaded-kernel-modules]"
  adb -s "$ADB_SERIAL" shell cat /proc/modules 2>/dev/null | tr -d '\r' || true
  echo
  echo "[device-tree-compatible]"
  adb -s "$ADB_SERIAL" shell 'tr "\000" "\n" < /sys/firmware/devicetree/base/compatible' 2>/dev/null | tr -d '\r' || true
  echo
  echo "[partition-name-list]"
  adb -s "$ADB_SERIAL" shell 'ls -1 /dev/block/by-name 2>/dev/null' | tr -d '\r' || true
  echo
  echo "[vendor-dlkm-module-list]"
  adb -s "$ADB_SERIAL" shell 'ls -1 /vendor_dlkm/lib/modules 2>/dev/null' | tr -d '\r' || true
} > "$OUT/device-facts.txt"

if adb -s "$ADB_SERIAL" shell 'test -r /proc/config.gz' >/dev/null 2>&1; then
  adb -s "$ADB_SERIAL" shell 'cat /proc/config.gz' > "$OUT/kernel-config.gz" || true
  if [[ -s "$OUT/kernel-config.gz" ]]; then
    gzip -t "$OUT/kernel-config.gz" 2>/dev/null || rm -f "$OUT/kernel-config.gz"
  fi
fi

echo "Inventário salvo em: $OUT"
echo "Revise device-facts.txt antes de compartilhar. O arquivo não contém dump completo de propriedades nem dados pessoais."
