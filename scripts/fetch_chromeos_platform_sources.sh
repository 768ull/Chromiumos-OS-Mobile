#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE_ROOT="${CHROMEOS_COMPONENTS_ROOT:-$REPO_ROOT/.cache/components}"
mkdir -p "$CACHE_ROOT"
clone_or_update() {
  local url="$1"
  local dir="$2"
  if [[ -d "$dir/.git" ]]; then
    git -C "$dir" fetch --depth=1 origin
    git -C "$dir" checkout --detach FETCH_HEAD
  else
    git clone --depth=1 "$url" "$dir"
  fi
  printf '%s ' "$dir"
  git -C "$dir" rev-parse HEAD
}
echo "Platform2:"
clone_or_update https://chromium.googlesource.com/chromiumos/platform2.git "$CACHE_ROOT/platform2"
echo "Terminal/hterm (libapps):"
clone_or_update https://chromium.googlesource.com/apps/libapps.git "$CACHE_ROOT/libapps"
echo
echo "Checkouts originais; binários e serviços ainda precisam ser adaptados/compilados para Android."
