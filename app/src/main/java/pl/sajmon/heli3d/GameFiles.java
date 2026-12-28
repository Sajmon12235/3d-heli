package pl.sajmon.heli3d;

import android.content.Context;
import android.content.SharedPreferences;

import java.io.ByteArrayOutputStream;
import java.io.File;
import java.io.FileInputStream;
import java.io.FileOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.security.MessageDigest;
import java.util.Iterator;

import org.json.JSONException;
import org.json.JSONObject;

/**
 * Pliki gry i ich aktualizacja z repozytorium.
 * Nowa wersja działa na próbę, dopóki gra nie zgłosi, że się uruchomiła.
 * Jeśli tego nie zrobi, następny start wraca do wersji z aplikacji.
 */
class GameFiles {
    static final String APK = "https://github.com/Sajmon12235/3d-heli/releases/download/apk/3d-heli.apk";
    private static final String SOURCE =
            "https://raw.githubusercontent.com/Sajmon12235/3d-heli/main/app/src/main/assets/";
    private static final String MANIFEST = "version.json";
    private static final int LIMIT = 8 * 1024 * 1024;
    /** Wersja części natywnej. Podnieś ją razem z polem "shell" w version.json, gdy gra wymaga nowego APK. */
    private static final int SHELL = 1;

    private final Context context;
    private final SharedPreferences prefs;
    private final File dir;
    private final File next;

    GameFiles(Context c) {
        context = c.getApplicationContext();
        prefs = context.getSharedPreferences("update", Context.MODE_PRIVATE);
        dir = new File(context.getFilesDir(), "game");
        next = new File(context.getFilesDir(), "game.new");
        delete(next);
        if (dir.exists() && (prefs.getBoolean("trial", false) || downloaded() <= bundled())) {
            delete(dir);
        }
        prefs.edit().remove("trial").apply();
    }

    InputStream open(String path) throws IOException {
        if (!path.matches("[A-Za-z0-9_-]+([./][A-Za-z0-9_-]+)*")) throw new IOException("bad path");
        File f = new File(dir, path);
        return f.isFile() ? new FileInputStream(f) : context.getAssets().open(path);
    }

    void confirm() {
        prefs.edit().remove("trial").apply();
    }

    JSONObject check() {
        try {
            JSONObject m = new JSONObject(text(fetch(MANIFEST)));
            String state = m.getInt("code") <= Math.max(bundled(), downloaded()) ? "latest"
                    : m.optInt("shell", 1) > SHELL ? "shell" : "available";
            return new JSONObject().put("state", state).put("name", m.getString("name"))
                    .put("notes", m.optString("notes"));
        } catch (IOException | JSONException e) {
            return error("Nie udało się sprawdzić wersji. Sprawdź internet i spróbuj ponownie.");
        }
    }

    JSONObject install() {
        try {
            byte[] raw = fetch(MANIFEST);
            JSONObject m = new JSONObject(text(raw));
            if (m.optInt("shell", 1) > SHELL) return check();
            JSONObject list = m.getJSONObject("files");
            delete(next);
            for (Iterator<String> i = list.keys(); i.hasNext(); ) {
                String name = i.next();
                if (!name.matches("[A-Za-z0-9_-]+(\\.[A-Za-z0-9_-]+)+")) throw new IOException("bad name");
                byte[] data = fetch(name);
                if (!sha256(data).equals(list.getString(name))) {
                    return error("Nowa wersja jest jeszcze publikowana. Spróbuj za kilka minut.");
                }
                write(name, data);
            }
            write(MANIFEST, raw);
            prefs.edit().putBoolean("trial", true).commit();
            delete(dir);
            if (!next.renameTo(dir)) throw new IOException("rename");
            return new JSONObject().put("state", "installed");
        } catch (IOException | JSONException e) {
            delete(next);
            return error("Nie udało się pobrać aktualizacji. Spróbuj ponownie.");
        }
    }

    private static JSONObject error(String message) {
        JSONObject o = new JSONObject();
        try {
            o.put("state", "error").put("msg", message);
        } catch (JSONException ignored) {
            // stałe klucze, nie wystąpi
        }
        return o;
    }

    private int bundled() {
        try (InputStream in = context.getAssets().open(MANIFEST)) {
            return new JSONObject(text(read(in))).getInt("code");
        } catch (IOException | JSONException e) {
            return 0;
        }
    }

    private int downloaded() {
        try (InputStream in = new FileInputStream(new File(dir, MANIFEST))) {
            return new JSONObject(text(read(in))).getInt("code");
        } catch (IOException | JSONException e) {
            return 0;
        }
    }

    /** Trzy próby, bo łącze komórkowe potrafi zerwać pobieranie w połowie. */
    private static byte[] fetch(String name) throws IOException {
        for (int attempt = 1; ; attempt++) {
            try {
                return fetchOnce(name);
            } catch (IOException e) {
                if (attempt == 3) throw e;
            }
        }
    }

    private static byte[] fetchOnce(String name) throws IOException {
        HttpURLConnection c = (HttpURLConnection) new URL(SOURCE + name).openConnection();
        c.setConnectTimeout(10000);
        c.setReadTimeout(15000);
        c.setUseCaches(false);
        try {
            if (c.getResponseCode() != 200) throw new IOException("HTTP " + c.getResponseCode());
            try (InputStream in = c.getInputStream()) {
                return read(in);
            }
        } finally {
            c.disconnect();
        }
    }

    private void write(String name, byte[] data) throws IOException {
        if (!next.isDirectory() && !next.mkdirs()) throw new IOException("mkdir");
        try (FileOutputStream out = new FileOutputStream(new File(next, name))) {
            out.write(data);
        }
    }

    private static byte[] read(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buf = new byte[16384];
        for (int n; (n = in.read(buf)) > 0; ) {
            out.write(buf, 0, n);
            if (out.size() > LIMIT) throw new IOException("too big");
        }
        return out.toByteArray();
    }

    private static String text(byte[] b) {
        return new String(b, StandardCharsets.UTF_8);
    }

    private static String sha256(byte[] data) throws IOException {
        try {
            StringBuilder s = new StringBuilder();
            for (byte b : MessageDigest.getInstance("SHA-256").digest(data)) s.append(String.format("%02x", b));
            return s.toString();
        } catch (java.security.NoSuchAlgorithmException e) {
            throw new IOException(e);
        }
    }

    private static void delete(File f) {
        File[] inside = f.listFiles();
        if (inside != null) for (File x : inside) delete(x);
        f.delete();
    }
}
