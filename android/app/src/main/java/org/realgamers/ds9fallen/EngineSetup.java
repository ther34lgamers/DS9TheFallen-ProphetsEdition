package org.realgamers.ds9fallen;

import android.content.Context;
import android.util.Log;
import java.io.*;
import java.net.HttpURLConnection;
import java.net.URL;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;

/**
 * The engine, as on the desktop: the app carries none of OldUnreal's files. The first start downloads OldUnreal's Unreal Tournament patch
 * 469e for Linux (the archive for this device's CPU) from OldUnreal's release page, checks its SHA-256 against the pinned value
 * (assets/oldunreal.txt: the 469e-linux-arm64 and 469e-linux-amd64 lines of packaging/setup/oldunreal.manifest), and unpacks the engine's
 * folder into the app's private storage:
 *
 *   files/engine/SystemARM64 (or System64)   the engine for this device's CPU, with its ini templates and fonts (without the OpenGL and
 *                                            Vulkan devices and udemo, which the app does not run). Nothing else of the archive is
 *                                            unpacked: the game's packages, maps and text come from the player's data folder.
 *   files/engine/.ou-stamp                   what was installed: "<key> <sha256>"
 *   files/patched/Engine.so, Fire.so         the files the port changes, made here from the downloaded ones and the app's byte deltas
 *                                            (assets/oudelta-<abi>, OuDelta), each with a .stamp naming its delta. The downloaded files
 *                                            stay as they are, so an update of the app with other deltas needs no new download.
 *
 * GameLayout lays the game's folder out from them, the app's own libraries and the player's data folder. The download continues where it
 * stopped; nothing of it is used before the checksum matches; the archive is deleted after unpacking.
 * One run at a time, on its own thread; the setup screen polls step, percent, detail and error.
 */
final class EngineSetup {
    static final String TAG = "DS9SETUP", WHAT = "OldUnreal's Unreal Tournament patch 469e", LICENSE_URL = "https://github.com/OldUnreal/UnrealTournamentPatches/blob/master/LICENSE.md";
    static final int UNPACKED_MB = 20;                                              // about what files/engine and files/patched take
    static final String[] SKIP = {"udemo.so", "OpenGLDrv.so", "XOpenGLDrv.so", "VulkanDrv.so"};      // the app draws through NabGpuDrv, AXOpenGLDrv or SoftDrv (tools/android_payload.py leaves them out too)

    static volatile boolean running, cancel;
    static volatile String step = "", detail = "", error;
    static volatile int percent;

    String key, file, sha, url; long size;

    /** The pinned download for this device's CPU. */
    static EngineSetup pinned(Context c) throws IOException {
        String want = GameLayout.x86(c) ? "469e-linux-amd64" : "469e-linux-arm64";
        try (BufferedReader r = new BufferedReader(new InputStreamReader(c.getAssets().open("oldunreal.txt"), StandardCharsets.UTF_8))) {
            String l;
            while ((l = r.readLine()) != null) {
                String[] p = l.trim().split("\\s+"); if (p.length != 6 || l.startsWith("#") || !p[0].equals(want)) continue;
                EngineSetup e = new EngineSetup(); e.key = p[0]; e.file = p[1]; e.sha = p[2]; e.size = Long.parseLong(p[3]); e.url = p[5];
                if (!e.url.startsWith("https://")) throw new IOException("the pinned download is not https");
                return e;
            }
        }
        throw new IOException("assets/oldunreal.txt names no download for this device (" + want + ")");
    }

    static File dir(Context c) { return new File(c.getFilesDir(), "engine"); }
    /** The patch's folder with this device's engine. */
    static String archDir(Context c) { return GameLayout.x86(c) ? "System64" : "SystemARM64"; }
    static File archFolder(Context c) { return new File(dir(c), archDir(c)); }
    static long megabytes(Context c) { try { return pinned(c).size / 1048576; } catch (IOException e) { return 72; } }

    /** The pinned patch is unpacked for this device. */
    static boolean installed(Context c) {
        try {
            EngineSetup e = pinned(c); File stamp = new File(dir(c), ".ou-stamp");
            return stamp.isFile() && new String(Files.readAllBytes(stamp.toPath()), StandardCharsets.UTF_8).trim().equals(e.key + " " + e.sha)
                && new File(archFolder(c), GameLayout.exe(c, "ut-bin")).isFile() && new File(archFolder(c), "Default.ini").isFile();
        } catch (IOException e) { return false; }
    }

    /** Starts the download and setup unless one is running. */
    static synchronized void start(Context context) {
        if (running) return;
        final Context c = context.getApplicationContext();
        running = true; cancel = false; error = null; step = "Starting"; detail = ""; percent = 0;
        new Thread(() -> {
            try { pinned(c).run(c); }
            catch (Cancelled e) { error = "Cancelled. The download continues where it stopped."; }
            catch (Throwable t) { Log.e(TAG, "setup failed", t); error = t instanceof IOException && t.getMessage() != null ? t.getMessage() : t.toString(); }
            finally { running = false; }
        }, "ds9-engine-setup").start();
    }

    static final class Cancelled extends IOException { }
    static void check() throws Cancelled { if (cancel) throw new Cancelled(); }
    static void at(String s) { step = s; detail = ""; percent = 0; Log.i(TAG, s); }
    static String mb(long b) { return String.format(java.util.Locale.US, "%.1f", b / 1048576.0); }

    void run(Context c) throws IOException {
        File files = c.getFilesDir(), cache = new File(files, "download"), archive = new File(cache, file), part = new File(cache, file + ".part");
        File fresh = new File(files, "engine.new"), engine = dir(c);
        if (!cache.isDirectory() && !cache.mkdirs()) throw new IOException("Cannot create " + cache);
        long need = size + 2L * UNPACKED_MB * 1048576 - (part.isFile() ? part.length() : 0);                 // the archive and what is unpacked from it
        if (files.getUsableSpace() < need) throw new IOException("Not enough free storage: the engine needs about " + need / 1048576 + " MB while it is set up (about " + UNPACKED_MB + " MB afterwards).");
        at("Step 1 of 3: downloading " + WHAT);
        if (!(archive.isFile() && archive.length() == size)) { download(part); if (!part.renameTo(archive)) throw new IOException("Cannot rename " + part); }
        at("Step 2 of 3: checking the download");
        String got = sha256(archive);
        if (!got.equals(sha)) { archive.delete(); throw new IOException("The download does not match OldUnreal's published checksum (got " + got + "). Try again; if it stays, the app needs an update."); }
        at("Step 3 of 3: unpacking");
        deleteTree(fresh);
        final String mine = archDir(c);
        TarBz2.Filter filter = name -> {                                               // this device's engine folder, nothing else
            int s = name.indexOf('/'); String top = s < 0 ? name : name.substring(0, s), base = name.substring(name.lastIndexOf('/') + 1);
            if (!top.equals(mine)) return false;
            for (String x : SKIP) if (base.equals(x)) return false;
            return true;
        };
        int n;
        try (InputStream in = new FileInputStream(archive)) {
            n = TarBz2.extract(in, fresh, filter, (bytes, entries) -> { check(); percent = (int) (bytes * 100 / size); detail = entries + " files"; });
        } catch (Cancelled e) { deleteTree(fresh); throw e; }
        catch (IOException e) { deleteTree(fresh); archive.delete(); throw new IOException("Could not unpack the download: " + e.getMessage(), e); }
        if (!new File(fresh, mine + "/" + GameLayout.exe(c, "ut-bin")).isFile()) { deleteTree(fresh); throw new IOException("The download has no engine for this device (" + mine + ")."); }
        try (OutputStream o = new FileOutputStream(new File(fresh, ".ou-stamp"))) { o.write((key + " " + sha + "\n").getBytes(StandardCharsets.UTF_8)); }
        deleteTree(engine); deleteTree(patchedDir(c));
        if (!fresh.renameTo(engine)) throw new IOException("Cannot install into " + engine);
        detail = "the port's changes"; patched(c);                                     // (a failure here shows on the setup screen, not at Play)
        deleteTree(cache);
        percent = 100; detail = n + " files"; step = "The engine is set up."; Log.i(TAG, "engine set up: " + n + " entries in " + engine);
    }

    // ---- the files of OldUnreal's the port changes: made on the device from the downloaded ones and the app's deltas ----

    static File patchedDir(Context c) { return new File(c.getFilesDir(), "patched"); }
    static String deltaAssets(Context c) { return "oudelta-" + (GameLayout.x86(c) ? "x86_64" : "arm64-v8a"); }

    /** The changed files, made where they are missing or the app's delta is another one than they were made with. They go into the
     *  engine's working folder in place of OldUnreal's (GameLayout). */
    static synchronized List<File> patched(Context c) throws IOException {
        File dir = patchedDir(c); List<File> out = new ArrayList<>(); List<String> keep = new ArrayList<>();
        String[] deltas = c.getAssets().list(deltaAssets(c));
        if (deltas == null) deltas = new String[0];
        if (deltas.length > 0 && !dir.isDirectory() && !dir.mkdirs()) throw new IOException("Cannot create " + dir);
        for (String a : deltas) {
            if (!a.endsWith(".oudelta")) continue;
            String name = a.substring(0, a.length() - 8); File f = new File(dir, name), stamp = new File(dir, name + ".stamp");
            byte[] delta = readAll(c.getAssets().open(deltaAssets(c) + "/" + a)); String tag = OuDelta.sha256(delta);
            keep.add(name); keep.add(name + ".stamp"); out.add(f);
            if (f.isFile() && stamp.isFile() && new String(Files.readAllBytes(stamp.toPath()), StandardCharsets.UTF_8).trim().equals(tag)) continue;
            File src = new File(archFolder(c), name);
            if (!src.isFile()) throw new IOException("The engine has no " + name + " to change: download it again (the setup screen).");
            byte[] made;
            try { made = OuDelta.parse(new ByteArrayInputStream(delta)).apply(Files.readAllBytes(src.toPath())); }
            catch (IOException e) { throw new IOException("Cannot make the port's " + name + ": " + e.getMessage(), e); }
            File tmp = new File(dir, name + ".new"); stamp.delete();
            try (OutputStream o = new FileOutputStream(tmp)) { o.write(made); }
            if (f.exists() && !f.delete() || !tmp.renameTo(f)) throw new IOException("Cannot write " + f);
            try (OutputStream o = new FileOutputStream(stamp)) { o.write((tag + "\n").getBytes(StandardCharsets.UTF_8)); }
            Log.i(TAG, "changed " + name + " (" + made.length + " bytes)");
        }
        File[] have = dir.listFiles(); if (have != null) for (File f : have) if (!keep.contains(f.getName())) deleteTree(f);      // (a delta an update dropped)
        return out;
    }

    static byte[] readAll(InputStream in) throws IOException {
        try (InputStream i = in) { ByteArrayOutputStream o = new ByteArrayOutputStream(); byte[] buf = new byte[1 << 16]; int k; while ((k = i.read(buf)) > 0) o.write(buf, 0, k); return o.toByteArray(); }
    }

    /** url -> part, continuing a partial file; three tries. */
    void download(File part) throws IOException {
        IOException last = null;
        for (int attempt = 0; attempt < 3; attempt++) {
            check();
            long have = part.isFile() ? part.length() : 0;
            if (have == size) return;
            if (have > size) { part.delete(); have = 0; }                                 // a damaged, too long file: start again
            try {
                HttpURLConnection h = open(url, have);
                try {
                    int code = h.getResponseCode();
                    if (code == 416) { part.delete(); continue; }
                    if (code != 200 && code != 206) throw new IOException("The download failed: HTTP " + code + " from " + new URL(url).getHost());
                    boolean append = code == 206;
                    if (!append) have = 0;
                    try (InputStream in = h.getInputStream(); OutputStream out = new FileOutputStream(part, append)) {
                        byte[] buf = new byte[1 << 16]; int k;
                        while ((k = in.read(buf)) > 0) {
                            check(); out.write(buf, 0, k); have += k;
                            if (have > size) throw new IOException("The download is larger than OldUnreal's published file.");
                            percent = (int) (have * 100 / size); detail = mb(have) + " of " + mb(size) + " MB";
                        }
                    }
                } finally { h.disconnect(); }
                if (part.length() == size) return;
                last = new IOException("The download stopped early.");
            } catch (Cancelled e) { throw e; }
            catch (IOException e) { last = e; Log.w(TAG, "download attempt " + (attempt + 1) + " failed", e); }
            try { Thread.sleep(2000); } catch (InterruptedException e) { throw new Cancelled(); }
        }
        throw new IOException("The download failed. Check the internet connection and try again: it continues where it stopped.\n(" + (last == null ? "no data" : last.getMessage() == null ? last.toString() : last.getMessage()) + ")");
    }

    /** A GET that follows redirects itself (GitHub sends the file from another host), https only. */
    static HttpURLConnection open(String url, long from) throws IOException {
        for (int hop = 0; hop < 6; hop++) {
            URL u = new URL(url);
            if (!"https".equals(u.getProtocol())) throw new IOException("The download was redirected away from https.");
            HttpURLConnection h = (HttpURLConnection) u.openConnection();
            h.setInstanceFollowRedirects(false); h.setConnectTimeout(20000); h.setReadTimeout(30000);
            h.setRequestProperty("User-Agent", "DS9TheFallen-Android"); h.setRequestProperty("Accept-Encoding", "identity");
            if (from > 0) h.setRequestProperty("Range", "bytes=" + from + "-");
            int code = h.getResponseCode();
            if (code == 301 || code == 302 || code == 303 || code == 307 || code == 308) {
                String to = h.getHeaderField("Location"); h.disconnect();
                if (to == null) throw new IOException("The download was redirected to nowhere.");
                url = new URL(u, to).toString(); continue;
            }
            return h;
        }
        throw new IOException("The download was redirected too often.");
    }

    String sha256(File f) throws IOException {
        try (InputStream in = new FileInputStream(f)) {
            MessageDigest d = MessageDigest.getInstance("SHA-256"); byte[] buf = new byte[1 << 16]; int k; long done = 0;
            while ((k = in.read(buf)) > 0) { check(); d.update(buf, 0, k); done += k; percent = (int) (done * 100 / Math.max(1, f.length())); }
            StringBuilder s = new StringBuilder(); for (byte b : d.digest()) s.append(String.format("%02x", b));
            return s.toString();
        } catch (java.security.NoSuchAlgorithmException e) { throw new IOException(e); }
    }

    /** Deletes a folder and what is in it; a symbolic link is removed, never followed. */
    static void deleteTree(File f) {
        if (!Files.isSymbolicLink(f.toPath())) { File[] l = f.listFiles(); if (l != null) for (File x : l) deleteTree(x); }
        f.delete();
    }
}
