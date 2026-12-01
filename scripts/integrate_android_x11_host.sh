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
  app/assets \
  app/android/app/src/main/aidl/com/orailnoor/droiddesk/x11 \
  app/android/app/src/main/java/com/termux/x11 \
  app/android/app/src/main/jniLibs/arm64-v8a \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/x11 \
  app/android/app/src/main/kotlin/com/orailnoor/droiddesk/runtime

ANDROID="$ROOT/app/src/main"
mkdir -p \
  "$ANDROID/java/com/termux/x11/input" \
  "$ANDROID/java/com/termux/x11/utils" \
  "$ANDROID/kotlin/com/orailnoor/droiddesk/x11" \
  "$ANDROID/aidl/com/orailnoor/droiddesk/x11" \
  "$ANDROID/jniLibs/arm64-v8a" \
  "$ROOT/third_party/droiddesk-host" \
  "$ANDROID/assets/chromiumos" \
  "$ANDROID/kotlin/com/orailnoor/droiddesk/runtime"

cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/"*.java "$ANDROID/java/com/termux/x11/"
cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/input/"*.java "$ANDROID/java/com/termux/x11/input/"
cp "$DONOR_DIR/app/android/app/src/main/java/com/termux/x11/utils/"*.java "$ANDROID/java/com/termux/x11/utils/"
cp "$DONOR_DIR/app/android/app/src/main/kotlin/com/orailnoor/droiddesk/x11/"*.kt "$ANDROID/kotlin/com/orailnoor/droiddesk/x11/"
cp "$DONOR_DIR/app/android/app/src/main/aidl/com/orailnoor/droiddesk/x11/"*.aidl "$ANDROID/aidl/com/orailnoor/droiddesk/x11/"
cp "$DONOR_DIR/app/android/app/src/main/jniLibs/arm64-v8a/"*.so "$ANDROID/jniLibs/arm64-v8a/"
cp "$DONOR_DIR/app/assets/bootstrap-aarch64.zip" "$ANDROID/assets/chromiumos/bootstrap-aarch64.zip"
cp "$DONOR_DIR/app/android/app/src/main/kotlin/com/orailnoor/droiddesk/runtime/LinuxRuntime.kt" "$ANDROID/kotlin/com/orailnoor/droiddesk/runtime/LinuxRuntime.kt"
git -C "$DONOR_DIR" show "$DONOR_PIN:LICENSE" > "$ROOT/third_party/droiddesk-host/LICENSE"
cp -a "$DONOR_DIR/LICENSES" "$ROOT/third_party/droiddesk-host/"
printf '%s\n' "$DONOR_PIN" > "$ROOT/third_party/droiddesk-host/UPSTREAM_COMMIT"

# CriticalNative/FastNative are ART optimization annotations not part of the
# public Android SDK stubs. Removing the optional annotations keeps the JNI ABI.
LORIE="$ANDROID/java/com/termux/x11/LorieView.java"
sed -i \
  -e '/^import dalvik\.annotation\.optimization\.CriticalNative;$/d' \
  -e '/^import dalvik\.annotation\.optimization\.FastNative;$/d' \
  -e 's/@CriticalNative[[:space:]]*//g' \
  -e 's/@FastNative[[:space:]]*//g' \
  "$LORIE"

# Repoint the bootstrap asset and replace the XFCE launcher with an Ash-only launcher.
python3 - "$ANDROID/kotlin/com/orailnoor/droiddesk/runtime/LinuxRuntime.kt" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()
source = source.replace(
    'val assetName = "flutter_assets/assets/bootstrap-aarch64.zip"',
    'val assetName = "chromiumos/bootstrap-aarch64.zip"',
)
needle = '        val buildMarker = File(prefixDir, "lib/.socket_hook_build")\n'
if needle not in source:
    raise SystemExit("LinuxRuntime: socket hook insertion point not found")
source = source.replace(
    needle,
    needle + '        if (hookSo.isFile) { Log.i(TAG, "Using packaged ARM64 socket hook"); return }\n',
    1,
)

start = source.find('    fun startSession(')
end = source.find('    fun stopSession()', start)
if start < 0 or end < 0:
    raise SystemExit("LinuxRuntime: session block not found; upstream changed")
ash_session = r'''    /** Start the original ChromiumOS Ash shell inside the native Android X11 server. */
    fun startAshSession(width: Int = 1080, height: Int = 2460): Boolean {
        setupBootstrap()
        extractBootstrapIfNeeded(context)

        if (!isBootstrapped()) {
            Log.e(TAG, "Cannot start Ash: ARM64 Termux bootstrap is not ready")
            return false
        }
        if (isRunning()) return true

        patchShebangs()
        patchElfRunpaths(prefixDir)
        ensureSocketHookPrebuilt()

        val chrome = File(binDir, "chrome")
        if (!chrome.canExecute()) {
            Log.e(TAG, "Ash executable missing: ${chrome.absolutePath}")
            return false
        }

        File(tmpDir, ".X11-unix").mkdirs()
        homeDir.mkdirs()

        val dbusSocket = File(tmpDir, "dbus-session")
        dbusProcess?.destroyForcibly()
        dbusProcess = null
        dbusSocket.delete()
        val dbusBin = File(binDir, "dbus-daemon")
        if (dbusBin.canExecute()) {
            try {
                val dbusConfig = File(tmpDir, "dbus-session.conf")
                dbusConfig.writeText(
                    """
                    <!DOCTYPE busconfig PUBLIC "-//freedesktop//DTD D-Bus Bus Configuration 1.0//EN"
                     "http://www.freedesktop.org/standards/dbus/1.0/busconfig.dtd">
                    <busconfig>
                      <type>session</type>
                      <keep_umask/>
                      <listen>unix:path=${dbusSocket.absolutePath}</listen>
                      <auth>EXTERNAL</auth>
                      <policy context="default">
                        <allow send_destination="*" eavesdrop="true"/>
                        <allow eavesdrop="true"/>
                        <allow own="*"/>
                      </policy>
                    </busconfig>
                    """.trimIndent() + "\n",
                )
                val bus = ProcessBuilder(
                    dbusBin.absolutePath,
                    "--config-file=${dbusConfig.absolutePath}",
                    "--nofork",
                    "--nopidfile",
                )
                    .directory(homeDir)
                    .redirectErrorStream(true)
                    .also { builder ->
                        builder.environment().clear()
                        builder.environment().putAll(getTermuxEnv())
                    }
                    .start()
                dbusProcess = bus
                Thread {
                    runCatching {
                        bus.inputStream.bufferedReader().forEachLine {
                            Log.d(TAG, "ASH-DBUS: $it")
                        }
                    }
                }.start()

                val deadline = System.currentTimeMillis() + 2_000
                while (!dbusSocket.exists() && bus.isAlive && System.currentTimeMillis() < deadline) {
                    Thread.sleep(20)
                }
                if (!dbusSocket.exists() || !bus.isAlive) {
                    Log.e(TAG, "Ash session D-Bus did not become ready")
                    bus.destroyForcibly()
                    dbusProcess = null
                    return false
                }
            } catch (error: Exception) {
                Log.e(TAG, "Could not start session D-Bus for Ash", error)
                dbusProcess?.destroyForcibly()
                dbusProcess = null
                return false
            }
        } else {
            Log.e(TAG, "dbus-daemon missing from Termux bootstrap")
            return false
        }

        val profile = File(homeDir, ".config/chromiumos-ash")
        profile.mkdirs()
        val command = listOf(
            chrome.absolutePath,
            "--ozone-platform=x11",
            "--enable-features=UseOzonePlatform",
            "--no-first-run",
            "--no-default-browser-check",
            "--user-data-dir=${profile.absolutePath}",
            "--ash-host-window-bounds=0+0-${width}x${height}",
            "--use-system-clipboard",
            "--ash-debug-shortcuts",
            "--disable-dev-shm-usage",
            "--password-store=basic",
            "--login-manager",
        )

        return try {
            val process = ProcessBuilder(command)
                .directory(homeDir)
                .redirectErrorStream(true)
                .also { builder ->
                    builder.environment().clear()
                    builder.environment().putAll(getTermuxEnv())
                    builder.environment()["DISPLAY"] = ":0"
                    builder.environment()["XDG_RUNTIME_DIR"] = tmpDir.absolutePath
                    builder.environment()["DBUS_SESSION_BUS_ADDRESS"] =
                        "unix:path=${dbusSocket.absolutePath}"
                }
                .start()
            sessionProcess = process
            Thread {
                runCatching {
                    process.inputStream.bufferedReader().forEachLine {
                        Log.d(TAG, "ASH: $it")
                    }
                }
            }.start()
            Log.i(TAG, "Started original ChromeOS Ash process pid=${process.pid()}")
            true
        } catch (error: Exception) {
            Log.e(TAG, "Could not start ChromiumOS Ash", error)
            sessionProcess = null
            dbusProcess?.destroyForcibly()
            dbusProcess = null
            false
        }
    }

'''
source = source[:start] + ash_session + source[end:]
source = source.replace('Log.i(TAG, "Started original ChromeOS Ash process pid=${process.pid()}")', 'Log.i(TAG, "Started original ChromeOS Ash process")')
path.write_text(source)
PY
echo "Imported Termux:X11 and Ash-specific Linux runtime from commit $DONOR_PIN"
echo "Java sources: $(find "$ANDROID/java/com/termux/x11" -type f -name '*.java' | wc -l)"
echo "Kotlin services: $(find "$ANDROID/kotlin/com/orailnoor/droiddesk/x11" -type f -name '*.kt' | wc -l)"
echo "AArch64 libraries: $(find "$ANDROID/jniLibs/arm64-v8a" -maxdepth 1 -type f -name '*.so' | wc -l)"
