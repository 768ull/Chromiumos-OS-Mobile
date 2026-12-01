package org.chromiumos.mobile;

import android.app.Activity;
import android.graphics.Color;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.view.WindowManager;
import android.widget.FrameLayout;
import android.widget.TextView;

import kotlin.Unit;

import org.chromiumos.mobile.graphics.AshX11SurfaceView;
import org.chromiumos.mobile.runtime.AshSessionController;

public class MainActivity extends Activity {
    private AshSessionController ashController;
    private TextView status;
    private boolean x11Ready = false;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.TRANSPARENT);
        getWindow().setNavigationBarColor(Color.TRANSPARENT);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        enterImmersiveMode();

        ashController = new AshSessionController(getApplicationContext());

        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(Color.BLACK);

        AshX11SurfaceView display = new AshX11SurfaceView(
                this,
                () -> Unit.INSTANCE,
                () -> {
                    x11Ready = true;
                    startAsh();
                    return Unit.INSTANCE;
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
            if (x11Ready) startAsh();
        });
        FrameLayout.LayoutParams statusParams = new FrameLayout.LayoutParams(
                FrameLayout.LayoutParams.MATCH_PARENT,
                FrameLayout.LayoutParams.WRAP_CONTENT,
                Gravity.TOP
        );
        root.addView(status, statusParams);

        setContentView(root);
    }

    private void startAsh() {
        if (ashController == null) return;
        status.setText("Preparando ChromiumOS Ash ARM64…");
        ashController.start(message -> {
            runOnUiThread(() -> {
                if (status != null) status.setText(message);
            });
            return Unit.INSTANCE;
        });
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

    @Override
    protected void onDestroy() {
        if (ashController != null) {
            ashController.close();
            ashController = null;
        }
        super.onDestroy();
    }
}
