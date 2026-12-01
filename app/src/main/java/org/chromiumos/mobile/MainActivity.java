package org.chromiumos.mobile;

import android.app.Activity;
import android.app.SearchManager;
import android.content.ActivityNotFoundException;
import android.content.Intent;
import android.content.pm.PackageManager;
import android.content.pm.ResolveInfo;
import android.content.res.Configuration;
import android.graphics.Color;
import android.graphics.Typeface;
import android.graphics.drawable.GradientDrawable;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.view.Gravity;
import android.view.View;
import android.view.WindowInsets;
import android.view.WindowInsetsController;
import android.view.inputmethod.EditorInfo;
import android.widget.EditText;
import android.widget.FrameLayout;
import android.widget.GridLayout;
import android.widget.ImageView;
import android.widget.LinearLayout;
import android.widget.ScrollView;
import android.widget.TextView;
import android.widget.Toast;

import java.util.ArrayList;
import java.util.Collections;
import java.util.List;
import java.util.Locale;

public class MainActivity extends Activity {
    private static final int BG = Color.rgb(16, 24, 39);
    private static final int PANEL = Color.rgb(31, 43, 63);
    private static final int PANEL_ALT = Color.rgb(39, 54, 77);
    private static final int TEXT = Color.rgb(239, 244, 252);
    private static final int MUTED = Color.rgb(171, 188, 211);
    private static final int ACCENT = Color.rgb(138, 180, 248);
    private static final String TERMINAL_ACTION = "chromiumos.mobile.OPEN_TERMINAL";

    private final List<ResolveInfo> launchableApps = new ArrayList<>();
    private GridLayout appGrid;
    private EditText searchField;
    private PackageManager packageManager;
    private boolean tabletMode;

    @Override
    protected void onCreate(Bundle savedInstanceState) {
        super.onCreate(savedInstanceState);
        packageManager = getPackageManager();
        Configuration config = getResources().getConfiguration();
        tabletMode = config.smallestScreenWidthDp >= 600 || config.screenWidthDp >= 700;
        loadLaunchableApps();
        buildDesktop();
        enableImmersiveMode();
    }

    @Override
    public void onWindowFocusChanged(boolean hasFocus) {
        super.onWindowFocusChanged(hasFocus);
        if (hasFocus) enableImmersiveMode();
    }

    private void enableImmersiveMode() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.R) {
            WindowInsetsController controller = getWindow().getInsetsController();
            if (controller != null) {
                controller.hide(WindowInsets.Type.statusBars() | WindowInsets.Type.navigationBars());
                controller.setSystemBarsBehavior(
                    WindowInsetsController.BEHAVIOR_SHOW_TRANSIENT_BARS_BY_SWIPE
                );
            }
        } else {
            getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_FULLSCREEN
                    | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY
                    | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN
                    | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION
                    | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
            );
        }
    }

    private void loadLaunchableApps() {
        Intent query = new Intent(Intent.ACTION_MAIN);
        query.addCategory(Intent.CATEGORY_LAUNCHER);
        List<ResolveInfo> found = packageManager.queryIntentActivities(query, 0);
        for (ResolveInfo info : found) {
            if (info.activityInfo != null
                && !getPackageName().equals(info.activityInfo.packageName)) {
                launchableApps.add(info);
            }
        }
        Collections.sort(launchableApps, new ResolveInfo.DisplayNameComparator(packageManager));
    }

    private void buildDesktop() {
        FrameLayout root = new FrameLayout(this);
        root.setBackgroundColor(BG);

        ScrollView scroll = new ScrollView(this);
        scroll.setFillViewport(true);
        scroll.setBackgroundColor(BG);

        LinearLayout page = new LinearLayout(this);
        page.setOrientation(LinearLayout.VERTICAL);
        int sidePadding = tabletMode ? 32 : 20;
        page.setPadding(dp(sidePadding), dp(tabletMode ? 28 : 18),
            dp(sidePadding), dp(32));

        int pageWidth = tabletMode ? dp(980) : FrameLayout.LayoutParams.MATCH_PARENT;
        FrameLayout.LayoutParams pageParams = new FrameLayout.LayoutParams(
            pageWidth, FrameLayout.LayoutParams.WRAP_CONTENT, Gravity.TOP | Gravity.CENTER_HORIZONTAL
        );
        scroll.addView(page, pageParams);
        root.addView(scroll, new FrameLayout.LayoutParams(
            FrameLayout.LayoutParams.MATCH_PARENT, FrameLayout.LayoutParams.MATCH_PARENT
        ));

        LinearLayout header = new LinearLayout(this);
        header.setGravity(Gravity.CENTER_VERTICAL);
        header.setOrientation(LinearLayout.HORIZONTAL);

        TextView logo = new TextView(this);
        logo.setText("C");
        logo.setTextColor(BG);
        logo.setTextSize(22);
        logo.setTypeface(Typeface.DEFAULT_BOLD);
        logo.setGravity(Gravity.CENTER);
        logo.setBackground(roundRect(ACCENT, 18));
        header.addView(logo, new LinearLayout.LayoutParams(dp(48), dp(48)));

        LinearLayout brandColumn = new LinearLayout(this);
        brandColumn.setOrientation(LinearLayout.VERTICAL);
        brandColumn.setPadding(dp(12), 0, 0, 0);
        brandColumn.addView(text("ChromiumOS Mobile", 18, TEXT, true));
        brandColumn.addView(text(
            tabletMode ? "Área de trabalho otimizada para toque" : "Área de trabalho Android",
            11, MUTED, false
        ));
        header.addView(brandColumn, new LinearLayout.LayoutParams(0, -2, 1));

        TextView modeLabel = text(tabletMode ? "MODO TABLET" : "ANDROID", 10, ACCENT, true);
        modeLabel.setPadding(dp(11), dp(8), dp(11), dp(8));
        modeLabel.setBackground(roundRect(PANEL_ALT, 22));
        header.addView(modeLabel);
        page.addView(header);

        TextView welcome = text(
            tabletMode ? "Seu telefone em uma área de trabalho de toque."
                : "Seu telefone, em uma nova área de trabalho.",
            tabletMode ? 30 : 23, TEXT, true
        );
        welcome.setPadding(0, dp(tabletMode ? 34 : 28), 0, dp(7));
        page.addView(welcome);

        page.addView(text(
            tabletMode
                ? "Modo tablet ativado automaticamente: botões maiores, mais colunas e navegação por toque."
                : "Toque nos atalhos para abrir recursos do Android ou pesquise um aplicativo instalado.",
            13, MUTED, false
        ));

        searchField = new EditText(this);
        searchField.setSingleLine(true);
        searchField.setTextColor(TEXT);
        searchField.setHintTextColor(MUTED);
        searchField.setHint("Pesquisar aplicativos ou na Web");
        searchField.setTextSize(15);
        searchField.setImeOptions(EditorInfo.IME_ACTION_SEARCH);
        searchField.setPadding(dp(16), dp(12), dp(16), dp(12));
        searchField.setBackground(roundRect(PANEL, 20));
        LinearLayout.LayoutParams searchParams = new LinearLayout.LayoutParams(
            LinearLayout.LayoutParams.MATCH_PARENT, dp(58)
        );
        searchParams.setMargins(0, dp(20), 0, dp(24));
        page.addView(searchField, searchParams);
        searchField.setOnEditorActionListener((view, actionId, event) -> {
            if (actionId == EditorInfo.IME_ACTION_SEARCH) {
                String query = searchField.getText().toString().trim();
                if (!query.isEmpty()) openWebSearch(query);
                return true;
            }
            return false;
        });

        page.addView(sectionTitle("Controles e ferramentas"));
        GridLayout controls = new GridLayout(this);
        controls.setColumnCount(tabletMode ? 3 : 2);
        controls.setUseDefaultMargins(false);
        addQuickControl(controls, "Wi-Fi", "Conexões sem fio", Settings.ACTION_WIFI_SETTINGS);
        addQuickControl(controls, "Bluetooth", "Dispositivos próximos", Settings.ACTION_BLUETOOTH_SETTINGS);
        addQuickControl(controls, "Som", "Volume e áudio", Settings.ACTION_SOUND_SETTINGS);
        addQuickControl(controls, "Tela", "Brilho e visualização", Settings.ACTION_DISPLAY_SETTINGS);
        addQuickControl(controls, "Configurações", "Ajustes do Android", Settings.ACTION_SETTINGS);
        addQuickControl(controls, "Armazenamento", "Espaço e arquivos", Settings.ACTION_INTERNAL_STORAGE_SETTINGS);
        addQuickControl(controls, "Terminal Linux", "Shell Android sobre o kernel Linux", TERMINAL_ACTION);
        page.addView(controls);

        LinearLayout appHeader = new LinearLayout(this);
        appHeader.setGravity(Gravity.CENTER_VERTICAL);
        appHeader.setPadding(0, dp(28), 0, dp(12));
        appHeader.addView(sectionTitle("Aplicativos do telefone"),
            new LinearLayout.LayoutParams(0, -2, 1));
        appHeader.addView(text(launchableApps.size() + " encontrados", 11, MUTED, false));
        page.addView(appHeader);

        appGrid = new GridLayout(this);
        appGrid.setColumnCount(tabletMode ? 6 : 3);
        appGrid.setUseDefaultMargins(false);
        page.addView(appGrid);
        renderApps("");

        TextView footer = text(
            "O Android continua controlando o kernel, os drivers do fabricante e o hardware. " +
                "O ChromiumOS Mobile fornece a interface e acessa os recursos pelas APIs Android.",
            11, MUTED, false
        );
        footer.setPadding(0, dp(28), 0, 0);
        page.addView(footer);

        searchField.addTextChangedListener(new android.text.TextWatcher() {
            @Override public void beforeTextChanged(CharSequence s, int start, int count, int after) { }
            @Override public void onTextChanged(CharSequence s, int start, int before, int count) {
                renderApps(s == null ? "" : s.toString());
            }
            @Override public void afterTextChanged(android.text.Editable editable) { }
        });

        setContentView(root);
    }

    private void addQuickControl(GridLayout grid, String title, String detail, String action) {
        LinearLayout card = new LinearLayout(this);
        card.setOrientation(LinearLayout.VERTICAL);
        card.setGravity(Gravity.CENTER_VERTICAL);
        card.setPadding(dp(16), dp(14), dp(16), dp(14));
        card.setMinimumHeight(dp(tabletMode ? 104 : 88));
        card.setBackground(roundRect(PANEL, 18));
        card.setClickable(true);
        card.setFocusable(true);
        card.setContentDescription(title + ". " + detail);

        card.addView(text(title, 14, TEXT, true));
        TextView caption = text(detail, 11, MUTED, false);
        caption.setPadding(0, dp(6), 0, 0);
        card.addView(caption);

        GridLayout.LayoutParams params = new GridLayout.LayoutParams(
            GridLayout.spec(GridLayout.UNDEFINED, 1f),
            GridLayout.spec(GridLayout.UNDEFINED, 1f)
        );
        params.width = 0;
        params.setMargins(dp(5), dp(5), dp(5), dp(5));
        grid.addView(card, params);
        card.setOnClickListener(v -> openAndroidSettings(action));
    }

    private void renderApps(String filter) {
        if (appGrid == null) return;
        appGrid.removeAllViews();
        String needle = filter.toLowerCase(Locale.ROOT).trim();
        int shown = 0;
        for (ResolveInfo info : launchableApps) {
            String label = info.loadLabel(packageManager).toString();
            if (!needle.isEmpty() && !label.toLowerCase(Locale.ROOT).contains(needle)) continue;
            createAppTile(info, label);
            shown++;
        }
        if (shown == 0) {
            TextView empty = text(
                "Nenhum aplicativo encontrado. Pressione pesquisar para buscar na Web.",
                13, MUTED, false
            );
            GridLayout.LayoutParams params = new GridLayout.LayoutParams();
            params.width = getResources().getConfiguration().screenWidthDp >= 700
                ? dp(850) : getResources().getDisplayMetrics().widthPixels - dp(40);
            params.setMargins(dp(4), dp(8), dp(4), dp(8));
            appGrid.addView(empty, params);
        }
    }

    private void createAppTile(ResolveInfo info, String label) {
        LinearLayout tile = new LinearLayout(this);
        tile.setOrientation(LinearLayout.VERTICAL);
        tile.setGravity(Gravity.CENTER);
        tile.setPadding(dp(6), dp(14), dp(6), dp(14));
        tile.setMinimumHeight(dp(tabletMode ? 116 : 104));
        tile.setBackground(roundRect(PANEL_ALT, 18));
        tile.setClickable(true);
        tile.setFocusable(true);
        tile.setContentDescription("Abrir " + label);

        ImageView icon = new ImageView(this);
        icon.setImageDrawable(info.loadIcon(packageManager));
        tile.addView(icon, new LinearLayout.LayoutParams(dp(44), dp(44)));

        TextView name = text(label, 11, TEXT, true);
        name.setGravity(Gravity.CENTER);
        name.setMaxLines(2);
        name.setPadding(dp(2), dp(8), dp(2), 0);
        tile.addView(name);

        GridLayout.LayoutParams params = new GridLayout.LayoutParams(
            GridLayout.spec(GridLayout.UNDEFINED, 1f),
            GridLayout.spec(GridLayout.UNDEFINED, 1f)
        );
        params.width = 0;
        params.setMargins(dp(4), dp(4), dp(4), dp(4));
        tile.setOnClickListener(v -> launchApp(info));
        appGrid.addView(tile, params);
    }

    private void launchApp(ResolveInfo info) {
        try {
            Intent launch = new Intent(Intent.ACTION_MAIN);
            launch.addCategory(Intent.CATEGORY_LAUNCHER);
            launch.setClassName(info.activityInfo.packageName, info.activityInfo.name);
            launch.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK);
            startActivity(launch);
        } catch (ActivityNotFoundException | SecurityException exception) {
            Toast.makeText(this, "Não foi possível abrir esse aplicativo.", Toast.LENGTH_SHORT).show();
        }
    }

    private void openAndroidSettings(String action) {
        if (TERMINAL_ACTION.equals(action)) {
            startActivity(new Intent(this, TerminalActivity.class));
            return;
        }
        try {
            startActivity(new Intent(action));
        } catch (ActivityNotFoundException | SecurityException exception) {
            startActivity(new Intent(Settings.ACTION_SETTINGS));
        }
    }

    private void openWebSearch(String query) {
        try {
            Intent search = new Intent(Intent.ACTION_WEB_SEARCH);
            search.putExtra(SearchManager.QUERY, query);
            startActivity(search);
        } catch (ActivityNotFoundException exception) {
            Intent browser = new Intent(Intent.ACTION_VIEW,
                Uri.parse("https://www.google.com/search?q=" + Uri.encode(query)));
            try {
                startActivity(browser);
            } catch (ActivityNotFoundException ignored) {
                Toast.makeText(this, "Nenhum navegador disponível.", Toast.LENGTH_SHORT).show();
            }
        }
    }

    private TextView sectionTitle(String value) {
        return text(value, 16, TEXT, true);
    }

    private TextView text(String value, int size, int color, boolean bold) {
        TextView view = new TextView(this);
        view.setText(value);
        view.setTextSize(size);
        view.setTextColor(color);
        if (bold) view.setTypeface(Typeface.DEFAULT, Typeface.BOLD);
        return view;
    }

    private GradientDrawable roundRect(int color, int radius) {
        GradientDrawable drawable = new GradientDrawable();
        drawable.setColor(color);
        drawable.setCornerRadius(dp(radius));
        return drawable;
    }

    private int dp(int value) {
        return Math.round(value * getResources().getDisplayMetrics().density);
    }
}
