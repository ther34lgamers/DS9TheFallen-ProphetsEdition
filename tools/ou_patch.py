#!/usr/bin/env python3
"""What DS9 The Fallen's desktop release changes of OldUnreal's 469e files, run on the player's PC after the download is unpacked and the
release's own files are laid over it (the release holds none of OldUnreal's files). The changes it ships are deltas (packaging/setup/
ou_delta.py), made at build time from the pinned OldUnreal files by the tools named below.

  ou_patch.py linux <package folder>      the folder 469e's Linux patch was unpacked into, our files over it
  ou_patch.py windows <engine folder> <the player's DS9 install or ->      Windows: the folder 469e's System was unpacked into

linux:
 - Kit/third_party/oldunreal-469e/patch-linux-amd64: the engine, the packages and the text the Kit's builds of the game's script packages
   use (hard links to the files in the package; Fire.so and Editor.so get the deltas of tools/patch_size_asserts.py and
   tools/patch_ucc_superclass.py, so the player's PC needs no objdump)
 - System64/Engine.so and Fire.so get the deltas of tools/patch_engine.py, patch_size_asserts.py and DS9's patch_truncation.py
 - what the game does not use goes: 469e's settings templates, the ut-bin/ucc-bin links, UT's own packages (Editor.u stays), its text
   (the Kit's copy of it is what the game's part is made from)
windows:
 - Engine.dll, Fire.dll and Core.dll get their deltas (the same tools); UnrealTournament.exe becomes DS9.exe, which also loads the
   game's DS9Layout.dll (tools/pe_add_import.py), with the game's icon when the install's DS9.exe is given (tools/game_icon.py)
Prints "== text" lines for the setup window. Idempotent.
"""
import os, shutil, subprocess, sys

HERE = os.path.dirname(os.path.abspath(__file__))


def delta(name, target):
    r = subprocess.run([sys.executable, "-I", os.path.join(HERE, "ou_delta.py"), "apply", os.path.join(HERE, name + ".oudelta"), target],
                       capture_output=True, text=True)
    if r.returncode: sys.exit(r.stderr.strip() or ("the delta %s failed" % name))


def linux(pkg):
    kp = os.path.join(pkg, "Kit", "third_party", "oldunreal-469e", "patch-linux-amd64")
    b, s, loc = os.path.join(pkg, "System64"), os.path.join(pkg, "System"), os.path.join(pkg, "SystemLocalized")
    print("== Preparing the Kit's copy of the engine", flush=True)
    for d in (os.path.join(kp, "System"), os.path.join(kp, "System64")): os.makedirs(d, exist_ok=True)
    def link(a, z):
        try: os.link(a, z)
        except OSError: shutil.copy2(a, z)
    for n in sorted(os.listdir(b)):
        a = os.path.join(b, n)
        if os.path.islink(a) or n in ("DS9Layout.so", "XOpenGLDrv.so", "XOpenGLDrvEX.so"): continue      # (ours, laid over 469e's: not the Kit's)
        z = os.path.join(kp, "System64", n)
        if os.path.isdir(a): shutil.copytree(a, z, copy_function=link, dirs_exist_ok=True)
        else: link(a, z)
    for n in ("Core", "Engine", "Editor", "Fire", "IpDrv", "UWindow", "UBrowser", "UMenu"):
        if os.path.isfile(os.path.join(s, n + ".u")): link(os.path.join(s, n + ".u"), os.path.join(kp, "System", n + ".u"))
    for n in os.listdir(s):
        if n.lower().endswith(".int"): link(os.path.join(s, n), os.path.join(kp, "System", n))
    shutil.copytree(loc, os.path.join(kp, "SystemLocalized"), copy_function=link, dirs_exist_ok=True, symlinks=False)
    print("== Changing the engine files the port needs changed", flush=True)
    delta("Fire.so", os.path.join(kp, "System64", "Fire.so")); delta("Editor.so", os.path.join(kp, "System64", "Editor.so"))
    delta("Engine.so", os.path.join(b, "Engine.so")); delta("Fire.so", os.path.join(b, "Fire.so"))
    print("== Removing what the game does not use", flush=True)
    for d, dirs, files in os.walk(pkg):
        if os.path.abspath(d).startswith(os.path.join(os.path.abspath(pkg), "Kit")): dirs[:] = []; continue
        for n in files + dirs:
            p = os.path.join(d, n)
            if os.path.islink(p): os.remove(p)
    for n in os.listdir(b):
        if n.lower().endswith(".ini"): os.remove(os.path.join(b, n))
    ours = {"Editor.u", "DS9Layout.txt"}
    for n in os.listdir(s):
        p = os.path.join(s, n)
        if os.path.isfile(p) and n not in ours and not n.startswith("XOpenGLDrvEX"): os.remove(p)       # (UT's packages, text and settings)
    shutil.rmtree(loc, ignore_errors=True)
    for n in os.listdir(b):
        if "-bin-" in n: os.chmod(os.path.join(b, n), 0o755)
    for n in os.listdir(os.path.join(kp, "System64")):
        if "-bin-" in n: os.chmod(os.path.join(kp, "System64", n), 0o755)


def windows(eng, install):
    # 469e's own packages the game's part is built with, and its text, kept in Kit\469e: the build (tools\ds9_windows_data.py) replaces
    # them in System with the game's rebuilt ones, and needs 469e's again for every later build
    root = os.path.dirname(os.path.abspath(eng)); k = os.path.join(root, "Kit", "469e")
    if os.path.isdir(os.path.join(root, "Kit")):
        os.makedirs(os.path.join(k, "System"), exist_ok=True)
        for n in "Core Engine Editor Fire IpDrv UWindow UBrowser UMenu".split():
            if os.path.isfile(os.path.join(eng, n + ".u")):
                shutil.copy2(os.path.join(eng, n + ".u"), os.path.join(k, "System", n + ".u"))
                if n != "Editor": os.remove(os.path.join(eng, n + ".u"))      # (the build puts the game's own in System)
        for f in os.listdir(eng):
            if f.lower().endswith(".int"): shutil.copy2(os.path.join(eng, f), os.path.join(k, "System", f))
        for f in ("Default.ini", "DefUser.ini"):       # (UCC makes its settings from them; the game's own replace them in System)
            if os.path.isfile(os.path.join(eng, f)):
                shutil.copy2(os.path.join(eng, f), os.path.join(k, "System", f)); os.remove(os.path.join(eng, f))
        sl = os.path.join(root, "SystemLocalized")
        if os.path.isdir(sl) and not os.path.isdir(os.path.join(k, "SystemLocalized")): shutil.copytree(sl, os.path.join(k, "SystemLocalized"))
    print("== Changing the engine files the port needs changed", flush=True)
    for n, d in (("Engine.dll", "Engine.dll"), ("Fire.dll", "Fire.dll"), ("Core.dll", "Core.dll")): delta(d, os.path.join(eng, n))
    print("== Making DS9.exe", flush=True)
    src = os.path.join(eng, "UnrealTournament.exe"); dst = os.path.join(eng, "DS9.exe")
    if os.path.isfile(src):
        shutil.copy2(src, dst); delta("DS9.exe", dst); os.remove(src)
    ic = ""
    if install != "-" and os.path.isdir(os.path.join(install, "System")):
        ic = next((os.path.join(install, "System", f) for f in os.listdir(os.path.join(install, "System")) if f.lower() == "ds9.exe"), "")
    if ic:
        r = subprocess.run([sys.executable, "-I", os.path.join(HERE, "game_icon.py"), "pe", ic, dst], capture_output=True, text=True)
        if r.returncode: print("the game's icon could not be set: " + r.stderr.strip())


def main():
    a = sys.argv[1:]
    if len(a) == 2 and a[0] == "linux": linux(a[1])
    elif len(a) == 3 and a[0] == "windows": windows(a[1], a[2])
    else: sys.exit(__doc__)


if __name__ == "__main__":
    main()
