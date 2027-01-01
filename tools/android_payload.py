#!/usr/bin/env python3
"""Stage the DS9 Android app's own native files (arm64): every ELF of ours becomes an extracted native library.

Android only extracts files named lib*.so into an app's native-library folder. So every ELF is copied to jniLibs/arm64-v8a/ under an
opaque name and listed in assets/ds9-payload.txt (GameLayout.java links the real names):

    lib <packaged> <real name>    -> files/glibc/<real name>        glibc and dependency libraries (the loader's --library-path)
    mod <packaged> <real name>    -> files/game/System64/<real name> our modules: DS9Layout.so and the render devices (symlinks)
    gconv <packaged> <real name>  -> files/gconv/<real name>         glibc charset converters (GCONV_PATH)

The APK carries none of OldUnreal's files: the app downloads OldUnreal's 469e patch for Linux at its first start (EngineSetup.java;
assets/oldunreal.txt holds its pinned lines of packaging/setup/oldunreal.manifest, one per CPU). The engine is only read here
(third_party/oldunreal-469e, scripts/fetch-deps.sh), for two things:
  * the changes the port makes to it, as the desktop runtime gets them: Engine.so's class size check (tools/patch_engine.py), the
    script-size assertions of Engine.so and Fire.so (tools/patch_size_asserts.py) and the original's float-to-int truncation
    (tools/patch_truncation.py). They are made on a copy in build/ds9/android-engine and packaged as byte deltas
    (assets/oudelta-<abi>/<file>.oudelta: packaging/setup/ou_delta.py's, as text for OuDelta.java), which the app applies to the
    downloaded files;
  * the libraries it needs: those that are not in its own folder come from the sysroot and are packaged.
Ours: DS9Layout.so (PLATFORM=linux-arm64 scripts/build-layout.sh), NabGpuDrv.so (scripts/build-gpudrv.sh 469 linux-arm64),
AXOpenGLDrv.so (scripts/build-axopengl.sh 469 linux-arm64), SoftDrv.so (PKG=SoftDrv PLATFORM=linux-arm64
SYSROOT=build/sysroot-release-linux-arm64 scripts/build-softdrv.sh).
Assets: the pinned download, the deltas, DS9Layout's layout-table.txt, gconv-modules, build.txt (the commit, checked against
the data folder's), SoftDrv-source.zip (SoftDrv's license requires its source with every copy). No game content: the data folder
comes from the player's install (scripts/android-data.sh). The launcher icon is made from the player's DS9.exe (src/ds9-res, ignored).
The fixed libraries (patched glibc, the shim, the GPU executor) come from scripts/android-libs.sh, which runs first.

  android_payload.py [--sysroot DIR]      (default build/sysroot-arm64)
  android_payload.py --abi x86_64         (ChromeOS on Intel/AMD, the x86_64 emulator: 469e's linux-amd64 engine with the same patches,
                                           DS9Layout.so from SYSROOT=build/sysroot-release-linux-amd64 OUT_DIR=build/native/ds9-x86_64
                                           scripts/build-layout.sh, the amd64 NabGpuDrv and SoftDrv; build/sysroot-x86_64,
                                           jniLibs/x86_64, assets/ds9-payload-x86_64.txt, assets/oudelta-x86_64. Run ANDROID_ABI=x86_64 scripts/android-libs.sh
                                           first. Only the libraries and their manifest: the shared assets come from the arm64 run.)
"""
import argparse, os, re, shutil, subprocess, sys

GAME_FOLDER = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
root = os.path.dirname(os.path.dirname(GAME_FOLDER)) if os.path.isfile(os.path.join(GAME_FOLDER, "..", "..", "tools", "uepkg.py")) else GAME_FOLDER
SKIP = {"udemo.so", "OpenGLDrv.so", "XOpenGLDrv.so", "VulkanDrv.so"}      # not unpacked on the device (EngineSetup.java names the same)
# glibc's charset converters the app carries: those the app has always shipped (the ones in the sysroot it was first built from),
# Western single-byte sets and the Unicode encodings; the rest of a full glibc is left out
GCONV = ["ANSI_X3.110.so", "CP1252.so", "ISO8859-1.so", "ISO8859-15.so", "UNICODE.so", "UTF-16.so", "UTF-32.so", "UTF-7.so"]      # the app draws through NabGpuDrv or SoftDrv
# Editor.so stays: seven maps (M01_KiraL1A, M01_KiraL1B, M01_KiraL2, CM06_SW_Capture, M05_SiskoL2, M05_WorfL2, M11_WorfL1) use
# textures of the Editor package, and loading Editor.u needs its native classes (TransBuffer): without it those maps do not load.
OWN = {"libc.so.6", "libm.so.6", "ld-linux-aarch64.so.1", "ld-linux-x86-64.so.2"}          # supplied patched, by android-libs.sh
ABIS = {  # abi: (469e patch folder, its System folder, build platform, DS9Layout folder, multiarch triple, executable suffix, file(1) word, manifest)
    "arm64-v8a": ("patch-linux-arm64", "SystemARM64", "linux-arm64", "ds9-arm64", "aarch64-linux-gnu", "arm64", "aarch64", "ds9-payload.txt"),
    "x86_64": ("patch-linux-amd64", "System64", "linux-amd64", "ds9-x86_64", "x86_64-linux-gnu", "amd64", "x86-64", "ds9-payload-x86_64.txt")}
GAME_DIR = os.environ.get("DS9_GAME_DIR", os.path.expanduser("~/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen"))


def needed(p):
    return re.findall(r"NEEDED.*\[(.+)\]", subprocess.run(["readelf", "-d", p], capture_output=True, text=True).stdout)


def stage_engine(stage, abi="arm64-v8a"):
    """469e's engine for the ABI with the port's changes -> stage (rebuilt every time: the patches keep .orig copies). It is what
    the device ends up with; nothing of it is packaged. Returns DS9Layout's table, our modules and the changed files."""
    patch, sysdir, plat, lay, _, _, word, _ = ABIS[abi]
    src = os.path.join(root, "third_party/oldunreal-469e", patch, sysdir)
    if not os.path.isdir(src): sys.exit(f"no {src} (scripts/fetch-deps.sh --skip-windows --skip-227k --ds9-android)")
    shutil.rmtree(stage, ignore_errors=True); shutil.copytree(src, stage, symlinks=True)
    run = lambda *a: subprocess.run([sys.executable, "-I", *a], check=True, capture_output=True, text=True).stdout.strip().splitlines()[-1:]
    print("Engine.so:", *run(os.path.join(root, "tools/patch_engine.py"), os.path.join(stage, "Engine.so")))
    for m in ("Fire.so", "Engine.so"): print(f"{m}:", *run(os.path.join(root, "tools/patch_size_asserts.py"), os.path.join(stage, m)))
    print(subprocess.run([sys.executable, "-I", os.path.join(root, "tools/patch_truncation.py"), os.path.join(stage, "Engine.so")],
                                       check=True, capture_output=True, text=True).stdout.splitlines()[0])      # the original's float-to-int truncation
    for f in os.listdir(stage):
        if f.endswith(".orig"): os.remove(os.path.join(stage, f))
    changed = sorted(f for f in os.listdir(stage) if os.path.isfile(os.path.join(src, f)) and not os.path.islink(os.path.join(stage, f))
                     and open(os.path.join(src, f), "rb").read() != open(os.path.join(stage, f), "rb").read())
    added = {"DS9Layout.so": f"build/native/{lay}/DS9Layout.so", "NabGpuDrv.so": f"build/nabgpudrv/469/{plat}/NabGpuDrv.so",
             "SoftDrv.so": f"build/native/{plat}/SoftDrv.so",
             "AXOpenGLDrv.so": f"build/axopengl/469/{plat}/AXOpenGLDrv.so"}      # the GPU renderer with per-pixel lighting (docs/RENDERERS.md; scripts/build-axopengl.sh 469 <platform>)
    for name, rel in added.items():
        p = os.path.join(root, rel)
        if not os.path.exists(p): sys.exit(f"missing {rel} (see this script's help for how it is built)")
        out = subprocess.run(["file", "-b", p], capture_output=True, text=True).stdout
        if word not in out: sys.exit(f"{rel} is not an {abi} library: {out.strip()}")
        shutil.copy2(p, os.path.join(stage, name))
    return os.path.join(root, f"build/native/{lay}/layout-table.txt"), {n: os.path.join(stage, n) for n in added}, {f: os.path.join(src, f) for f in changed}


def stage_deltas(out, stage, changed):
    """The port's changes to OldUnreal's files as byte deltas (packaging/setup/ou_delta.py), written as text for OuDelta.java."""
    sys.path.insert(0, os.path.join(root, "packaging/setup")); import ou_delta
    shutil.rmtree(out, ignore_errors=True); os.makedirs(out)
    for f, orig in sorted(changed.items()):
        if f in SKIP: sys.exit(f"{f} is changed but not unpacked on the device (SKIP)")
        d = ou_delta.make(open(orig, "rb").read(), open(os.path.join(stage, f), "rb").read())
        lines = [f"old {d['old_sha256']} {d['old_size']}", f"new {d['new_sha256']} {d['new_size']}"] + [f"h {o} {a} {b}" for o, a, b in d["hunks"]]
        if d["append"]: lines.append("a " + d["append"])
        ours = sum(len(b) // 2 for _, _, b in d["hunks"]) + len(d["append"]) // 2
        if ours > 1048576: sys.exit(f"the delta of {f} holds {ours} bytes (moved code?)")
        open(os.path.join(out, f + ".oudelta"), "w").write("\n".join(lines) + "\n")
        print(f"delta: {f}, {len(d['hunks'])} runs, {ours} bytes")


def softdrv_source(out):
    """SoftDrv's complete source and license as a zip (its license requires them with every copy of SoftDrv.so)."""
    import tempfile, zipfile
    with tempfile.TemporaryDirectory() as tmp:
        tree = os.path.join(tmp, "Unreal-SoftDrv")
        subprocess.run([os.path.join(root, "scripts/softdrv-source.sh"), tree], check=True, capture_output=True)
        with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED) as z:
            for d, _, files in sorted(os.walk(tree)):
                for f in sorted(files): z.write(os.path.join(d, f), os.path.relpath(os.path.join(d, f), tmp))
    print(f"assets: SoftDrv-source.zip ({os.path.getsize(out) // 1024} KB)")


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sr_default = os.path.join(root, "build/sysroot-arm64")
    if not os.path.isdir(sr_default): sr_default = os.path.join(root, "build/sysroot-arm64")
    ap.add_argument("--sysroot"); ap.add_argument("--abi", default="arm64-v8a", choices=sorted(ABIS))
    a = ap.parse_args(); _, _, _, _, tri, sfx, _, manifest_name = ABIS[a.abi]
    a.sysroot = a.sysroot or (sr_default if a.abi == "arm64-v8a" else os.path.join(root, "build/sysroot-x86_64"))
    app = os.path.join(GAME_FOLDER, "android/app/src/main"); jni = os.path.join(app, "jniLibs", a.abi); assets = os.path.join(app, "assets")
    if not os.path.exists(os.path.join(jni, "libld_so.so")): sys.exit(f"run ANDROID_ABI={a.abi} scripts/android-libs.sh first")
    os.makedirs(assets, exist_ok=True)
    for f in os.listdir(jni):                                              # keep the fixed libraries, replace an earlier engine payload
        if re.match(r"lib(ds9|dep|gconv)\d+\.so$", f): os.remove(os.path.join(jni, f))
    engine = os.path.join(root, "build/ds9/android-engine" + ("" if a.abi == "arm64-v8a" else "-" + a.abi)); table, mods, changed = stage_engine(engine, a.abi)
    stage_deltas(os.path.join(assets, "oudelta-" + a.abi), engine, changed)
    sr = a.sysroot; dirs = [engine, f"{sr}/lib/{tri}", f"{sr}/usr/lib/{tri}", f"{sr}/usr/lib/{tri}/pulseaudio"]
    find = lambda n: next((os.path.realpath(os.path.join(d, n)) for d in dirs if os.path.exists(os.path.join(d, n))), None)
    # OldUnreal's engine: only read, to find the sysroot libraries it needs. None of its files is staged.
    theirs = sorted(f for f in os.listdir(engine) if f.endswith(".so") and f not in SKIP and f not in mods) + [f"ut-bin-{sfx}"]
    manifest = []; n = 0; eng = os.path.realpath(engine) + os.sep
    def put(kind, src, real, prefix):
        nonlocal n; n += 1; name = f"lib{prefix}{n}.so"
        shutil.copy2(src, os.path.join(jni, name)); os.chmod(os.path.join(jni, name), 0o755); manifest.append(f"{kind} {name} {real}")
    for f, p in sorted(mods.items()): put("mod", p, f, "ds9")
    seen = {}; todo = [os.path.join(engine, f) for f in theirs] + list(mods.values())
    while todo:
        p = todo.pop()
        for d in needed(p):
            if d in seen or d in OWN or d in mods or d in theirs: continue
            src = find(d)
            if not src: print("MISSING dependency", d, "of", os.path.basename(p), file=sys.stderr); continue
            seen[d] = src; todo.append(src)
    ours = {d: src for d, src in seen.items() if not src.startswith(eng)}     # (the ones in the engine's folder arrive with the download)
    for d, src in sorted(ours.items()): put("lib", src, d, "dep")
    gdir = f"{sr}/usr/lib/{tri}/gconv"
    for f in GCONV:                                                    # a fixed set: a full glibc has about 270 (18 MB more)
        if os.path.exists(os.path.join(gdir, f)): put("gconv", os.path.join(gdir, f), f, "gconv")
        else: print("MISSING gconv module", f, file=sys.stderr)
    for packaged, real in (("libc_so_6.so", "libc.so.6"), ("libm_so_6.so", "libm.so.6")): manifest.append(f"lib {packaged} {real}")
    open(os.path.join(assets, manifest_name), "w").write("\n".join(manifest) + "\n")
    if a.abi != "arm64-v8a":                                              # the shared assets are the arm64 run's
        tot = sum(os.path.getsize(os.path.join(jni, f)) for f in os.listdir(jni))
        print(f"{len(manifest)} files in {manifest_name}, {len(mods)} modules + {len(ours)} libraries; jniLibs/{a.abi} {tot / 1048576:.1f} MB")
        return
    # assets
    shutil.copy2(os.path.join(gdir, "gconv-modules"), os.path.join(assets, "gconv-modules"))
    for d in ("engine", "fonts"): shutil.rmtree(os.path.join(assets, d), ignore_errors=True)      # (fonts: an earlier payload carried 469e's)
    os.makedirs(os.path.join(assets, "engine"))
    shutil.copy2(table, os.path.join(assets, "engine", "layout-table.txt"))
    # the downloads the app makes at its first start: the manifest's lines for both CPUs, pinned in the APK
    pin = [l for l in open(os.path.join(root, "packaging/setup/oldunreal.manifest")) if l.split()[:1] in (["469e-linux-arm64"], ["469e-linux-amd64"])]
    if len(pin) != 2: sys.exit("packaging/setup/oldunreal.manifest: no 469e-linux-arm64 and 469e-linux-amd64 lines")
    open(os.path.join(assets, "oldunreal.txt"), "w").write("".join(pin))
    commit = subprocess.run(["git", "-C", root, "rev-parse", "--short", "HEAD"], capture_output=True, text=True).stdout.strip() or "unknown"
    dirty = subprocess.run(["git", "-C", root, "status", "--porcelain", "--", "src"], capture_output=True, text=True).stdout.strip()
    open(os.path.join(assets, "build.txt"), "w").write(f"commit {commit}\n" + ("note: built with uncommitted changes in src\n" if dirty else ""))
    softdrv_source(os.path.join(assets, "SoftDrv-source.zip"))
    exe = os.path.join(GAME_DIR, "system/DS9.exe")                       # the launcher icon from the player's DS9.exe (never committed)
    if os.path.exists(exe):
        icon = os.path.join(root, "tools/android_icon.py")
        if not os.path.exists(icon): icon = os.path.join(GAME_FOLDER, "tools/android_icon.py")
        subprocess.run([sys.executable, "-I", icon, "--exe", exe, "--out", os.path.join(GAME_FOLDER, "android/app/src/ds9-res")], check=True)
    else: print("no DS9.exe at", exe, "(DS9_GAME_DIR): the APK gets no launcher icon", file=sys.stderr)
    tot = sum(os.path.getsize(os.path.join(jni, f)) for f in os.listdir(jni))
    print(f"{len(manifest)} files in the manifest, {len(mods)} modules + {len(ours)} libraries; jniLibs {tot / 1048576:.1f} MB; commit {commit}")


if __name__ == "__main__":
    main()
