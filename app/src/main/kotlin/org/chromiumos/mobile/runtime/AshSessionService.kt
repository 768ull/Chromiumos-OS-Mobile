package org.chromiumos.mobile.runtime

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.os.Build
import android.os.IBinder
import android.util.Log
import org.chromiumos.mobile.R

/**
 * Keeps the Debian/PRoot + Ash process alive while the X11 display Activity
 * is backgrounded. Android remains the kernel and hardware host.
 */
class AshSessionService : Service() {
    private var controller: AshSessionController? = null

    override fun onCreate() {
        super.onCreate()
        createNotificationChannel()
        startForeground(NOTIFICATION_ID, notification("Preparando sessão ChromiumOS…"))
        controller = AshSessionController(applicationContext)
    }

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        if (intent?.action == ACTION_START) {
            publishStatus("Preparando ChromiumOS Ash ARM64…")
            controller?.start(::publishStatus)
        }
        return START_STICKY
    }

    private fun publishStatus(message: String) {
        Log.i(TAG, message)
        val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(NOTIFICATION_ID, notification(message))
        sendBroadcast(
            Intent(ACTION_STATUS)
                .setPackage(packageName)
                .putExtra(EXTRA_STATUS, message)
        )
    }

    private fun notification(message: String): Notification {
        return if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
                .setSmallIcon(android.R.drawable.stat_sys_download)
                .setContentTitle("ChromiumOS Mobile")
                .setContentText(message)
                .setOngoing(true)
                .setOnlyAlertOnce(true)
                .build()
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
                .setSmallIcon(android.R.drawable.stat_sys_download)
                .setContentTitle("ChromiumOS Mobile")
                .setContentText(message)
                .setOngoing(true)
                .build()
        }
    }

    private fun createNotificationChannel() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = getSystemService(NOTIFICATION_SERVICE) as NotificationManager
            manager.createNotificationChannel(
                NotificationChannel(
                    CHANNEL_ID,
                    "ChromiumOS Linux session",
                    NotificationManager.IMPORTANCE_LOW
                )
            )
        }
    }

    override fun onDestroy() {
        controller?.close()
        controller = null
        super.onDestroy()
    }

    override fun onBind(intent: Intent?): IBinder? = null

    companion object {
        const val ACTION_START = "org.chromiumos.mobile.action.START_ASH"
        const val ACTION_STATUS = "org.chromiumos.mobile.action.ASH_STATUS"
        const val EXTRA_STATUS = "status"
        private const val TAG = "AshSessionService"
        private const val CHANNEL_ID = "chromiumos-ash-session"
        private const val NOTIFICATION_ID = 4107
    }
}
