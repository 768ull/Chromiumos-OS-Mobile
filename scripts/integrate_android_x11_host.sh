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

asset_method = r'''    /** Returns true when the compiled ARM64 Ash runtime is installed in Debian. */
    fun isAshRuntimeInstalled(): Boolean {
        val candidates = listOf(
            File(prefixDir, "var/lib/proot-distro/containers/debian/rootfs/usr/bin/chrome"),
            File(prefixDir, "var/lib/proot-distro/installed-rootfs/debian/usr/bin/chrome"),
        )
        return candidates.any { it.isFile && it.canExecute() }
    }

    /** Installs the compiled linux-chromeos payload bundled as an APK asset. */
    fun installAshRuntimeFromAsset(
        context: Context,
        assetName: String = "chromiumos/ash-runtime-arm64.tar.zst",
        onProgress: ((Double, String) -> Unit)? = null,
    ): Boolean {
        setupBootstrap()
        extractBootstrapIfNeeded(context)
        if (!isBootstrapped()) {
            Log.e(TAG, "Termux ARM64 bootstrap is not ready")
            return false
        }
        if (isAshRuntimeInstalled()) return true

        // Verify the large payload exists before downloading/installing Debian packages.
        val archive = File(tmpDir, "ash-runtime-arm64.tar.zst")
        return try {
            archive.parentFile?.mkdirs()
            context.assets.open(assetName).use { input ->
                archive.outputStream().use { output -> input.copyTo(output) }
            }

            if (!installMinimalDebian { progress, message ->
                    onProgress?.invoke(progress * 0.45, message)
                }) {
                Log.e(TAG, "Could not prepare Debian ARM64 rootfs")
                return false
            }

            onProgress?.invoke(0.5, "Installing decompression support in Debian...")
            val installZstd = executeCommand(
                "proot-distro login debian -- apt-get update && " +
                    "proot-distro login debian -- apt-get install -y zstd dbus libnss3 libatk1.0-0 " + 
                    "libatk-bridge2.0-0 libcups2 libdrm2 libxkbcommon0 libxcomposite1 " +
                    "libxdamage1 libxfixes3 libxrandr2 libgbm1 libpango-1.0-0 libcairo2 " +
                    "libatspi2.0-0 libx11-xcb1 libx11-6 libxcb1 libxext6 libxrender1 " +
                    "libfontconfig1 libfreetype6 libglib2.0-0 libdbus-1-3 libasound2"
            )
            if (installZstd.startsWith("Error:")) {
                Log.e(TAG, "Could not install zstd/dbus in Debian: $installZstd")
                return false
            }

            onProgress?.invoke(0.7, "Installing ChromiumOS Ash ARM64 runtime...")
            val command = "proot-distro login debian " +
                "--bind ${archive.absolutePath}:/tmp/ash-runtime-arm64.tar.zst -- " +
                "tar --zstd -xf /tmp/ash-runtime-arm64.tar.zst --strip-components=1 -C /"
            val install = executeCommand(command)
            if (install.startsWith("Error:")) {
                Log.e(TAG, "Could not extract Ash runtime payload: $install")
                return false
            }

            val installed = isAshRuntimeInstalled()
            if (installed) {
                File(prefixDir, "var/lib/chromiumos-ash-runtime").apply {
                    parentFile?.mkdirs()
                    writeText("linux-chromeos-arm64\n")
                }
                onProgress?.invoke(1.0, "ChromiumOS Ash ARM64 runtime installed")
            }
            installed
        } catch (error: Exception) {
            Log.e(TAG, "Could not install Ash runtime asset: ${error.message}", error)
            false
        } finally {
            archive.delete()
        }
    }

'''
start = source.find('    fun startSession(')
if start < 0:
    raise SystemExit("LinuxRuntime: startSession insertion point not found")
source = source[:start] + asset_method + source[start:]
start = source.find('    fun startSession(')
end = source.find('    fun stopSession()', start)
if start < 0 or end < 0:
    raise SystemExit("LinuxRuntime: session block not found; upstream changed")
ash_session = r'''    /** Start the original ChromiumOS Ash shell inside Android X11 via Debian/glibc. */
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

        // Chromium's linux-chromeos binary is a glibc Linux executable.
        // Termux itself uses Android/Bionic, so Ash must run in Debian ARM64
        // through PRoot while the X11 server remains an Android process.
        if (!installMinimalDebian { progress, message ->
                Log.i(TAG, "Preparing Debian for Ash (${(progress * 100).toInt()}%): $message")
            }) {
            Log.e(TAG, "Debian ARM64/PRoot could not be prepared")
            return false
        }

        val rootfsCandidates = listOf(
            File(prefixDir, "var/lib/proot-distro/containers/debian/rootfs"),
            File(prefixDir, "var/lib/proot-distro/installed-rootfs/debian"),
        )
        val debianRootfs = rootfsCandidates.firstOrNull { it.isDirectory }
        if (debianRootfs == null) {
            Log.e(TAG, "Debian rootfs directory was not found after installation")
            return false
        }

        val chromeInDebian = File(debianRootfs, "usr/bin/chrome")
        if (!chromeInDebian.isFile) {
            Log.e(TAG, "Ash executable missing in Debian: ${chromeInDebian.absolutePath}")
            return false
        }

        val prootDistro = File(binDir, "proot-distro")
        if (!prootDistro.canExecute()) {
            Log.e(TAG, "proot-distro is not executable in Termux")
            return false
        }

        File(tmpDir, ".X11-unix").mkdirs()
        File(tmpDir, "proot").mkdirs()
        homeDir.mkdirs()

        // The Debian base may not include the D-Bus session launcher by default.
        val dbusRunner = File(debianRootfs, "usr/bin/dbus-run-session")
        if (!dbusRunner.exists()) {
            val installDbus = executeCommand(
                "proot-distro login debian -- apt-get update && " +
                    "proot-distro login debian -- apt-get install -y dbus"
            )
            if (installDbus.startsWith("Error:") || !dbusRunner.exists()) {
                Log.e(TAG, "Could not install dbus-run-session in Debian: $installDbus")
                return false
            }
        }

        val profile = File(debianRootfs, "root/.config/chromiumos-ash")
        profile.mkdirs()

        val command = mutableListOf(
            prootDistro.absolutePath,
            "login",
            "debian",
            "--bind",
            "${tmpDir.absolutePath}:/tmp",
            "--env",
            "PROOT_TMP_DIR=${File(tmpDir, "proot").absolutePath}",
            "--env",
            "PROOT_LOADER=${File(prefixDir, "libexec/proot/loader").absolutePath}",
            "--env",
            "PROOT_LOADER_32=${File(prefixDir, "libexec/proot/loader32").absolutePath}",
            "--",
            "env",
            "DISPLAY=:0",
            "XDG_RUNTIME_DIR=/tmp",
            "HOME=/root",
            "LANG=en_US.UTF-8",
            "TERM=xterm-256color",
            "dbus-run-session",
            "--",
            "/usr/bin/chrome",
            "--ozone-platform=x11",
            "--enable-features=UseOzonePlatform",
            "--no-first-run",
            "--no-default-browser-check",
            "--user-data-dir=/root/.config/chromiumos-ash",
            "--ash-host-window-bounds=0+0-${width}x${height}",
            "--use-system-clipboard",
            "--ash-debug-shortcuts",
            "--disable-dev-shm-usage",
            "--password-store=basic",
            "--login-manager",
            // PRoot cannot provide Linux user namespaces/seccomp sandboxing.
            // The process remains under the Android app UID/SELinux sandbox.
            "--no-sandbox",
            // Safe initial renderer fallback; Mali hardware acceleration still needs a bridge.
            "--use-gl=angle",
            "--use-angle=swiftshader",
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
                }
                .start()
            sessionProcess = process
            Thread {
                runCatching {
                    process.inputStream.bufferedReader().forEachLine {
                        Log.d(TAG, "ASH/DEBIAN: $it")
                    }
                }
            }.start()
            Log.i(TAG, "Started original ChromiumOS Ash inside Debian/PRoot")
            true
        } catch (error: Exception) {
            Log.e(TAG, "Could not start ChromiumOS Ash in Debian", error)
            sessionProcess = null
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
