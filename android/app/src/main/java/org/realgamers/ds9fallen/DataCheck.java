package org.realgamers.ds9fallen;

import android.content.Context;
import android.os.Build;
import android.os.Environment;
import java.io.*;
import java.util.*;

/**
 * Checks the data folder against its manifest, DS9Android.txt (written by scripts/android-data.sh): "format N", "commit
 * <sha>", then "size<TAB>path" for every file. A missing or short file means an incomplete copy; another format means the folder was made
 * for a different version of the app; another commit than the APK's is reported (the rebuilt packages and the APK's DS9Layout.so belong
 * together), but does not stop the game.
 */
public final class DataCheck {
    /** The data folder layout this app reads (android-data.sh FORMAT). */
    public static final int FORMAT = 1;
    public int expected, present, wrongSize, format = -1;
    public String commit, apkCommit;
    public final List<String> missing = new ArrayList<>(), sizeDiffers = new ArrayList<>();
    public boolean dataRootExists, accessOk, manifest;

    public boolean required() { return dataRootExists && accessOk && manifest && format == FORMAT && missing.isEmpty() && wrongSize == 0; }
    public boolean commitDiffers() { return commit != null && apkCommit != null && !commit.equals(apkCommit); }

    /** True if `root` is outside the app's own storage and the app does not (yet) hold "All files access". */
    public static boolean needsAllFilesAccess(Context c, File root) {
        String p = root.getAbsolutePath();
        boolean own = p.startsWith(c.getFilesDir().getAbsolutePath()) || p.contains("/Android/data/" + c.getPackageName());
        return !own && Build.VERSION.SDK_INT >= 30 && !Environment.isExternalStorageManager();
    }

    static String apkCommit(Context c) {
        try (BufferedReader in = new BufferedReader(new InputStreamReader(c.getAssets().open("build.txt")))) {
            String l; while ((l = in.readLine()) != null) if (l.startsWith("commit ")) return l.substring(7).trim();
        } catch (IOException e) { }
        return null;
    }

    public static DataCheck run(Context c, File root) {
        DataCheck r = new DataCheck();
        r.apkCommit = apkCommit(c);
        r.dataRootExists = root.isDirectory(); r.accessOk = !needsAllFilesAccess(c, root);
        if (!r.dataRootExists || !r.accessOk) return r;
        File m = new File(root, "DS9Android.txt");
        if (!m.isFile()) return r;
        r.manifest = true;
        try (BufferedReader in = new BufferedReader(new FileReader(m))) {
            String l;
            while ((l = in.readLine()) != null) {
                if (l.startsWith("format ")) { r.format = Integer.parseInt(l.substring(7).trim()); continue; }
                if (l.startsWith("commit ")) { r.commit = l.substring(7).trim(); continue; }
                int t = l.indexOf('\t'); if (t < 0) continue;
                long size = Long.parseLong(l.substring(0, t)); String rel = l.substring(t + 1);
                r.expected++;
                File f = new File(root, rel);
                if (!f.isFile()) r.missing.add(rel);
                else { r.present++; if (f.length() != size) { r.wrongSize++; r.sizeDiffers.add(rel); } }
            }
        } catch (Exception e) { r.missing.add("(DS9Android.txt unreadable: " + e + ")"); }
        return r;
    }

    public String summary() {
        if (!dataRootExists) return "Data folder does not exist.";
        if (!accessOk) return "The app needs \"All files access\" to read this folder.";
        if (!manifest) return "No DS9Android.txt in the folder: it was not made by android-data.sh (see the app's instructions).";
        if (format != FORMAT) return "The folder was made for another version of the app (data format " + format + ", this app reads " + FORMAT + "): make it again with android-data.sh.";
        StringBuilder b = new StringBuilder(present + " of " + expected + " files present");
        if (wrongSize > 0) b.append(", ").append(wrongSize).append(" with a different size (copy not finished?)");
        if (!missing.isEmpty()) { b.append(". Missing ").append(missing.size()).append(", e.g. "); for (int i = 0; i < Math.min(5, missing.size()); i++) b.append(i > 0 ? ", " : "").append(missing.get(i)); }
        if (commitDiffers()) b.append(". Note: the folder was made from build ").append(commit).append(", this app is ").append(apkCommit).append(" (if the game misbehaves, make the folder again from the same build)");
        return b.toString();
    }
}
