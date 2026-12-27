package pl.sajmon.heli3d;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Bundle;
import android.view.View;
import android.view.WindowManager;
import android.webkit.JavascriptInterface;
import android.webkit.WebResourceRequest;
import android.webkit.WebResourceResponse;
import android.webkit.WebSettings;
import android.webkit.WebView;
import android.webkit.WebViewClient;

import java.io.ByteArrayInputStream;
import java.io.IOException;
import java.util.concurrent.ExecutorService;
import java.util.concurrent.Executors;

import org.json.JSONObject;

/** Pełnoekranowe okno z grą. Pliki gry pochodzą z aplikacji albo z pobranej aktualizacji. */
public class MainActivity extends Activity {
    // Adres umowny: niczego nie pobiera z sieci, wszystkie pliki podaje shouldInterceptRequest.
    private static final String HOST = "appassets.androidplatform.net";
    private static final String START = "https://" + HOST + "/index.html";

    private final ExecutorService worker = Executors.newSingleThreadExecutor();
    private WebView web;
    private GameFiles files;

    @Override
    protected void onCreate(Bundle state) {
        super.onCreate(state);
        getWindow().addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        files = new GameFiles(this);
        web = new WebView(this);
        web.setBackgroundColor(getColor(R.color.dark));
        web.setOverScrollMode(View.OVER_SCROLL_NEVER);
        WebSettings s = web.getSettings();
        s.setJavaScriptEnabled(true);
        s.setDomStorageEnabled(true); // rekord i ustawienia gracza
        s.setMediaPlaybackRequiresUserGesture(false);
        s.setCacheMode(WebSettings.LOAD_NO_CACHE);
        s.setAllowFileAccess(false);
        s.setAllowContentAccess(false);
        s.setTextZoom(100);
        web.setWebViewClient(new WebViewClient() {
            @Override
            public WebResourceResponse shouldInterceptRequest(WebView v, WebResourceRequest r) {
                try {
                    if (HOST.equals(r.getUrl().getHost())) {
                        String path = r.getUrl().getPath().substring(1);
                        return new WebResourceResponse(mime(path), "utf-8", files.open(path));
                    }
                } catch (IOException | RuntimeException ignored) {
                    // brak pliku: odpowiedź 404 poniżej
                }
                return new WebResourceResponse("text/plain", "utf-8", 404, "Not Found", null,
                        new ByteArrayInputStream(new byte[0]));
            }

            @Override
            public boolean shouldOverrideUrlLoading(WebView v, WebResourceRequest r) {
                return true; // gra nie otwiera innych stron
            }
        });
        web.addJavascriptInterface(new Bridge(), "HeliApp");
        setContentView(web);
        web.loadUrl(START);
    }

    private static String mime(String path) {
        if (path.endsWith(".html")) return "text/html";
        if (path.endsWith(".js")) return "text/javascript";
        if (path.endsWith(".woff2")) return "font/woff2";
        if (path.endsWith(".json")) return "application/json";
        return "application/octet-stream";
    }

    /** Funkcje dostępne w grze jako window.HeliApp. */
    private class Bridge {
        /** Gra wystartowała poprawnie, więc zostaje. */
        @JavascriptInterface
        public void ready() {
            files.confirm();
        }

        @JavascriptInterface
        public void check() {
            worker.execute(() -> report(files.check()));
        }

        @JavascriptInterface
        public void install() {
            worker.execute(() -> {
                JSONObject r = files.install();
                if ("installed".equals(r.optString("state"))) runOnUiThread(() -> web.loadUrl(START));
                else report(r);
            });
        }

        @JavascriptInterface
        public void openDownload() {
            runOnUiThread(() -> {
                try {
                    startActivity(new Intent(Intent.ACTION_VIEW, Uri.parse(GameFiles.APK)));
                } catch (RuntimeException ignored) {
                    // brak przeglądarki w telefonie
                }
            });
        }
    }

    private void report(JSONObject r) {
        runOnUiThread(() -> {
            if (!isDestroyed()) web.evaluateJavascript("window.heliUpdate&&heliUpdate(" + r + ")", null);
        });
    }

    @Override
    public void onWindowFocusChanged(boolean focused) {
        super.onWindowFocusChanged(focused);
        if (focused) hideBars();
    }

    @SuppressWarnings("deprecation")
    private void hideBars() {
        getWindow().getDecorView().setSystemUiVisibility(
                View.SYSTEM_UI_FLAG_IMMERSIVE_STICKY | View.SYSTEM_UI_FLAG_FULLSCREEN
                | View.SYSTEM_UI_FLAG_HIDE_NAVIGATION | View.SYSTEM_UI_FLAG_LAYOUT_STABLE
                | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
    }

    /** Wstecz: zamyka opcje, włącza pauzę albo wraca do lobby; z lobby zamyka grę. */
    @Override
    @SuppressWarnings("deprecation")
    public void onBackPressed() {
        web.evaluateJavascript("window.apacheGame?apacheGame.back():0",
                r -> { if (!"1".equals(r)) finish(); });
    }

    @Override
    protected void onPause() {
        web.onPause();
        super.onPause();
    }

    @Override
    protected void onResume() {
        super.onResume();
        web.onResume();
    }

    @Override
    protected void onDestroy() {
        worker.shutdownNow();
        web.destroy();
        super.onDestroy();
    }
}
