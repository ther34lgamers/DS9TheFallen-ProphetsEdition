#!/usr/bin/env python3
"""Make the game's part of DS9 The Fallen on Windows, from the player's own install (the Windows twin of `linux-package.sh --data --build`,
which builds on 469e's Linux UCC; this one runs 469e's Windows UCC.exe with the layout library, so it needs no other PC).

  ds9_windows_data.py --game <the DS9 The Fallen install> --root <the package folder: System\\ holds 469e and our files> [--kit <Kit>]
                      [--ffmpeg <folder>] [--force] [--keep-work] [--work <folder>]

Run by "DS9 The Fallen.exe" with the Kit's own Python (Kit\\python); the Kit has the tools (Kit\\tools), the script sources
(Kit\\src\\scripts), 469e's own packages (Kit\\469e: put there by tools\\ou_patch.py), ffmpeg (Kit\\ffmpeg) and, in the 64-bit Kit, NumPy, SciPy
and Pillow. Prints "== <step>" and "PROGRESS <n> <text>" lines (the launcher's window shows them) and writes the details to
System\\DS9Data.log. Makes in <root>: the 19 packages rebuilt for 469e (System), DS9.ini and User.ini (only when missing), the materials
(NabNrm_*.u), SystemLocalized (469e's text with the game's merged in), Maps, Textures, Sounds, Music, mp3, int, Help, CustomMusic, Save and
System\\DS9Data.txt. Does nothing when DS9Data.txt says this version made it from this install already (--force: makes it again).

The steps are those of scripts/build-scripts.sh (twice: the base packages, then the game's), scripts/convert-sounds.sh,
scripts/install-localization.sh, scripts/materials.sh and linux-package.sh; what differs: UCC is DS9UCC.exe (469e's UCC.exe importing
DS9Layout.dll, with Editor.dll's compiler patched: the Kit's .oudelta files), there is no home folder to keep apart (each stage's sandbox
is made anew from the template), and a second sandbox holds the game's own packages for the asset commandlet.
"""
import argparse, os, re, shutil, subprocess, sys, tempfile, time

PKG_BASE = "Core Engine Fire IpDrv UWindow UBrowser UMenu".split()
PKG_GAME = "Shared PLYR EXPLO DS9 LOCKNKEY ARD BAJ CARD FED JER SR3 PAWNAI".split()
SHIPPED = PKG_BASE[:2] + ["Editor"] + PKG_BASE[2:]            # 469e's own packages the build loads or replaces
LOG = None
T0 = time.time()


def say(text):
    print(text, flush=True)
    if LOG: LOG.write(text + "\n"); LOG.flush()


def step(text): say("== " + text)


def progress(n, text): say(f"PROGRESS {n} {text}")


def fail(text):
    say("ERROR: " + text)
    sys.exit(1)


def find_ci(folder, name):
    try:
        for f in os.listdir(folder):
            if f.lower() == name.lower(): return os.path.join(folder, f)
    except OSError:
        pass
    return None


def run(cmd, cwd=None, env=None, timeout=None, stdin=None, quiet=False, check=False):
    """A program's output goes to the log (the first lines of a failure also to the window)."""
    try:
        r = subprocess.run(cmd, cwd=cwd, env=env, timeout=timeout, input=stdin, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        out, code = r.stdout.decode("utf-8", "replace"), r.returncode
    except subprocess.TimeoutExpired as e:
        out, code = (e.stdout or b"").decode("utf-8", "replace") + "\n(timed out)", -9
    if LOG: LOG.write(f"$ {' '.join(map(str, cmd))}\n{out}\n(exit {code})\n"); LOG.flush()
    if check and code != 0: fail(f"{os.path.basename(str(cmd[2] if cmd[1] == '-I' else cmd[0]))} failed (exit {code}): {out.strip().splitlines()[-1] if out.strip() else ''}")
    return code, out


def rmtree(p):
    if os.path.islink(p) or (os.name == "nt" and os.path.isdir(p) and os.path.realpath(p) != os.path.abspath(p)):
        try: os.rmdir(p); return
        except OSError: pass
    shutil.rmtree(p, ignore_errors=True)
    if os.path.exists(p):                       # (a read-only file)
        for r, ds, fs in os.walk(p):
            for f in fs:
                try: os.chmod(os.path.join(r, f), 0o666)
                except OSError: pass
        shutil.rmtree(p, ignore_errors=True)


def copy(src, dst):
    os.makedirs(os.path.dirname(dst) or ".", exist_ok=True)
    if os.path.exists(dst): os.chmod(dst, 0o666)
    shutil.copyfile(src, dst)


def copytree(src, dst):
    rmtree(dst)
    shutil.copytree(src, dst)


def link_dir(src, dst):
    """dst is src as far as UCC is concerned: a junction (no rights needed), else a copy."""
    rmtree(dst)
    if os.name == "nt":
        r = subprocess.run(["cmd", "/c", "mklink", "/J", dst, src], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        if r.returncode == 0 and os.path.isdir(dst): return
    else:
        try: os.symlink(src, dst); return
        except OSError: pass
    shutil.copytree(src, dst)


class Ctx:
    pass


def main():
    global LOG
    ap = argparse.ArgumentParser()
    ap.add_argument("--game", required=True); ap.add_argument("--root", required=True); ap.add_argument("--kit")
    ap.add_argument("--ffmpeg", help="the folder with ffmpeg.exe (default <Kit>\\ffmpeg; under RecompLauncher the Kit's copy with the tools is in the data folder)")
    ap.add_argument("--force", action="store_true"); ap.add_argument("--keep-work", action="store_true"); ap.add_argument("--work")
    a = ap.parse_args()
    c = Ctx()
    c.root = os.path.abspath(a.root); c.kit = os.path.abspath(a.kit or os.path.join(c.root, "Kit")); c.tools = os.path.join(c.kit, "tools")
    c.game = os.path.abspath(a.game); c.sys = os.path.join(c.root, "System"); c.py = sys.executable
    c.gsys = find_ci(c.game, "system"); c.gdir = lambda n: find_ci(c.game, n)
    if not (c.gsys and os.path.isfile(os.path.join(c.gsys, "Default.ini")) and c.gdir("maps")):
        fail(f"{c.game} is not a DS9 The Fallen install (it needs system\\Default.ini and maps).")
    stamp = os.path.join(c.sys, "DS9Data.txt")
    version = ""
    try: version = re.search(r"(?m)^commit (\S+)", open(os.path.join(c.root, "DS9Windows.txt")).read()).group(1)
    except (OSError, AttributeError): pass
    if not a.force and os.path.isfile(stamp) and os.path.isfile(os.path.join(c.sys, "DS9.u")) and os.path.isdir(os.path.join(c.root, "Maps")):
        if f"version {version}\n" in open(stamp, encoding="utf-8", errors="replace").read(): return 0         # made by this version
    os.makedirs(c.sys, exist_ok=True)
    LOG = open(os.path.join(c.sys, "DS9Data.log"), "w", encoding="utf-8")
    env = dict(os.environ, PATH=(a.ffmpeg or os.path.join(c.kit, "ffmpeg")) + os.pathsep + os.environ.get("PATH", ""), PYTHONIOENCODING="utf-8")
    os.environ.update(PATH=env["PATH"])
    c.env = env
    work = a.work or tempfile.mkdtemp(prefix="ds9-")
    c.work = os.path.abspath(work); os.makedirs(c.work, exist_ok=True)
    say(f"DS9 The Fallen: making the game's part from {c.game}")
    say(f"root {c.root}, kit {c.kit}, work {c.work}")
    check_tools(c)
    try:
        template(c)
        build_packages(c)
        finish(c, version)
    finally:
        if not a.keep_work and not a.work: rmtree(c.work)
    say(f"done in {int(time.time() - T0)} s")
    return 0


def check_tools(c):
    for t in ("convert_pkg.py", "ds9_sounds.py", "ds9_ini.py", "exec_assets.py", "fix_fonts.py", "engine_flics.py", "split_int.py", "uepkg_assets.py",
              "defaults_merge.py", "extract_assets.py", "merge_int.py", "ui_bitmaps.py", "gen_materials.py", "ou_delta.py"):
        if not os.path.isfile(os.path.join(c.tools, t)): fail(f"Kit\\tools\\{t} is missing: extract the whole zip and start again.")
    for d in ("src\\scripts", "469e\\System"):
        if not os.path.isdir(os.path.join(c.kit, d.replace("\\", os.sep))): fail(f"Kit\\{d} is missing: delete OldUnreal-port-setup.txt next to the launcher and start again.")
    # ffmpeg: the sounds go through it as WAV to Ogg Vorbis; a sound it cannot convert stays IMA ADPCM, which ends in noise in 469e
    import tempfile
    ok = False
    with tempfile.TemporaryDirectory(prefix="ds9ff-") as td:
        i, o = os.path.join(td, "in.wav"), os.path.join(td, "out.ogg")
        open(i, "wb").write(wav_header(22050, 1, 4410) + bytes(4410))
        try:
            subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", i, "-c:a", "libvorbis", "-f", "ogg", o], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL, env=c.env, timeout=60)
            ok = os.path.isfile(o) and open(o, "rb").read(4) == b"OggS"
        except (OSError, subprocess.SubprocessError):
            pass
    if not ok: fail("ffmpeg (Kit\\ffmpeg) cannot encode Ogg Vorbis: the sounds cannot be converted.")


def wav_header(rate, ch, n):
    import struct
    return b"RIFF" + struct.pack("<I", 36 + n) + b"WAVEfmt " + struct.pack("<IHHIIHH", 16, 1, ch, rate, rate * ch * 2, ch * 2, 16) + b"data" + struct.pack("<I", n)


# ------------------------------------------------------------------ the sandboxes
def template(c):
    """W\\tpl\\System: 469e's engine as the player's folder has it (our patched Engine/Fire/Core, DS9Layout) + the compiler's patches."""
    step("preparing the build")
    t = os.path.join(c.work, "tpl", "System"); rmtree(os.path.join(c.work, "tpl")); os.makedirs(t)
    for f in os.listdir(c.sys):
        low = f.lower()
        if low.endswith(".dll") or low == "ds9layout.txt": copy(os.path.join(c.sys, f), os.path.join(t, f))
    k469 = os.path.join(c.kit, "469e", "System")
    for f in os.listdir(k469): copy(os.path.join(k469, f), os.path.join(t, f))            # the shipped packages and their .int
    # UCC with the layout library imported (it is loaded before any package, as DS9.exe does), the compiler's patch in Editor.dll
    # (the script superclass of a native class: tools/patch_ucc_superclass.py)
    for src, dst, delta in (("UCC.exe", "DS9UCC.exe", "DS9UCC.exe.oudelta"), ("Editor.dll", "Editor.dll", "Editor.dll.oudelta")):
        s = os.path.join(c.sys, src)
        if not os.path.isfile(s): fail(f"System\\{src} is missing (469e was not unpacked).")
        copy(s, os.path.join(t, dst))
        code, out = run([c.py, "-I", os.path.join(c.tools, "ou_delta.py"), "apply", os.path.join(c.tools, delta), os.path.join(t, dst)])
        if code != 0: fail(f"Kit\\tools\\{delta} does not fit System\\{src}: {out.strip().splitlines()[-1] if out.strip() else ''}")
    c.tpl = t
    c.shipped = k469
    sb = os.path.join(c.work, "sb"); os.makedirs(sb, exist_ok=True)       # (--work: the converted textures and sounds of an earlier run are kept)
    c.sb = sb
    copytree(os.path.join(c.kit, "469e", "SystemLocalized"), os.path.join(sb, "SystemLocalized"))
    rmtree(os.path.join(c.work, "ah")); rmtree(os.path.join(sb, "Assets"))


def sandbox_system(c, base):
    """a fresh <base>\\System from the template"""
    d = os.path.join(base, "System"); rmtree(d); os.makedirs(d)
    for f in os.listdir(c.tpl): shutil.copyfile(os.path.join(c.tpl, f), os.path.join(d, f))
    return d


def ucc(c, base, args, timeout, stdin=None):
    return run([os.path.join(base, "System", "DS9UCC.exe")] + args, cwd=os.path.join(base, "System"), env=c.env, timeout=timeout, stdin=stdin)


# ------------------------------------------------------------------ build-scripts.sh
def srcdir(c, p, prebuilt=()):
    if p in prebuilt: return None
    for r in (c.src, c.orig):
        d = os.path.join(r, p, "Classes")
        if os.path.isdir(d): return d
    return None


def build_packages(c):
    c.src = os.path.join(c.kit, "src", "scripts", "ds9-on-469e"); c.orig = os.path.join(c.kit, "src", "scripts", "original")
    c.over = os.path.join(c.kit, "src", "scripts", "ds9-overrides")
    c.base_built = os.path.join(c.work, "base-built"); rmtree(c.base_built); os.makedirs(c.base_built)
    c.snd = os.path.join(c.sb, "Sounds"); c.tex = os.path.join(c.sb, "Textures")
    c.assets = os.path.join(c.sb, "Assets")             # (the compiler finds ..\Assets\<Pkg>.u from System: the #exec lines name it so)
    step("building the game's script packages (1 of 2)")
    build_scripts(c, PKG_BASE, keep=[])
    step("building the game's script packages (2 of 2)")
    build_scripts(c, PKG_BASE + PKG_GAME, keep=PKG_BASE)
    built = os.path.join(c.sb, "System")
    missing = [p for p in PKG_BASE + ["EngineFli"] + PKG_GAME if not os.path.isfile(os.path.join(built, p + ".u"))]
    if missing: fail(f"the build did not make: {' '.join(missing)} (see System\\DS9Data.log)")
    c.built = built


def convert_textures(c):
    marker = os.path.join(c.tex, ".converted")
    if os.path.isfile(marker): return
    tdir = c.gdir("textures")
    if not tdir: return
    rmtree(c.tex); os.makedirs(c.tex)
    files = sorted(f for f in os.listdir(tdir) if f.lower().endswith(".utx"))
    for i, f in enumerate(files):
        progress(100 * i // max(1, len(files)), f"textures {i + 1} of {len(files)}")
        run([c.py, "-I", os.path.join(c.tools, "convert_pkg.py"), os.path.join(tdir, f), os.path.join(c.tex, f)], check=True)
    open(marker, "w").close()


def convert_sounds(c):
    sdir = c.gdir("sounds")
    if not sdir or not any(f.lower().endswith(".uax") for f in os.listdir(sdir)): fail(f"no sound packages in {c.game}\\sounds")
    if os.path.isfile(os.path.join(c.snd, ".converted")): return
    rmtree(c.snd); os.makedirs(c.snd)
    files = sorted(f for f in os.listdir(sdir) if f.lower().endswith(".uax"))
    env = dict(c.env, DS9_FFMPEG_WAV="1")
    for i, f in enumerate(files):
        progress(100 * i // max(1, len(files)), f"sounds {i + 1} of {len(files)}: {f}")
        d = os.path.join(c.snd, f)
        code, out = run([c.py, "-I", os.path.join(c.tools, "convert_pkg.py"), os.path.join(sdir, f), d + ".tmp"], env=env)
        if code != 0: say(f"not converted: {f}");
        else: os.replace(d + ".tmp", d)
        if os.path.exists(d + ".tmp"): os.remove(d + ".tmp")
    open(os.path.join(c.snd, ".converted"), "w").close()


def build_scripts(c, pkgs, keep):
    sb = c.sb; prebuilt = ()
    kept = os.path.join(c.work, "kept"); rmtree(kept); os.makedirs(kept)
    cur = os.path.join(sb, "System")
    for p in keep:
        f = os.path.join(cur, p + ".u")
        if not os.path.isfile(f): fail(f"{p} has not been built")
        shutil.copyfile(f, os.path.join(kept, p + ".u"))
    if os.path.isfile(os.path.join(cur, "EngineFli.u")) and "Engine" in keep: shutil.copyfile(os.path.join(cur, "EngineFli.u"), os.path.join(kept, "EngineFli.u"))
    sandbox_system(c, sb)
    cur = os.path.join(sb, "System")
    sysdir = cur
    # sources per package: the merged tree when it has the package, else the game's own exported sources (+ the files changed for 469e)
    for p in pkgs:
        if p in keep: continue
        rmtree(os.path.join(sb, p)); os.makedirs(os.path.join(sb, p))
        d = srcdir(c, p, prebuilt)
        if d:
            shutil.copytree(d, os.path.join(sb, p, "Classes"))
            if d.startswith(c.orig):
                say(f"note: {p} from the game's own sources")
                o = os.path.join(c.over, p, "Classes")
                if os.path.isdir(o):
                    for f in os.listdir(o):
                        if f.endswith(".uc"): shutil.copyfile(os.path.join(o, f), os.path.join(sb, p, "Classes", f))
        else:
            os.makedirs(os.path.join(sb, p, "Classes")); say(f"note: {p} is loaded as a prebuilt dependency")
    canvas = os.path.join(sb, "Engine", "Classes", "Canvas.uc")
    if os.path.isfile(canvas) and "Engine" not in keep:
        t = open(canvas, encoding="latin-1", newline="").read()
        t = re.sub(r"(?m)^(var) const (int +UglyFontScaling)", r"\1 \2", t)
        open(canvas, "w", encoding="latin-1", newline="").write(t)
    # the exported script text has no defaultproperties: decoded from the game's packages (tools/defaults_merge.py)
    dpk = [p for p in pkgs if p not in keep and (d := srcdir(c, p, prebuilt)) and d.startswith(c.orig)]
    if dpk:
        env = dict(c.env, NAB_SYS=c.gsys, UT_SYS="/nonexistent", U469_SYS="/nonexistent")
        code, out = run([c.py, "-I", os.path.join(c.tools, "defaults_merge.py"), "apply", sb] + dpk, env=env)
        for l in out.splitlines():
            if l.startswith("TOTAL"): say("class defaults from the game packages: " + l)
    convert_textures(c)
    ucc(c, sb, ["help"], 60)                                    # creates the ini files
    convert_sounds(c)
    # asset files the #exec import lines need: first from the shipped 469e packages ...
    ext = [p for p in pkgs if p in ("Engine", "UWindow", "UBrowser")]
    if ext:
        # (the shipped copies are in the sandbox's System already: the template holds them)
        code, out = run([c.py, "-I", os.path.join(c.tools, "extract_assets.py"), "--tree", sb, "--ucc", "System/DS9UCC.exe", "--profile", ".", "--pkgs"] + ext, env=c.env)
        say("\n".join(l for l in out.splitlines() if not l.startswith("UNRESOLVED")))
    ui = [p for p in pkgs if p in ("UWindow", "UBrowser")]
    if ui: run([c.py, "-I", os.path.join(c.tools, "ui_bitmaps.py"), sb, c.gsys] + ui, env=c.env)
    # ... then the ones only the game's own compiled Engine.u holds (textures and sounds; fonts and C3D meshes are reported). Packages built
    # from the game's own sources that are not UI packages take their assets whole from an asset package the engine writes from the
    # game's package (`ucc Engine.DS9Assets`), in a second sandbox holding the merged base as last built and the game's packages
    whole = [p for p in pkgs if p not in keep and (d := srcdir(c, p, prebuilt)) and d.startswith(c.orig) and p not in ("UWindow", "UBrowser", "UMenu")]
    for ap in pkgs:
        if ap in keep: continue
        gpk = find_ci(c.gsys, ap + ".u")
        if not (srcdir(c, ap, prebuilt) and gpk): continue
        if ap in ("Core", "Fire", "IpDrv"): continue
        if ap in whole and assets_of(c, ap, kept, gpk):
            code, out = run([c.py, "-I", os.path.join(c.tools, "exec_assets.py"), os.path.join(sb, ap), gpk, "--sounds", c.snd, "--textures", c.tex,
                             "--assets", f"..\\Assets\\{ap}.u"], env=c.env)
            say(f"{ap}: {out.strip().splitlines()[-1] if out.strip() else ''}"); continue
        code, out = run([c.py, "-I", os.path.join(c.tools, "uepkg_assets.py"), "export", gpk, os.path.join(sb, ap, "DS9Assets")], env=c.env)
        say(f"{ap}: {out.strip().splitlines()[-1] if out.strip() else ''}")
        run([c.py, "-I", os.path.join(c.tools, "exec_assets.py"), os.path.join(sb, ap), gpk, "--sounds", c.snd, "--textures", c.tex], env=c.env)
    # the game's sound and texture packages so Sound'Pkg.Group.Name' references resolve: <sandbox>\Sounds and \Textures (there already)
    for p in pkgs:                                              # (the shipped copies went in with the template; only after the export above needed them)
        f = os.path.join(sysdir, p + ".u")
        if os.path.isfile(f): os.remove(f)
    for f in os.listdir(kept): shutil.copyfile(os.path.join(kept, f), os.path.join(sysdir, f))
    ini = os.path.join(sysdir, "UnrealTournament.ini")
    t = open(ini, encoding="latin-1").read().split("\n"); out = []; done = False
    for l in t:
        if l.startswith("EditPackages="):
            if not done: out += [f"EditPackages={k}" for k in pkgs]; done = True
            continue
        out.append(l.rstrip("\r"))
    open(ini, "w", encoding="latin-1", newline="").write("\r\n".join(out))
    # the game's compiled packages as prebuilt dependencies (copies with the header version set to 68), for a package without sources
    for p in pkgs:
        if srcdir(c, p, prebuilt): continue
        f = find_ci(c.gsys, p + ".u")
        if not f: continue
        d = os.path.join(sysdir, p + ".u"); shutil.copyfile(f, d)
        with open(d, "r+b") as fh: fh.seek(4); fh.write(b"\x44\x00")
    allf = [] if keep else ["-all"]
    code, out = ucc(c, sb, ["make"] + allf, 900, stdin=b"Y\r\n" * 400)
    open(os.path.join(c.work, "make.log"), "w", encoding="utf-8").write(out)
    # fonts: the game's character tables written into the compiled packages; Engine's FLIC textures
    for q in ("UWindow", "UBrowser", "UMenu"):
        f = os.path.join(sysdir, q + ".u")
        if q in keep or q not in pkgs or not os.path.isfile(f): continue
        gq = find_ci(c.gsys, q + ".u")
        if gq: code, o = run([c.py, "-I", os.path.join(c.tools, "fix_fonts.py"), f, gq], env=c.env); say(f"{q} " + (o.strip().splitlines() or [""])[-1])
    ef = os.path.join(sysdir, "Engine.u")
    if "Engine" not in keep and "Engine" in pkgs and os.path.isfile(ef):
        ge = find_ci(c.gsys, "Engine.u")
        if ge:
            code, o = run([c.py, "-I", os.path.join(c.tools, "fix_fonts.py"), ef, ge], env=c.env); say("Engine " + (o.strip().splitlines() or [""])[-1])
            run([c.py, "-I", os.path.join(c.tools, "engine_flics.py"), ef, ge, os.path.join(sysdir, "EngineFli.u")], env=c.env)
    for q in PKG_BASE[:2] + ["EngineFli"] + PKG_BASE[2:]:
        f = os.path.join(sysdir, q + ".u")
        if os.path.isfile(f): shutil.copyfile(f, os.path.join(c.base_built, q + ".u"))
    log = out.splitlines()
    say(f"parsed: {sum(1 for l in log if l.startswith('Parsing'))}  compiled: {sum(1 for l in log if l.startswith('Compiling'))}")
    for l in log:
        if re.search(r" Error|Critical|Success", l): say(l[:240])
    say(f"warnings: {sum(1 for l in log if ' Warning, ' in l)}")


def assets_of(c, p, kept, gpk):
    ah = os.path.join(c.work, "ah"); ahs = os.path.join(ah, "System")
    ready = os.path.join(ah, ".ready")
    out = os.path.join(c.assets, p + ".u")
    if os.path.isfile(out): return True
    if not os.path.isfile(ready):
        sandbox_system(c, ah)
        for q in PKG_GAME:
            gq = find_ci(c.gsys, q + ".u")
            if gq: run([c.py, "-I", os.path.join(c.tools, "convert_pkg.py"), gq, os.path.join(ahs, q + ".u")], env=c.env)
        link_dir(c.tex, os.path.join(ah, "Textures")); link_dir(c.snd, os.path.join(ah, "Sounds"))
        shutil.copytree(os.path.join(c.sb, "SystemLocalized"), os.path.join(ah, "SystemLocalized"))
        open(ready, "w").close()
    for q in PKG_BASE:
        s = os.path.join(kept, q + ".u")
        if not os.path.isfile(s): s = os.path.join(c.base_built, q + ".u")
        if os.path.isfile(s): shutil.copyfile(s, os.path.join(ahs, q + ".u"))
    if not os.path.isfile(os.path.join(ahs, "Engine.u")): say("asset packages need the merged base built first"); return False
    os.makedirs(os.path.join(ah, "Assets"), exist_ok=True)
    code, o = ucc(c, ah, ["Engine.DS9Assets", p, f"..\\Assets\\{p}.u"], 600)
    for l in o.splitlines():
        if l.startswith("DS9Assets "): say(l[:200])
    f = os.path.join(ah, "Assets", p + ".u")
    if not os.path.isfile(f): return False
    os.makedirs(c.assets, exist_ok=True); shutil.copyfile(f, out)
    return True


# ------------------------------------------------------------------ the rest of linux-package.sh / windows-package.sh --data
def finish(c, version):
    root, sysd = c.root, c.sys
    for d in ("Maps", "Textures", "Sounds", "Music", "mp3", "int", "Help", "CustomMusic", "Save"): os.makedirs(os.path.join(root, d), exist_ok=True)
    step("packages and settings")
    ic = find_ci(c.gsys, "DS9.exe")                              # the game's own icon in System\DS9.exe (as the Android app's launcher icon)
    if ic and os.path.isfile(os.path.join(sysd, "DS9.exe")) and os.path.isfile(os.path.join(c.tools, "game_icon.py")):
        run([c.py, "-I", os.path.join(c.tools, "game_icon.py"), "pe", ic, os.path.join(sysd, "DS9.exe")], env=c.env)
    for f in os.listdir(c.built):
        if f.lower().endswith(".u") and f.lower() != "editor.u": shutil.copyfile(os.path.join(c.built, f), os.path.join(sysd, f))
    run([c.py, "-I", os.path.join(c.tools, "ds9_ini.py"), os.path.join(c.gsys, "Default.ini"), os.path.join(sysd, "Default.ini"),
         "--client", "WinDrv.WindowsClient", "--render", "XOpenGLDrv.XOpenGLRenderDevice"], env=c.env, check=True)
    shutil.copyfile(os.path.join(c.gsys, "DefUser.ini"), os.path.join(sysd, "DefUser.ini")); os.chmod(os.path.join(sysd, "DefUser.ini"), 0o666)
    old, new = os.path.join(sysd, "DS9User.ini"), os.path.join(sysd, "User.ini")
    if os.path.isfile(old) and not os.path.isfile(new): os.replace(old, new)
    for dst, src in (("DS9.ini", "Default.ini"), ("User.ini", "DefUser.ini")):
        if not os.path.isfile(os.path.join(sysd, dst)): shutil.copyfile(os.path.join(sysd, src), os.path.join(sysd, dst))
    step("text")
    loc = os.path.join(root, "SystemLocalized"); copytree(os.path.join(c.kit, "469e", "SystemLocalized"), loc)
    localization(c, os.path.join(loc, "int"))
    step("maps")
    maps = c.gdir("maps"); conv = os.path.join(c.tools, "convert_pkg.py"); files = sorted(f for f in os.listdir(maps) if f.lower().endswith(".dsm")); n = 0
    for i, f in enumerate(files):
        d = os.path.join(root, "Maps", f)
        progress(100 * i // max(1, len(files)), f"map {i + 1} of {len(files)}: {f}")
        if os.path.isfile(d) and os.path.getmtime(d) > os.path.getmtime(os.path.join(maps, f)) and os.path.getmtime(d) > os.path.getmtime(conv): continue
        code, o = run([c.py, "-I", conv, os.path.join(maps, f), d])
        if code != 0:
            say(f"not converted: {f}")
            if os.path.exists(d): os.remove(d)
        else: n += 1
    for f in os.listdir(os.path.join(root, "Maps")):
        if f.lower().endswith(".dsm") and not find_ci(maps, f): os.remove(os.path.join(root, "Maps", f))
    say(f"Maps: {n} converted, {len(files) - n} kept")
    step("textures, sounds, music")
    for src, dst in ((c.tex, "Textures"), (c.snd, "Sounds")):
        copytree(src, os.path.join(root, dst))
        for m in (".converted",):
            if os.path.isfile(os.path.join(root, dst, m)): os.remove(os.path.join(root, dst, m))
    for g, d in (("music", "Music"), ("mp3", "mp3"), ("int", "int"), ("help", "Help")):
        s = c.gdir(g)
        if s: copytree(s, os.path.join(root, d))
    step("materials")
    materials(c)
    hd = c.gdir("HDTextures")
    if hd and os.path.isfile(os.path.join(hd, "DS9HD.txt")):
        step("larger textures")
        for f in os.listdir(sysd):
            if f.startswith("NabHD_") or f == "DS9HD.txt": os.remove(os.path.join(sysd, f))
        for f in os.listdir(hd):
            if f.startswith("NabHD_") and f.endswith(".u") or f == "DS9HD.txt": shutil.copyfile(os.path.join(hd, f), os.path.join(sysd, f))
        if os.path.isfile(os.path.join(hd, "DS9Materials.txt")):
            for f in os.listdir(sysd):
                if f.startswith("NabNrm_") or f == "DS9Materials.txt": os.remove(os.path.join(sysd, f))
            for f in os.listdir(hd):
                if f.startswith("NabNrm_") and f.endswith(".u") or f == "DS9Materials.txt": shutil.copyfile(os.path.join(hd, f), os.path.join(sysd, f))
    with open(os.path.join(sysd, "DS9Data.txt"), "w", encoding="utf-8") as f:
        f.write(f"version {version}\ninstall {c.game}\nmade {time.strftime('%Y-%m-%dT%H:%MZ', time.gmtime())}\n")


def materials(c):
    sysd = c.sys
    code, o = run([c.py, "-c", "import numpy, scipy.ndimage, PIL.Image"])
    if code != 0:
        say("materials: not made (this Python has no NumPy, SciPy or Pillow); the game plays without them"); return
    tmp = tempfile.mkdtemp(prefix="mat-", dir=c.work)
    code, o = run([c.py, "-I", os.path.join(c.tools, "gen_materials.py"), "generate", "--game", c.game, "--out", tmp], env=c.env)
    if code != 0: say("materials: failed; the game plays without them"); return
    for f in os.listdir(sysd):
        if f.startswith("NabNrm_") or f == "DS9Materials.txt": os.remove(os.path.join(sysd, f))
    for f in os.listdir(tmp):
        if f.startswith("NabNrm_") or f == "DS9Materials.txt": shutil.move(os.path.join(tmp, f), os.path.join(sysd, f))
    say("materials: " + (o.strip().splitlines() or [""])[-1].split(" -> ")[0])


def localization(c, dst):
    """scripts/install-localization.sh"""
    if not os.path.isfile(os.path.join(c.game, "int", "Classes.int")) and not (c.gdir("int") and find_ci(c.gdir("int"), "Classes.int")):
        fail(f"no int\\Classes.int in {c.game} (not a DS9 The Fallen install?)")
    os.makedirs(dst, exist_ok=True)
    run([c.py, "-I", os.path.join(c.tools, "merge_int.py"), c.gsys, dst], env=c.env, check=True)
    split = tempfile.mkdtemp(prefix="split-", dir=c.work)
    run([c.py, "-I", os.path.join(c.tools, "split_int.py"), c.game, os.path.join(c.kit, "src", "scripts"), split], env=c.env, check=True)
    run([c.py, "-I", os.path.join(c.tools, "merge_int.py"), split, dst], env=c.env, check=True)
    p = find_ci(dst, "DS9.int")                                 # the game's name where the engine shows it (the window title)
    if p:
        raw = open(p, "rb").read()
        nl = "\r\n" if b"\r\n" in raw else "\n"; t = raw.decode("latin-1").replace("\r\n", "\n")
        want = {"Start": "DS9: The Fallen (Starting)", "Exit": "DS9: The Fallen (Exiting)", "Run": "DS9: The Fallen", "Product": "DS9: The Fallen"}
        m = re.search(r"(?mi)^\[General\]\n((?:(?!\[).*\n?)*)", t)
        if m:
            body = m.group(1)
            for k, v in want.items():
                body, n = re.subn(rf"(?mi)^{k}=.*$", lambda _m, k=k, v=v: f'{k}="{v}"', body)
                if not n: body = f'{k}="{v}"\n' + body
            t = t[:m.start(1)] + body + t[m.end(1):]
        else:
            t = "[General]\n" + "".join(f'{k}="{v}"\n' for k, v in want.items()) + t
        open(p, "wb").write(t.replace("\n", nl).encode("latin-1"))


if __name__ == "__main__":
    try:
        sys.exit(main())
    except SystemExit:
        raise
    except Exception as e:
        import traceback
        if LOG: LOG.write(traceback.format_exc())
        say(f"ERROR: {type(e).__name__}: {e}")
        sys.exit(1)
