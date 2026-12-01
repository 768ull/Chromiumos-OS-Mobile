package org.chromiumos.mobile;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.graphics.Color;
import android.os.Build;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.TextView;

import androidx.core.content.ContextCompat;

import org.chromiumos.mobile.graphics.AshX11SurfaceView;
import org.chromiumos.mobile.runtime.AshSessionService;

public class MainActivity extends Activity {
    private TextView status;
    private boolean x11Ready = false;
    private boolean receiverRegistered = false;

    private final BroadcastReceiver statusReceiver = new BroadcastReceiver() {
        @Override
        public void onReceive(Context context, Intent intent) {
            if (status != null && AshSessionService.ACTION_STATUS.equals(intent.getAction())) {
                String message = intent.getStringExtra(AshSessionService.EXTRA_STATUS);
                if (message != null) {
                    if (message.startsWith("Sessão ChromiumOS Ash iniciada")) {
                        status.setVisibility(View.GONE);
                    } else {
                        status.setText(message);
                    }
                }
            }
        }
    };

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.TRANSPARENT);
        getWindow().setNavigationBarColor(Color.TRANSPARENT);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        enterImmersiveMode();

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);

        AshX11SurfaceView display = new AshX11SurfaceView(
                this,
                () -> kotlin.Unit.INSTANCE,
                () -> {
                    x11Ready = true;
                    startAshService();
                    return kotlin.Unit.INSTANCE;
                }
        );
        root.addView(display, new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.MATCH_PARENT
        ));

        status = new TextView(this);
        status.setText("Conectando ao servidor gráfico nativo…");
        status.setTextColor(Color.WHITE);
        status.setTextSize(12);
        status.setPadding(dp(12), dp(8), dp(12), dp(8));
        status.setBackgroundColor(0x99000000);
        status.setGravity(Gravity.CENTER_VERTICAL);
        status.setOnClickListener(v -> {
            if (x11Ready) startAshService();
        });
        FrameLayout.LayoutParams statusParams = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
        );
        root.addView(status, statusParams);

        setContentView(root);
    }

    private void startAshService() {
        status.setText("Iniciando sessão ChromiumOS Ash…");
        Intent intent = new Intent(this, AshSessionService.class)
                .setAction(AshSessionService.ACTION_START);
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            startForegroundService(intent);
        } else {
            startService(intent);
        }
    }

    @Override
    protected void onStart() {
        super.onStart();
        IntentFilter filter = new IntentFilter(AshSessionService.ACTION_STATUS);
        ContextCompat.registerReceiver(
                this,
                statusReceiver,
                filter,
                ContextCompat.RECEIVER_NOT_EXPORTED
        );
        receiverRegistered = true;
    }

    @Override
    protected void onStop() {
        if (receiverRegistered) {
            unregisterReceiver(statusReceiver);
            receiverRegistered = false;
        }
        super.onStop();
    }

    private void enterImmersiveMode() {
        getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                        | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                        | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                        | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                        | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
        );
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }
}
