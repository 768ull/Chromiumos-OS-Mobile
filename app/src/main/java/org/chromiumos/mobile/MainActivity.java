package org.chromiumos.mobile;

import android.app.Activity;
import android.graphics.Color;
import android.graphics.Typeface;
import android.os.Bundle;
import android.view.Gravity;
import android.view.View;
import android.widget.Button;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;

import org.chromiumos.mobile.runtime.RuntimeCapabilityProbe;

import java.util.List;

public class MainActivity extends Activity {
    private LinearLayout root;
    private TextView diagnostics;
    private TextView runtimeState;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        getWindow().setStatusBarColor(Color.rgb(16, 19, 24));
        getWindow().setNavigationBarColor(Color.rgb(16, 19, 24));
        buildScreen();
        refreshDiagnostics();
    }

    private void buildScreen() {
        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);

        root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(22), dp(24), dp(22), dp(28));
        root.setBackgroundColor(Color.rgb(16, 19, 24));
        scroll.addView(root);

        TextView title = text("ChromiumOS Mobile", 28, Color.WHITE, true);
        root.addView(title);

        TextView subtitle = text("Aplicativo hospedeiro Android", 14,
                Color.rgb(174, 185, 201), false);
        LinearLayout.LayoutParams subtitleParams = params();
        subtitleParams.topMargin = dp(5);
        root.addView(subtitle, subtitleParams);

        addSectionTitle("Estado do ambiente");
        runtimeState = text(
                "O aplicativo ainda não contém uma imagem Linux/Ash nem um backend de VM. "
                        + "Nenhum sistema convidado foi iniciado.",
                15, Color.rgb(232, 237, 245), false);
        addCard(runtimeState);

        addSectionTitle("Diagnóstico do aparelho");
        diagnostics = text("Consultando recursos do Android…", 13,
                Color.rgb(210, 218, 230), false);
        diagnostics.setTypeface(Typeface.MONOSPACE);
        addCard(diagnostics);

        Button refresh = new Button(this);
        refresh.setText("Atualizar diagnóstico");
        refresh.setAllCaps(false);
        refresh.setOnClickListener(v -> refreshDiagnostics());
        LinearLayout.LayoutParams refreshParams = params();
        refreshParams.topMargin = dp(18);
        root.addView(refresh, refreshParams);

        Button start = new Button(this);
        start.setText("Iniciar ambiente");
        start.setAllCaps(false);
        start.setEnabled(false);
        start.setAlpha(0.55f);
        start.setOnClickListener(v -> showRuntimeNotReady());
        LinearLayout.LayoutParams startParams = params();
        startParams.topMargin = dp(8);
        root.addView(start, startParams);

        TextView footer = text(
                "O Android continua controlando o kernel e os drivers do telefone. "
                        + "O ambiente convidado só será habilitado depois que o backend "
                        + "e a imagem forem realmente integrados e testados.",
                12, Color.rgb(145, 157, 175), false);
        LinearLayout.LayoutParams footerParams = params();
        footerParams.topMargin = dp(20);
        root.addView(footer, footerParams);

        setContentView(scroll);
    }

    private void refreshDiagnostics() {
        List<String> lines = RuntimeCapabilityProbe.collect(this);
        StringBuilder value = new StringBuilder();
        for (String line : lines) {
            value.append("• ").append(line).append('\n');
        }
        diagnostics.setText(value.toString());
    }

    private void showRuntimeNotReady() {
        runtimeState.setText(
                "Não iniciado: o backend e a imagem convidada ainda não foram integrados. "
                        + "O botão permanecerá desativado até que exista um ambiente real.");
    }

    private void addSectionTitle(String value) {
        TextView heading = text(value, 17, Color.rgb(138, 180, 248), true);
        LinearLayout.LayoutParams lp = params();
        lp.topMargin = dp(24);
        lp.bottomMargin = dp(10);
        root.addView(heading, lp);
    }

    private void addCard(View child) {
        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        card.setPadding(dp(16), dp(15), dp(16), dp(15));
        card.setBackgroundColor(Color.rgb(28, 34, 43));
        card.addView(child);
        LinearLayout.LayoutParams lp = params();
        root.addView(card, lp);
    }

    private TextView text(String value, int sp, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextSize(sp);
        view.setTextColor(color);
        view.setGravity(Gravity.START);
        view.setIncludeFontPadding(true);
        if (bold) {
            view.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        }
        return view;
    }

    private LinearLayout.LayoutParams params() {
        return new LinearLayout.LayoutParams(
                LinearLayout.LayoutParams.MATCH_PARENT,
                LinearLayout.LayoutParams.WRAP_CONTENT);
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }
}
