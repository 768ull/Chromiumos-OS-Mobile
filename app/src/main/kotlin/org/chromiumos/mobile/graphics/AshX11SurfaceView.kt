package org.chromiumos.mobile.graphics

import android.content.Context
import android.util.Log
import android.view.ViewGroup
import android.widget.FrameLayout
import com.orailnoor.droiddesk.x11.X11InputController
import com.orailnoor.droiddesk.x11.X11ServerService
import com.orailnoor.droiddesk.x11.X11ServiceClient
import com.termux.x11.LorieView
import com.termux.x11.MainActivity as LorieHostActivity

/**
 * Native Android SurfaceView host for the real Ash/X11 session.
 *
 * This view deliberately contains no Chromebook UI of its own. It only
 * displays pixels from the X11 server and forwards Android input to X11.
 * The Chrome/Ash process will be attached by the session controller later.
 */
class AshX11SurfaceView(
    context: Context,
    private val onThreeFingerTap: () -> Unit = {},
) : FrameLayout(context) {

    private val lorieView: LorieView
    private val inputController: X11InputController
    private val x11Client: X11ServiceClient

    init {
        X11InputController.configureDisplayScale()
        val host = LorieHostActivity.getInstance()
        host.initLorieView(context)
        lorieView = host.lorieView
        addView(
            lorieView,
            LayoutParams(
                ViewGroup.LayoutParams.MATCH_PARENT,
                ViewGroup.LayoutParams.MATCH_PARENT,
            ),
        )

        inputController = X11InputController(lorieView, onThreeFingerTap)
        x11Client = X11ServiceClient(
            context = context,
            onConnected = { serverPid, connectionFd, logcatFd ->
                try {
                    if (!LorieView.connected() ||
                        X11ServiceClient.connectedServerPid != serverPid
                    ) {
                        LorieView.connect(connectionFd.detachFd())
                        logcatFd?.let { LorieView.startLogcat(it.detachFd()) }
                        X11ServiceClient.connectedServerPid = serverPid
                    } else {
                        connectionFd.close()
                        logcatFd?.close()
                    }
                    Log.i(TAG, "Attached native Ash display surface to X11 pid=$serverPid")
                } catch (error: Throwable) {
                    connectionFd.close()
                    logcatFd?.close()
                    Log.e(TAG, "Could not attach the X11 surface", error)
                }
            },
            onError = { message, error ->
                Log.e(TAG, message, error)
            },
        )
        x11Client.connect()
    }

    override fun onDetachedFromWindow() {
        inputController.dispose()
        x11Client.disconnect()
        context.stopService(android.content.Intent(context, X11ServerService::class.java))
        super.onDetachedFromWindow()
    }

    private companion object {
        const val TAG = "AshX11SurfaceView"
    }
}
