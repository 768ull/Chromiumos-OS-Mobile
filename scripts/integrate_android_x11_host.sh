#!/usr/bin/env bash
# Import the pinned DroidDesk/Termux:X11 Android host components into app/.
# The Android X server is the display/input backend; it is NOT the ChromeOS UI.
set -euo pipefail

ROOT="$(cd -- "$(dirname -- "$0")/.." && pwd)"
DONOR_PIN="5dd59ff861cea6995c84d1909e2935f3900e1e37"
DONOR_DIR="${DROIDDESK_SOURCE_DIR:-$ROOT/.cache/droiddesk-host}"

if [[ ! -d "$DONOR_DIR/.git" ]]; then
  mkdir -p "$(dirname "$DONOR_DIR")"
  git clone --filter=blob:none --depth=1 --no-checkout https://github.com/orailnoor/DroidDesk.git "$DONOR_DIR"
  git -C "$DONOR_DIR" fetch --depth=1 origin "$DONOR_PIN"
fi
git -C "$DONOR_DIR" checkout --detach "$DONOR_PIN"
git -C "$DONOR_DIR" sparse-checkout init --cone 2>/dev/null || true
git -C "$DONOR_DIR" sparse-checkout set \
  LICENSES \
  app/android/app/src/main/aidl/com/orailnoor/droiddesk/x11 \
  app/android/app/src/main/java/com/termux/x11 \
  app/android/app/src/main/jniLibs/arm64-v8a \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/x11

ANDROID="$ROOT/app/src/main"
mkdir -p \
  "$ANDROID/java/com/termux/x11/input" \
  "$ANDROID/java/com/termux/x11/utils" \
  "$ANDROID/kotlin/com/orailnoor/droiddesk/x11" \
  "$ANDROID/aidl/com/orailnoor/droiddesk/x11" \
  "$ANDROID/jniLibs/arm64-v8a" \
  "$ROOT/third_party/droiddesk-host"

cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/"*.java "$ANDROID/java/com/termux/x11/"
cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/input/"*.java "$ANDROID/java/com/termux/x11/input/"
cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/utils/"*.java "$ANDROID/java/com/termux/x11/utils/"
cp "$DONOR_DIR/app/android/app/src/main/kotlin/com/orailnoor/droiddesk/x11/"*.kt "$ANDROID/kotlin/com/orailnoor/droiddesk/x11/"
cp "$DONOR_DIR/app/android/app/src/main/aidl/com/orailnoor/droiddesk/x11/"*.aidl "$ANDROID/aidl/com/orailnoor/droiddesk/x11/"
cp "$DONOR_DIR/app/android/app/src/main/jniLibs/arm64-v8a/"*.so "$ANDROID/jniLibs/arm64-v8a/"
git -C "$DONOR_DIR" show "$DONOR_PIN:LICENSE" > "$ROOT/third_party/droiddesk-host/LICENSE"
cp -a "$DONOR_DIR/LICENSES" "$ROOT/third_party/droiddesk-host/"
printf '%s\n' "$DONOR_PIN" > "$ROOT/third_party/droiddesk-host/UPSTREAM_COMMIT"

# CriticalNative/FastNative are ART optimization annotations not part of the
# public Android SDK stubs. Removing the optional annotations keeps the JNI ABI.
LORIE="$ANDROID/java/com/termux/x11/LorieView.java"
sed -i \
  -e '/^import dalvik\.annotation\.optimization\.CriticalNative;$/d' \
  -e '/^import dalvik\.annotation\.optimization\.FastNative;$/d' \
  -e '/^[[:space:]]*@CriticalNative[[:space:]]*$/d' \
  -e '/^[[:space:]]*@FastNative[[:space:]]*$/d' \
  "$LORIE"

echo "Imported Termux:X11 Android host from commit $DONOR_PIN"
echo "Java sources: $(find "$ANDROID/java/com/termux/x11" -type f -name '*.java' | wc -l)"
echo "Kotlin services: $(find "$ANDROID/kotlin/com/orailnoor/droiddesk/x11" -type f -name '*.kt' | wc -l)"
echo "AArch64 libraries: $(find "$ANDROID/jniLibs/arm64-v8a" -maxdepth 1 -type f -name '*.so' | wc -l)"
