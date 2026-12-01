package org.chromiumos.mobile.runtime

import android.content.Context
import android.util.Log
import com.orailnoor.droiddesk.runtime.LinuxRuntime
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean

/**
 * Owns the Linux userspace and starts the original ChromiumOS Ash process.
 * The runtime payload is installed from the APK asset into Debian ARM64/PRoot.
 */
class AshSessionController(context: Context) : AutoCloseable {
    private val appContext = context.applicationContext
    private val runtime = LinuxRuntime(appContext)
    private val executor = Executors.newSingleThreadExecutor { task ->
        Thread(task, "chromiumos-ash-session").apply { isDaemon = true }
    }
    private val startRequested = AtomicBoolean(false)

    fun start(onStatus: (String) -> Unit) {
        if (!startRequested.compareAndSet(false, true)) return
        executor.execute {
            try {
                onStatus("Preparando o ambiente Linux ARM64…")
                val installed = runtime.installAshRuntimeFromAsset(appContext) { _, message ->
                    onStatus(message)
                }
                if (!installed) {
                    onStatus(
                        "O runtime original Chromium/Ash ARM64 não está incluído nesta versão. " +
                            "A tela X11 está pronta, mas o desktop ChromeOS ainda não pode iniciar."
                    )
                    startRequested.set(false)
                    return@execute
                }

                onStatus("Iniciando a sessão ChromiumOS Ash…")
                if (runtime.startAshSession()) {
                    onStatus("Sessão ChromiumOS Ash iniciada.")
                } else {
                    onStatus("O Ash não iniciou. Consulte o registro LinuxRuntime no log do Android.")
                    startRequested.set(false)
                }
            } catch (error: Throwable) {
                Log.e(TAG, "Failed to start ChromiumOS Ash session", error)
                onStatus("Falha ao iniciar Ash: ${error.message ?: error.javaClass.simpleName}")
                startRequested.set(false)
            }
        }
    }

    fun stop() {
        executor.execute {
            runCatching { runtime.stopSession() }
            startRequested.set(false)
        }
    }

    override fun close() {
        stop()
        executor.shutdown()
    }

    private companion object {
        const val TAG = "AshSessionController"
    }
}
