#!/usr/bin/env python3
"""Install NAB's localization (.int) files where the 469e engine looks for them.

  merge_int.py [--existing-only] <NAB System dir> <SystemLocalized/int dir>

--existing-only: only merge into files 469e already has; NAB-only files are left out (the release packages read them from
the player's own System folder through a second LangPaths entry, see scripts/package-release.sh).

469e reads localized text from ..\\SystemLocalized\\<lang>\\*.<lang>; NAB keeps its .int files in System\\, so every
NAB-only package (NerfMenu, NerfI, NerfWeapon, the maps...) fell back to its one-word placeholder defaults. For each NAB
file: a package 469e does not ship is copied as is; a file 469e already has keeps 469e's text and only gains the sections
and keys it is missing (NAB-added classes and variables).
"""
import os, re, sys


def read(p):
    b = open(p, "rb").read()
    for enc in ("utf-8-sig", "utf-16", "latin-1"):
        try:
            t = b.decode(enc); return t, enc
        except UnicodeError: pass


def parse(t):
    secs = {}; cur = None
    for l in t.replace("\r\n", "\n").split("\n"):
        m = re.match(r"^\[(.+)\]\s*$", l)
        if m: cur = m.group(1); secs.setdefault(cur, []); continue
        if cur is not None and l.strip(): secs[cur].append(l)
    return secs


def main(a):
    existing_only = "--existing-only" in a; a = [x for x in a if x != "--existing-only"]
    if len(a) != 2: print(__doc__); return 2
    src, dst = a; os.makedirs(dst, exist_ok=True)
    copied = merged = 0
    # file names match whatever their case (DS9's ipserver.int is 469e's IpServer.int): a second file differing only in
    # case would overwrite the first on Windows and on Android's shared storage
    names = {n.lower(): n for n in os.listdir(dst)}
    for f in sorted(os.listdir(src)):
        if not f.lower().endswith(".int"): continue
        sp, dp = os.path.join(src, f), os.path.join(dst, names.get(f.lower(), f))
        if not os.path.exists(dp):
            if existing_only: continue
            open(dp, "wb").write(open(sp, "rb").read()); copied += 1; names[f.lower()] = f; continue
        nt, _ = read(sp); et, enc = read(dp); nab, have = parse(nt), parse(et)
        add = []
        for sec, lines in nab.items():
            keys = {l.split("=", 1)[0].strip().lower() for l in have.get(sec, []) if "=" in l}
            new = [l for l in lines if "=" in l and l.split("=", 1)[0].strip().lower() not in keys]
            if new and sec not in have: add += [f"[{sec}]"] + new
            elif new: add += [f"[{sec}]"] + new          # an extra block for the same section: the engine merges them
        if add:
            body = et.rstrip("\r\n") + "\r\n" + "\r\n".join(add) + "\r\n"
            open(dp, "w", encoding=enc if enc != "utf-8-sig" else "utf-8", newline="").write(body); merged += 1
    print(f"int files: {copied} copied, {merged} merged into 469e's")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
