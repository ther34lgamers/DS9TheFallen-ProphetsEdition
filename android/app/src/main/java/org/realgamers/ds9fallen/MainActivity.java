package org.realgamers.ds9fallen;

import android.app.Activity;
import android.content.Intent;
import android.net.Uri;
import android.os.Build;
import android.os.Bundle;
import android.provider.Settings;
import android.util.Log;
import android.view.View;
import android.widget.*;
import java.io.File;

/**
 * The launcher (NAB RePumped's). Normally it starts the game at once. The setup screen (the data folder made from the player's own copy of
 * the game, "All files access", the data check, the download of OldUnreal's 469e patch, Play with a chosen renderer) comes up instead,
 * like the stock games' first-run and post-crash screens, when:
 *   - this is the first start (setup never completed with Play),
 *   - the engine is not set up: the app carries none of OldUnreal's files and downloads the patch once (EngineSetup), also after an
 *     update from a version that carried the engine,
 *   - the last session crashed, or the app recorded a device problem (LaunchState),
 *   - the app cannot read the data folder (missing folder, "All files access" not granted),
 *   - files are missing from the data folder and the player has not started the game with this data state before,
 *   - or it was asked for: the "Setup" shortcut (long-press on the icon), the game's Options > Game > Setup screen (EngineActivity), or adb
 *     extras: --ez setup true, --es data <path>, --ez check true, --ez start true (Play at once), --ez download true (downloads the
 *     patch without the question: the extra is the yes).
 * The setup screen also sets the main menu's music: a file the player picks (MP3, Ogg Vorbis, FLAC, WAV) is copied to the data folder's
 * CustomMusic and becomes Engine.DS9Settings.TitleMusic at the next start (EngineActivity writes it into the game's ini once).
 */
public class MainActivity extends Activity {
    static final String TAG = "DS9DATA";
    EditText path; TextView status, menuMusicLabel;
    static final int REQ_MUSIC = 1;
    static final String KEY_MENU_MUSIC = "menuMusicPending";            // the menu music chosen here, until the next start writes it into the ini
    static final String[] MUSIC_TYPES = {".mp3", ".ogg", ".oga", ".flac", ".wav"};   // what the engine's ALAudio decodes (DS9Music.h)

    @Override protected void onCreate(Bundle b) {
        super.onCreate(b);
        LaunchState.installCrashHandler(this);
        Intent in = getIntent();
        final boolean asked = in.getBooleanExtra("setup", false) || "true".equals(in.getStringExtra("setup")) || in.hasExtra("data") || in.hasExtra("check") || in.hasExtra("start") || in.hasExtra("download");
        if (asked) { showSetup(null, null); return; }
        new Thread(() -> {                                                        // the data check reads ~1900 file sizes: off the UI thread
            final String[] why = reasonForSetup();
            runOnUiThread(() -> { if (isFinishing() || isDestroyed()) return; if (why == null) play(null, false); else showSetup(why[0], why[1]); });
        }, "ds9-launch-check").start();
    }

    /** Null when the game can start at once, else {reason, details} for the setup screen. */
    String[] reasonForSetup() {
        String problem = LaunchState.pendingProblem(this);
        if (problem != null) { int nl = problem.indexOf("\n\n"); return new String[] { nl < 0 ? problem.trim() : problem.substring(0, nl), nl < 0 ? "" : problem.substring(nl + 2) }; }
        if (!LaunchState.setupDone(this)) return new String[] { "Welcome! Set the folder that holds the game data made from your copy of the game, then press Play. The first Play downloads " + EngineSetup.WHAT + " (about " + EngineSetup.megabytes(this) + " MB, once).", null };
        if (!EngineSetup.installed(this)) return new String[] { "The engine is not set up yet: this version downloads " + EngineSetup.WHAT + " (about " + EngineSetup.megabytes(this) + " MB, once). Press Play.", null };
        File root = GameLayout.dataRoot(this);
        DataCheck r = DataCheck.run(this, root);
        if (!r.dataRootExists) return new String[] { "The game data folder " + root + " was not found.", null };
        if (!r.accessOk) return new String[] { "The app no longer has \"All files access\", which it needs to read " + root + ".", null };
        if (!r.manifest || r.format != DataCheck.FORMAT) return new String[] { r.summary(), null };
        if ((!r.missing.isEmpty() || r.wrongSize > 0) && !dataState(root, r).equals(LaunchState.acceptedData(this))) return new String[] { "Some game files are missing or incomplete in " + root + ".", null };
        Log.i(TAG, "starting the game: " + r.summary());
        return null;
    }

    /** What the player accepted by pressing Play: the folder and which files were missing then. */
    static String dataState(File root, DataCheck r) { return root.getAbsolutePath() + "|" + r.missing.size() + "|" + r.missing.hashCode() + "|" + r.sizeDiffers.hashCode(); }

    /** Starts the game (renderer null: the one chosen in the game's menu) and leaves the launcher: quitting the game closes the app. */
    void play(String renderer, boolean fromSetup) {
        if (!EngineSetup.installed(this)) {                                      // the engine first; then this Play again
            if (status == null) { showSetup("The engine is not set up yet.", null); return; }
            final String r = renderer; askEngine(() -> play(r, true)); return;
        }
        if (fromSetup) {
            File root = new File(path.getText().toString().trim()); GameLayout.setDataRoot(this, root.getPath());
            DataCheck r = DataCheck.run(this, root); LaunchState.accepted(this, dataState(root, r));
        }
        Intent i = new Intent(this, GameActivity.class);
        if (renderer == null) renderer = getIntent().getStringExtra("renderer");      // adb: --es renderer gpu|soft|ax
        if (renderer != null) i.putExtra("renderer", renderer);
        if (getIntent().getStringExtra("map") != null) i.putExtra("map", getIntent().getStringExtra("map"));
        startActivity(i); overridePendingTransition(0, 0); finish();
    }

    void showSetup(String reason, String details) {
        LinearLayout root = new LinearLayout(this); root.setOrientation(LinearLayout.VERTICAL); root.setPadding(24, 24, 24, 24);
        TextView title = new TextView(this); title.setText(getString(R.string.app_name)); title.setTextSize(22); root.addView(title);
        if (reason != null) {
            TextView r = new TextView(this); r.setText(reason); r.setTextSize(16); r.setTextColor(0xFFFFD83A); r.setPadding(0, 12, 0, 12); root.addView(r);
        }
        TextView help = new TextView(this); help.setText("The game data is made on a PC from your own copy of the game (scripts/android-data.sh in the "
            + "project's repository) and copied to the device (android-push.sh, or any file copy). Set its location. The engine is " + EngineSetup.WHAT
            + ": only OldUnreal distributes it, so the app downloads it from OldUnreal's GitHub page once (about " + EngineSetup.megabytes(this) + " MB) and checks it."); root.addView(help);
        path = new EditText(this); path.setSingleLine(true); path.setText(GameLayout.dataRoot(this).getPath()); root.addView(path);
        root.addView(button("Choose folder...", v -> browse())); // the folders of the device's storage
        root.addView(button("Grant \"All files access\"", v -> grantAccess()));
        root.addView(button("Save location and check data", v -> check()));
        engineButton = button("", v -> { if (EngineSetup.running) EngineSetup.cancel = true; else askEngine(null); }); root.addView(engineButton);
        engineBar = new ProgressBar(this, null, android.R.attr.progressBarStyleHorizontal); engineBar.setMax(100); root.addView(engineBar);
        engineText = new TextView(this); root.addView(engineText);
        menuMusicLabel = new TextView(this); menuMusicLabel.setPadding(0, 16, 0, 0); root.addView(menuMusicLabel); showMenuMusic();
        root.addView(button("Choose a music file for the main menu", v -> pickMenuMusic()));
        root.addView(button("Use the game's own main menu music", v -> setMenuMusic("", "the game's own")));
        Button playButton = button("Play", v -> play(null, true)); root.addView(playButton);   // the renderer and resolution chosen in the game's menu
        root.addView(button("Play (GPU renderer)", v -> play("gpu", true)));
        root.addView(button("Play (GPU renderer with pixel lighting)", v -> play("ax", true)));     // AXOpenGLDrv (docs/RENDERERS.md)
        root.addView(button("Play (software renderer)", v -> play("soft", true)));
        status = new TextView(this); status.setTextSize(12); status.setTypeface(android.graphics.Typeface.MONOSPACE); status.setTextIsSelectable(true); root.addView(status);
        ScrollView sv = new ScrollView(this); sv.addView(root); setContentView(sv);   // one scrolling page: the details stay reachable on small screens
        if (details != null && !details.trim().isEmpty()) status.setText(details.trim() + "\n\n");
        playButton.requestFocus();                                                // a remote or a pad starts on Play (touch: no effect)
        Intent in = getIntent();                                                  // headless driving over adb: --es data <path> --ez check true --ez start true
        if (in.getStringExtra("data") != null) { path.setText(in.getStringExtra("data")); GameLayout.setDataRoot(this, in.getStringExtra("data")); }
        updateEngine();
        if (EngineSetup.running) watchEngine();                                   // (the screen was rebuilt while the download runs)
        if (in.getBooleanExtra("download", false) && !EngineSetup.installed(this)) { afterEngine = in.getBooleanExtra("start", false) ? () -> play(null, true) : null; EngineSetup.start(this); watchEngine(); check(); }
        else if (in.getBooleanExtra("start", false)) play(null, true);
        else check();                                                             // show the data folder's state right away
    }

    // ---- the engine: OldUnreal's patch, downloaded and unpacked on the device (EngineSetup) ----

    Button engineButton; ProgressBar engineBar; TextView engineText;
    Runnable afterEngine;                                                         // what to do once it is set up (the Play that asked)
    final android.os.Handler ui = new android.os.Handler(android.os.Looper.getMainLooper());

    /** Says what is downloaded, from where and under whose terms; "Accept and download" starts it. then: run when it is set up (or null). */
    void askEngine(Runnable then) {
        if (EngineSetup.running) { afterEngine = then; return; }
        if (EngineSetup.installed(this)) { if (then != null) then.run(); return; }
        TextView t = new TextView(this); t.setPadding(48, 24, 48, 0); t.setAutoLinkMask(android.text.util.Linkify.WEB_URLS);
        t.setText("The game runs on " + EngineSetup.WHAT + ". Only OldUnreal distributes it, so the app has none of it and sets it up now:\n\n"
            + "  - downloads it from github.com/OldUnreal (about " + EngineSetup.megabytes(this) + " MB; checked against its published checksum)\n"
            + "  - unpacks the engine for this device into the app's storage (about " + EngineSetup.UNPACKED_MB + " MB)\n"
            + "  - deletes the download\n\nYour game data folder is not changed by it. The patch is OldUnreal's, under OldUnreal's license:\n" + EngineSetup.LICENSE_URL);
        android.app.AlertDialog dlg = new android.app.AlertDialog.Builder(this).setTitle("Download " + EngineSetup.WHAT + "?").setView(t)
            .setPositiveButton("Accept and download", (d, w) -> { afterEngine = then; EngineSetup.start(this); watchEngine(); })
            .setNegativeButton("Cancel", null).show();
        // a remote or a pad (Android TV): the focus would start on the text's links, three presses away from the buttons
        dlg.getButton(android.app.AlertDialog.BUTTON_POSITIVE).requestFocus();
    }

    void updateEngine() {
        if (engineButton == null) return;
        boolean run = EngineSetup.running, have = !run && EngineSetup.installed(this);
        engineButton.setText(run ? "Cancel the download" : have ? "Engine: " + EngineSetup.WHAT + " is set up" : "Download " + EngineSetup.WHAT + " (about " + EngineSetup.megabytes(this) + " MB)");
        engineButton.setEnabled(run || !have);
        engineBar.setVisibility(run ? View.VISIBLE : View.GONE); engineBar.setProgress(EngineSetup.percent);
        String e = EngineSetup.error;
        engineText.setText(run ? EngineSetup.step + (EngineSetup.detail.isEmpty() ? "" : " (" + EngineSetup.detail + ")") : e != null && !have ? e : "");
        engineText.setVisibility(engineText.getText().length() > 0 ? View.VISIBLE : View.GONE);
    }

    /** Follows a running setup on the screen (kept on meanwhile); when it is done, the Play that asked for it goes on. */
    void watchEngine() {
        getWindow().addFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
        ui.removeCallbacksAndMessages(null);
        ui.post(new Runnable() { @Override public void run() {
            if (isFinishing() || isDestroyed()) return;
            updateEngine();
            if (EngineSetup.running) { ui.postDelayed(this, 250); return; }
            getWindow().clearFlags(android.view.WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON);
            Runnable then = afterEngine; afterEngine = null;
            if (EngineSetup.installed(MainActivity.this)) { say("engine: " + EngineSetup.WHAT + " is set up."); if (then != null) then.run(); else check(); }
            else say("engine: " + EngineSetup.error);
        } });
    }

    @Override protected void onDestroy() { ui.removeCallbacksAndMessages(null); super.onDestroy(); }

    // ---- the main menu's music ----

    /** The menu music the next start writes into the ini ("" = the game's own), or null when nothing was chosen since. */
    static String pendingMenuMusic(android.content.Context c) { return LaunchState.prefs(c).getString(KEY_MENU_MUSIC, null); }
    static void clearPendingMenuMusic(android.content.Context c) { LaunchState.prefs(c).edit().remove(KEY_MENU_MUSIC).apply(); }

    /** The current choice: a pending one, else the game's ini. */
    void showMenuMusic() {
        String v = pendingMenuMusic(this);
        if (v == null) try { v = IniFile.load(GameLayout.systemIni(this)).get("Engine.DS9Settings", "TitleMusic"); } catch (Exception e) { v = null; }
        String name = v == null || v.trim().isEmpty() ? "the game's own" : v.substring(v.lastIndexOf('/') + 1);
        menuMusicLabel.setText("Main menu music: " + name);
    }

    void setMenuMusic(String value, String name) {
        LaunchState.prefs(this).edit().putString(KEY_MENU_MUSIC, value).apply();
        runOnUiThread(this::showMenuMusic);
        say("Main menu music: " + name + " (heard from the next start)");
    }

    void pickMenuMusic() {
        Intent i = new Intent(Intent.ACTION_OPEN_DOCUMENT); i.addCategory(Intent.CATEGORY_OPENABLE); i.setType("audio/*");
        i.putExtra(Intent.EXTRA_MIME_TYPES, new String[]{"audio/*", "application/ogg", "application/x-flac"});
        try { startActivityForResult(i, REQ_MUSIC); } catch (Exception e) { say("No file picker is available: " + e); }
    }

    @Override protected void onActivityResult(int req, int result, Intent data) {
        super.onActivityResult(req, result, data);
        if (req != REQ_MUSIC || result != RESULT_OK || data == null || data.getData() == null) return;
        final Uri uri = data.getData();
        new Thread(() -> copyMenuMusic(uri), "ds9-menu-music").start();
    }

    /** Copies the picked file to <data folder>/CustomMusic (the engine reads it there as ../CustomMusic/<name>). */
    void copyMenuMusic(Uri uri) {
        String name = null; long size = -1;
        try (android.database.Cursor c = getContentResolver().query(uri, new String[]{android.provider.OpenableColumns.DISPLAY_NAME, android.provider.OpenableColumns.SIZE}, null, null, null)) {
            if (c != null && c.moveToFirst()) { name = c.getString(0); if (!c.isNull(1)) size = c.getLong(1); }
        } catch (Exception e) { Log.w(TAG, "music file name: " + e); }
        if (name == null) name = "menu-music";
        name = name.replaceAll("[^A-Za-z0-9._ ()-]", "_");
        String lower = name.toLowerCase(java.util.Locale.ROOT); boolean known = false;
        for (String t : MUSIC_TYPES) if (lower.endsWith(t)) known = true;
        if (!known) {                                                         // no usable extension: from the file's type
            String mime = getContentResolver().getType(uri); String ext = null;
            if (mime != null) switch (mime) {
                case "audio/mpeg": case "audio/mp3": ext = ".mp3"; break;
                case "audio/ogg": case "application/ogg": case "audio/vorbis": ext = ".ogg"; break;
                case "audio/flac": case "audio/x-flac": case "application/x-flac": ext = ".flac"; break;
                case "audio/wav": case "audio/x-wav": case "audio/wave": ext = ".wav"; break;
            }
            if (ext == null) { say("That file type is not supported (" + name + (mime != null ? ", " + mime : "") + "): choose an MP3, Ogg Vorbis, FLAC or WAV file."); return; }
            name = name + ext;
        }
        if (size > 128L * 1024 * 1024) { say("That file is too large (" + (size >> 20) + " MB): the game keeps the whole file in memory; 128 MB at most."); return; }
        File dir = new File(GameLayout.dataRoot(this), "CustomMusic"); dir.mkdirs();
        File out = new File(dir, name), tmp = new File(dir, name + ".part");
        try (java.io.InputStream in = getContentResolver().openInputStream(uri); java.io.OutputStream o = new java.io.FileOutputStream(tmp)) {
            byte[] buf = new byte[65536]; int k; long total = 0;
            while ((k = in.read(buf)) > 0) { o.write(buf, 0, k); total += k; if (total > 128L * 1024 * 1024) throw new java.io.IOException("larger than 128 MB"); }
        } catch (Exception e) { tmp.delete(); say("Could not copy the music file to " + dir + ": " + e); return; }
        if (out.exists() && !out.delete() || !tmp.renameTo(out)) { tmp.delete(); say("Could not write " + out); return; }
        setMenuMusic("../CustomMusic/" + name, name + " (copied to " + dir + ")");
    }

    // ---- the data folder: a folder browser (FolderBrowser) over the device's storage ----

    boolean browseWhenBack;
    boolean hasAccess() {
        return Build.VERSION.SDK_INT >= 30 ? android.os.Environment.isExternalStorageManager()
            : checkSelfPermission(android.Manifest.permission.READ_EXTERNAL_STORAGE) == android.content.pm.PackageManager.PERMISSION_GRANTED;
    }
    static boolean hasDir(File f, String name) { File[] l = f.listFiles(); if (l != null) for (File x : l) if (x.isDirectory() && x.getName().equalsIgnoreCase(name)) return true; return false; }

    void browse() {
        if (!hasAccess()) { browseWhenBack = true; say("Browsing needs \"All files access\": grant it, then the folders come up."); grantAccess(); return; }
        new FolderBrowser(this, "made by android-data.sh (it holds DS9Android.txt).", f -> new File(f, "DS9Android.txt").isFile(), folder -> {
            File up = folder.getParentFile();                                 // a System folder chosen: use the folder holding it
            if (folder.getName().equalsIgnoreCase("System") && up != null && !hasDir(folder, "System")) folder = up;
            path.setText(folder.getAbsolutePath());
            check();                                                          // saves the location and shows what is in it
        }).show(new File(path.getText().toString().trim()));
    }

    Button button(String t, View.OnClickListener l) { Button b = new Button(this); b.setText(t); b.setOnClickListener(l); showFocus(b); return b; }

    /** Shows where the focus is when the app is used with a remote or a pad: Android TV's theme draws a focused button like the
     *  others. The focused one gets the setup screen's yellow and dark text. Touch leaves no focus on a button, so nothing changes there. */
    static void showFocus(final Button b) {
        final android.content.res.ColorStateList text = b.getTextColors();
        b.setOnFocusChangeListener((v, has) -> {
            android.graphics.drawable.Drawable bg = b.getBackground(); if (bg == null) return;
            bg = bg.mutate();                                                     // (a color filter: taking a tint away again left the button white)
            if (has) bg.setColorFilter(0xFFFFD83A, android.graphics.PorterDuff.Mode.SRC_ATOP); else bg.clearColorFilter();
            b.setTextColor(has ? android.content.res.ColorStateList.valueOf(0xFF000000) : text);
        });
    }
    void say(String s) { Log.i(TAG, s); runOnUiThread(() -> status.append(s + "\n")); }

    @Override protected void onResume() { super.onResume(); if (status != null && accessAsked) { accessAsked = false; check(); if (browseWhenBack && hasAccess()) { browseWhenBack = false; browse(); } } }   // back from the permission screen
    boolean accessAsked;

    void grantAccess() {
        accessAsked = true;
        if (Build.VERSION.SDK_INT >= 30) {
            Intent i = new Intent(Settings.ACTION_MANAGE_APP_ALL_FILES_ACCESS_PERMISSION, Uri.parse("package:" + getPackageName()));
            try { startActivity(i); } catch (Exception e) { startActivity(new Intent(Settings.ACTION_MANAGE_ALL_FILES_ACCESS_PERMISSION)); }
        } else requestPermissions(new String[]{android.Manifest.permission.READ_EXTERNAL_STORAGE, android.Manifest.permission.WRITE_EXTERNAL_STORAGE}, 1);
    }

    void check() {
        String p = path.getText().toString().trim(); GameLayout.setDataRoot(this, p);
        say("data folder: " + p);
        new Thread(() -> {
            File root = new File(p); DataCheck r = DataCheck.run(this, root);
            say(r.summary());
            for (int i = 0; i < Math.min(15, r.missing.size()); i++) say("  missing: " + r.missing.get(i));
            for (int i = 0; i < Math.min(5, r.sizeDiffers.size()); i++) say("  size differs: " + r.sizeDiffers.get(i));
            say(r.required() ? "READY: all files of the data folder are present." : "NOT READY.");
            say(EngineSetup.installed(this) ? "engine: " + EngineSetup.WHAT + " is set up." : EngineSetup.running ? "engine: being set up." : "engine: not set up yet; Play downloads " + EngineSetup.WHAT + ".");
        }).start();
    }
}
