package org.chromiumos.mobile;

import android.app.Activity;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.os.Bundle;
import android.view.Gravity;
import android.view.inputmethod.EditorInfo;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.io.File;
import java.io.FileInputStream;
import java.io.ByteArrayOutputStream;
import java.nio.charset.StandardCharsets;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;
import java.util.concurrent.TimeUnit;

public class TerminalActivity extends Activity {
    private static final int BG = Color.rgb(10, 15, 24);
    private static final int PANEL = Color.rgb(25, 35, 51);
    private static final int TEXT = Color.rgb(225, 239, 229);
    private static final int GREEN = Color.rgb(126, 220, 155);
    private final ExecutorService executor = Executors.newSingleThreadExecutor();
    private TextView output;
    private EditText commandInput;
    private ScrollView outputScroll;
    private boolean commandRunning;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        buildTerminal();
        append("ChromiumOS Mobile - Terminal\n");
        append("Shell: /system/bin/sh | Kernel compartilhado com o Android\n");
        append("Execucao sem root e limitada ao sandbox deste aplicativo.\n");
        append("Digite 'help' para ver comandos de referencia.\n\n");
        runCommand("uname -a; echo; pwd; echo; ls -la");
    }

    private void buildTerminal() {
        LinearLayout root = new LinearLayout(this);
        root.setOrientation(LinearLayout.VERTICAL);
        root.setPadding(dp(14), dp(16), dp(14), dp(14));
        root.setBackgroundColor(BG);

        LinearLayout header = new LinearLayout(this);
        header.setGravity(Gravity.CENTER_VERTICAL);
        TextView title = new TextView(this);
        title.setText("Terminal Linux");
        title.setTextColor(GREEN);
        title.setTextSize(20);
        title.setTypeface(Typeface.MONOSPACE, Typeface.BOLD);
        header.addView(title, new LinearLayout.LayoutParams(0, -2, 1));
        Button close = new Button(this);
        close.setText("Fechar");
        close.setOnClickListener(v -> finish());
        header.addView(close);
        root.addView(header);

        TextView info = new TextView(this);
        info.setText("Ambiente de comandos Android usando o kernel Linux do telefone");
        info.setTextColor(Color.rgb(156, 177, 161));
        info.setTextSize(11);
        info.setPadding(0, dp(4), 0, dp(12));
        root.addView(info);

        outputScroll = new ScrollView(this);
        outputScroll.setFillViewport(true);
        outputScroll.setBackground(roundRect(PANEL, 12));
        output = new TextView(this);
        output.setTextColor(TEXT);
        output.setTextSize(12);
        output.setTypeface(Typeface.MONOSPACE);
        output.setPadding(dp(12), dp(12), dp(12), dp(12));
        output.setTextIsSelectable(true);
        outputScroll.addView(output);
        root.addView(outputScroll, new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, 0, 1));

        LinearLayout commandRow = new LinearLayout(this);
        commandRow.setGravity(Gravity.CENTER_VERTICAL);
        commandRow.setPadding(0, dp(10), 0, 0);

        commandInput = new EditText(this);
        commandInput.setSingleLine(true);
        commandInput.setTextColor(TEXT);
        commandInput.setHintTextColor(Color.rgb(145, 160, 175));
        commandInput.setHint("Digite um comando");
        commandInput.setTextSize(13);
        commandInput.setTypeface(Typeface.MONOSPACE);
        commandInput.setImeOptions(EditorInfo.IME_ACTION_GO);
        commandInput.setPadding(dp(12), dp(10), dp(12), dp(10));
        commandInput.setBackground(roundRect(PANEL, 10));
        commandRow.addView(commandInput, new LinearLayout.LayoutParams(0, dp(52), 1));

        Button run = new Button(this);
        run.setText("Executar");
        LinearLayout.LayoutParams runParams = new LinearLayout.LayoutParams(-2, dp(52));
        runParams.setMargins(dp(8), 0, 0, 0);
        commandRow.addView(run, runParams);
        root.addView(commandRow);

        run.setOnClickListener(v -> submitCommand());
        commandInput.setOnEditorActionListener((v, actionId, event) -> {
            if (actionId == EditorInfo.IME_ACTION_GO || actionId == EditorInfo.IME_ACTION_DONE) {
                submitCommand();
                return true;
            }
            return false;
        });
        setContentView(root);
    }

    private void submitCommand() {
        if (commandRunning) {
            Toast.makeText(this, "Aguarde o comando atual terminar.", Toast.LENGTH_SHORT).show();
            return;
        }
        String command = commandInput.getText().toString().trim();
        if (command.isEmpty()) return;
        commandInput.setText("");
        if ("clear".equals(command)) {
            output.setText("");
            return;
        }
        if ("help".equals(command)) {
            append("\nComandos disponiveis dependem do Android (Toybox e shell do sistema).\n" +
                "Exemplos: uname -a, id, pwd, ls, df -h, cat /proc/version, getprop, ps\n" +
                "O processo nao tem root; arquivos e dispositivos protegidos pelo Android continuam bloqueados.\n");
            return;
        }
        runCommand(command);
    }

    private void runCommand(String command) {
        commandRunning = true;
        append("\n$ " + command + "\n");
        executor.execute(() -> {
            String result;
            int exitCode = -1;
            File logFile = new File(getCacheDir(), "terminal-output-" + System.nanoTime() + ".txt");
            Process process = null;
            try {
                ProcessBuilder builder = new ProcessBuilder("/system/bin/sh", "-c", command);
                builder.directory(getFilesDir());
                builder.redirectErrorStream(true);
                builder.redirectOutput(logFile);
                builder.environment().put("HOME", getFilesDir().getAbsolutePath());
                process = builder.start();
                boolean finished = process.waitFor(15, TimeUnit.SECONDS);
                if (!finished) {
                    process.destroyForcibly();
                    result = "Comando interrompido: limite de 15 segundos atingido.\n";
                } else {
                    exitCode = process.exitValue();
                    result = readFile(logFile);
                }
            } catch (Exception exception) {
                result = "Falha ao executar comando: " + exception.getMessage() + "\n";
            } finally {
                if (process != null && process.isAlive()) process.destroyForcibly();
                // O arquivo temporario fica no cache privado e e removido apos a leitura.
                //noinspection ResultOfMethodCallIgnored
                logFile.delete();
            }
            final String finalResult = result;
            final int finalExitCode = exitCode;
            runOnUiThread(() -> {
                append(finalResult.isEmpty() ? "(sem saida)\n" : finalResult);
                if (finalExitCode >= 0) append("[codigo de saida: " + finalExitCode + "]\n");
                commandRunning = false;
            });
        });
    }

    private String readFile(File file) throws Exception {
        if (!file.exists()) return "";
        try (FileInputStream input = new FileInputStream(file);
             ByteArrayOutputStream outputStream = new ByteArrayOutputStream()) {
            byte[] buffer = new byte[4096];
            int read;
            while ((read = input.read(buffer)) != -1) outputStream.write(buffer, 0, read);
            return outputStream.toString(StandardCharsets.UTF_8.name());
        }
    }

    private void append(String value) {
        output.append(value);
        if (output.length() > 40000) {
            output.setText(output.getText().subSequence(output.length() - 30000, output.length()));
        }
        outputScroll.post(() -> outputScroll.fullScroll(ScrollView.FOCUS_DOWN));
    }

    private GradientDrawable roundRect(int color, int radius) {
        GradientDrawable shape = new GradientDrawable();
        shape.setColor(color);
        shape.setCornerRadius(dp(radius));
        return shape;
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }

    @Override
    protected void onDestroy() {
        executor.shutdownNow();
        super.onDestroy();
    }
}
