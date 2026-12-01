#!/usr/bin/env bash
set -euo pipefail
REPO_ROOT="$(cd "$(dirname -- "\${BASH_SOURCE[0]}")/.." && pwd)"
SOURCE_ROOT="\${CHROMIUM_SOURCE_ROOT:-$REPO_ROOT/.cache/chromium}"
DEPOT_TOOLS_DIR="\${DEPOT_TOOLS_DIR:-$REPO_ROOT/.cache/depot_tools}"
mkdir -p "$(dirname "$SOURCE_ROOT")" "$(dirname "$DEPOT_TOOLS_DIR")"

if [[ ! -x "$DEPOT_TOOLS_DIR/fetch" || ! -x "$DEPOT_TOOLS_DIR/gclient" ]]; then
  if [[ -e "$DEPOT_TOOLS_DIR/.git" ]]; then
    git -C "$DEPOT_TOOLS_DIR" pull --ff-only
  else
    git clone https://chromium.googlesource.com/chromium/tools/depot_tools.git "$DEPOT_TOOLS_DIR"
  fi
fi

export PATH="$DEPOT_TOOLS_DIR:$PATH"
if [[ ! -d "$SOURCE_ROOT/src/.git" ]]; then
  mkdir -p "$SOURCE_ROOT"
  cd "$SOURCE_ROOT"
  # Chromium recommends --no-history to reduce the checkout footprint.
  fetch --nohooks --no-history chromium
fi

python3 - "$SOURCE_ROOT/.gclient" <<'PY'
from pathlib import Path
import re
import sys

path = Path(sys.argv[1])
if not path.exists():
    raise SystemExit(f"Arquivo .gclient ausente: {path}")
text = path.read_text()
pattern = re.compile(r"(?m)^target_os\s*=\s*\[(.*?)\]", re.S)
match = pattern.search(text)
if match:
    values = re.findall(r"['\"]([^'\"]+)['\"]", match.group(1))
    if "chromeos" not in values:
        values.append("chromeos")
    replacement = "target_os = [" + ", ".join(repr(value) for value in values) + "]"
    text = text[:match.start()] + replacement + text[match.end():]
else:
    text = text.rstrip() + "\n\ntarget_os = ['chromeos']\n"
path.write_text(text)
PY

cd "$SOURCE_ROOT"
gclient sync
printf '\nChromium source: %s\n' "$SOURCE_ROOT/src"
printf 'Chromium commit: '
git -C "$SOURCE_ROOT/src" rev-parse HEAD
