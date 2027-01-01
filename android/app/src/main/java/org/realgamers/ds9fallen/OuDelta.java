package org.realgamers.ds9fallen;

import java.io.*;
import java.nio.charset.StandardCharsets;
import java.nio.file.Files;
import java.security.MessageDigest;
import java.util.ArrayList;
import java.util.List;

/**
 * A byte delta of a change the port makes to one of OldUnreal's files (Engine.so and Fire.so: the class size check, the script-size
 * assertions, the original's float-to-int truncation), as packaging/setup/ou_delta.py makes them for the desktop packages: the app carries
 * the change, never the file. tools/android_payload.py writes each as text, one item a line:
 *
 *   old <sha256> <size>            the file of OldUnreal's the delta was made from
 *   new <sha256> <size>            the changed file
 *   h <offset> <old hex> <new hex> a changed run of bytes
 *   a <hex>                        what the changed file has beyond the old one's end (left out when nothing)
 *
 * apply checks the old file's SHA-256 and every run's old bytes (another OldUnreal release is refused) and the result's SHA-256.
 * Plain Java, so it runs on the PC too: java OuDelta.java <delta> <file> <out>
 */
final class OuDelta {
    String oldSha, newSha; int oldSize, newSize;
    final List<long[]> at = new ArrayList<>(); final List<byte[]> was = new ArrayList<>(), now = new ArrayList<>();
    byte[] append = new byte[0];

    static OuDelta parse(InputStream in) throws IOException {
        OuDelta d = new OuDelta();
        try (BufferedReader r = new BufferedReader(new InputStreamReader(in, StandardCharsets.US_ASCII))) {
            String l;
            while ((l = r.readLine()) != null) {
                String[] p = l.trim().split(" ");
                if (p[0].equals("old") && p.length == 3) { d.oldSha = p[1]; d.oldSize = Integer.parseInt(p[2]); }
                else if (p[0].equals("new") && p.length == 3) { d.newSha = p[1]; d.newSize = Integer.parseInt(p[2]); }
                else if (p[0].equals("h") && p.length == 4) { d.at.add(new long[]{Long.parseLong(p[1])}); d.was.add(unhex(p[2])); d.now.add(unhex(p[3])); }
                else if (p[0].equals("a") && p.length == 2) d.append = unhex(p[1]);
                else if (!l.trim().isEmpty()) throw new IOException("not a delta: " + (l.length() > 40 ? l.substring(0, 40) : l));
            }
        } catch (NumberFormatException e) { throw new IOException("not a delta: " + e.getMessage()); }
        if (d.oldSha == null || d.newSha == null) throw new IOException("not a delta: no checksums");
        return d;
    }

    /** The changed file's bytes, from OldUnreal's. */
    byte[] apply(byte[] old) throws IOException {
        String have = sha256(old);
        if (have.equals(newSha)) return old;
        if (!have.equals(oldSha) || old.length != oldSize) throw new IOException("this is not the file the change was made for (another OldUnreal release?)");
        byte[] b = new byte[newSize];
        System.arraycopy(old, 0, b, 0, Math.min(old.length, newSize));
        for (int i = 0; i < at.size(); i++) {
            int off = (int) at.get(i)[0]; byte[] o = was.get(i), n = now.get(i);
            if (off < 0 || o.length != n.length || off + n.length > Math.min(old.length, newSize)) throw new IOException("a change lies outside the file, at " + off);
            for (int k = 0; k < o.length; k++) if (old[off + k] != o[k]) throw new IOException("the bytes differ at " + (off + k));
            System.arraycopy(n, 0, b, off, n.length);
        }
        if (newSize > old.length) {
            if (append.length != newSize - old.length) throw new IOException("the added bytes do not fit");
            System.arraycopy(append, 0, b, old.length, append.length);
        }
        if (!sha256(b).equals(newSha)) throw new IOException("the result is not the expected file");
        return b;
    }

    static byte[] unhex(String s) throws IOException {
        if (s.length() % 2 != 0) throw new IOException("not a delta: odd hex");
        byte[] b = new byte[s.length() / 2];
        for (int i = 0; i < b.length; i++) {
            int hi = Character.digit(s.charAt(2 * i), 16), lo = Character.digit(s.charAt(2 * i + 1), 16);
            if (hi < 0 || lo < 0) throw new IOException("not a delta: bad hex");
            b[i] = (byte) (hi << 4 | lo);
        }
        return b;
    }

    static String sha256(byte[] b) throws IOException {
        try {
            StringBuilder s = new StringBuilder(); for (byte x : MessageDigest.getInstance("SHA-256").digest(b)) s.append(String.format("%02x", x));
            return s.toString();
        } catch (java.security.NoSuchAlgorithmException e) { throw new IOException(e); }
    }

    public static void main(String[] a) throws IOException {
        if (a.length != 3) { System.err.println("usage: OuDelta <delta> <file> <out>"); System.exit(2); }
        byte[] out;
        try (InputStream in = new FileInputStream(a[0])) { out = parse(in).apply(Files.readAllBytes(new File(a[1]).toPath())); }
        Files.write(new File(a[2]).toPath(), out);
    }
}
