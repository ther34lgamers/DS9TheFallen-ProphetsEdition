package org.realgamers.ds9fallen;

import android.content.Context;
import android.content.SharedPreferences;
import android.system.Os;
import java.io.*;
import java.nio.file.Files;
import java.util.*;

/**
 * Builds the directory tree OldUnreal 469e expects, inside the app's private storage, from (a) the APK payload (engine modules, glibc and
 * libraries as extracted native libraries, DS9Layout.so and its table, 469e's own ini files and fonts as assets) and (b) the data folder the
 * player made on a PC from their own install (scripts/android-data.sh: the packages rebuilt for 469e, converted maps and
 * textures, the game's sounds, music and text). Nothing of the game is inside the APK.
 *
 *   files/glibc            symlinks: libc.so.6 ... -> native library dir     (the loader's --library-path)
 *   files/gconv            glibc charset converters                          (GCONV_PATH)
 *   files/game/System64    engine modules, DS9Layout.so and the executable (symlinks), layout-table.txt, 469e's ini files and Fonts (copies)
 *   files/game/System      the data folder's packages (symlinks)
 *   files/game/{Maps,Textures,Sounds,SystemLocalized,mp3,int,CustomMusic,Save}  symlinks into the data folder (saves stay with the data)
 *   files/config/DS9.ini, DS9User.ini   the settings (copied once from the data folder's templates; the game's menus change them)
 */
public final class GameLayout {
    public static final String PREFS = "ds9", KEY_DATA = "dataDir", DEFAULT_SHARED = "/sdcard/DS9TheFallen";
    /** Linked into files/game; the first four are required. */
    public static final String[] DATA_DIRS = {"Maps", "Textures", "Sounds", "SystemLocalized", "mp3", "int", "CustomMusic", "Save"};

    public static File dataRoot(Context c) {
        SharedPreferences p = c.getSharedPreferences(PREFS, Context.MODE_PRIVATE);
        return new File(p.getString(KEY_DATA, DEFAULT_SHARED));
    }
    public static void setDataRoot(Context c, String path) { c.getSharedPreferences(PREFS, Context.MODE_PRIVATE).edit().putString(KEY_DATA, path).apply(); }

    static void clearDir(File d) { File[] fs = d.listFiles(); if (fs != null) for (File f : fs) { if (f.isDirectory() && !Files.isSymbolicLink(f.toPath())) { clearDir(f); } f.delete(); } }
    static void link(File target, File link) throws Exception {
        if (link.exists() || Files.isSymbolicLink(link.toPath())) link.delete();
        Os.symlink(target.getPath(), link.getPath());
    }
    static void copy(InputStream in, File d) throws IOException {
        try (InputStream i = in; OutputStream out = new FileOutputStream(d)) { byte[] buf = new byte[65536]; int k; while ((k = i.read(buf)) > 0) out.write(buf, 0, k); }
    }
    static String[] assetList(Context c, String dir) { try { return c.getAssets().list(dir); } catch (IOException e) { return new String[0]; } }

    public static File game(Context c) { return new File(c.getFilesDir(), "game"); }
    public static File sys64(Context c) { return new File(game(c), "System64"); }

    /** The installer extracted the x86_64 libraries (ChromeOS on Intel/AMD, the x86_64 emulator), not the arm64 ones. */
    public static boolean x86(Context c) { return c.getApplicationInfo().nativeLibraryDir.endsWith("x86_64"); }
    /** An engine executable's name for this ABI: ut-bin -> ut-bin-arm64 or ut-bin-amd64. */
    public static String exe(Context c, String base) { return base + (x86(c) ? "-amd64" : "-arm64"); }
    public static File config(Context c) { File d = new File(c.getFilesDir(), "config"); d.mkdirs(); return d; }
    public static File systemIni(Context c) { return new File(config(c), "DS9.ini"); }
    public static File userIni(Context c) { return new File(config(c), "DS9User.ini"); }

    /** The map file in the data folder whose name matches `name` (with or without .dsm) ignoring case, or null. */
    public static String findMap(File data, String name) {
        String n = name.toLowerCase(Locale.ROOT); if (!n.endsWith(".dsm")) n += ".dsm";
        String[] fs = new File(data, "Maps").list(); if (fs == null) return null;
        for (String f : fs) if (f.toLowerCase(Locale.ROOT).equals(n)) return f.substring(0, f.length() - 4);
        return null;
    }

    /** Returns human-readable notes; throws only for hard errors. */
    public static List<String> prepare(Context c, File data, boolean resetIni) throws Exception {
        List<String> notes = new ArrayList<>();
        File nat = new File(c.getApplicationInfo().nativeLibraryDir), files = c.getFilesDir();
        File glibc = new File(files, "glibc"), gconv = new File(files, "gconv"), game = game(c), sys64 = sys64(c), sys = new File(game, "System"), home = new File(files, "home");
        for (File d : new File[]{glibc, gconv, sys64, sys, home}) d.mkdirs();
        clearDir(glibc); clearDir(gconv); clearDir(sys64); clearDir(sys);
        try (BufferedReader r = new BufferedReader(new InputStreamReader(c.getAssets().open(x86(c) ? "ds9-payload-x86_64.txt" : "ds9-payload.txt")))) {      // 1. payload manifest
            String l; int n = 0;
            while ((l = r.readLine()) != null) {
                String[] p = l.trim().split("\\s+"); if (p.length != 3) continue;
                link(new File(nat, p[1]), new File(p[0].equals("lib") ? glibc : p[0].equals("mod") ? sys64 : gconv, p[2])); n++;
            }
            notes.add("payload: " + n + " files linked");
        }
        copy(c.getAssets().open("gconv-modules"), new File(gconv, "gconv-modules"));
        for (String f : assetList(c, "engine")) copy(c.getAssets().open("engine/" + f), new File(sys64, f));          // 469e's ini files, layout-table.txt
        File fonts = new File(sys64, "Fonts"); fonts.mkdirs();
        for (String f : assetList(c, "fonts")) copy(c.getAssets().open("fonts/" + f), new File(fonts, f));
        // 2. the player's data folder
        File userSys = new File(data, "System"); String[] us = userSys.list(); int pk = 0;
        if (us == null) notes.add("missing data folder: " + userSys);
        else for (String n : us) if (n.toLowerCase(Locale.ROOT).endsWith(".u") || n.equalsIgnoreCase("DS9Materials.txt") || n.equalsIgnoreCase("DS9HD.txt")) { link(new File(userSys, n), new File(sys, n)); pk++; }      // packages, the materials table
        for (String d : new String[]{"CustomMusic", "Save"}) new File(data, d).mkdirs();                              // the player's own MP3s; saved games
        for (String d : DATA_DIRS) {
            File src = new File(data, d), dst = new File(game, d);
            if (dst.isDirectory() && !Files.isSymbolicLink(dst.toPath())) { clearDir(dst); dst.delete(); }               // a folder left by an earlier layout
            if (src.isDirectory()) link(src, dst); else { dst.delete(); notes.add("missing data folder: " + src); }
        }
        new File(game, "Cache").mkdirs();
        // 3. the settings: copied from the data folder's templates once (or on reset); the game's menus change them afterwards
        File ini = systemIni(c), user = userIni(c);
        if (resetIni || !ini.exists()) { copy(new FileInputStream(new File(userSys, "DS9.ini")), ini); notes.add("settings: new DS9.ini"); }
        if (resetIni || !user.exists()) copy(new FileInputStream(new File(userSys, "DS9User.ini")), user);
        notes.add("System: " + pk + " packages linked");
        return notes;
    }
}
