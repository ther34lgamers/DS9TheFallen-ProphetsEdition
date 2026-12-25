#!/usr/bin/env python3
"""Compare the per-device screenshots of scripts/render-parity.sh.

  render_parity.py <build/parity/Map> [--ref SoftDrv]   (SoftDrv: the port of Unreal's own software renderer)   -> <dir>/sheet.png (devices x stops) and <dir>/parity.md

Per stop and device, against the reference device: mean brightness ratio (device / reference), mean absolute difference
(0-255) and the share of pixels that differ by more than 48 in some channel. The devices draw lighting differently
(lightmap filtering, gamma, per-pixel lights), so a few percent of brightness and small mean differences are expected;
what this is for are gross problems: black or missing surfaces, wrong textures, a different view, a frame that never drew.
Images that are completely black or uniform are flagged.
"""
import argparse, glob, os, re
import numpy as np
from PIL import Image, ImageDraw


def load(p):
    return np.asarray(Image.open(p).convert("RGB"), float)


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("dir"); ap.add_argument("--ref", default="SoftDrv")
    a = ap.parse_args()
    shots = {}
    for f in glob.glob(os.path.join(a.dir, "*-t*.*")):
        m = re.match(r"(\w+)-t(\d+)\.(bmp|png)$", os.path.basename(f))
        if m: shots.setdefault(m.group(1), {})[int(m.group(2))] = f
    devs = sorted(shots, key=lambda d: (d != a.ref, d))
    stops = sorted({t for d in shots.values() for t in d})
    if not devs: print("no shots in", a.dir); return 1
    L = [f"# Renderer parity: {os.path.basename(os.path.abspath(a.dir))}", "",
         f"Reference: {a.ref}. Per stop: brightness ratio / mean abs diff / % pixels off by >48.", "",
         "| device | " + " | ".join(f"t{t}" for t in stops) + " |", "|---|" + "---|" * len(stops)]
    flags = []
    for d in devs:
        row = []
        for t in stops:
            f = shots[d].get(t)
            if not f: row.append("missing"); flags.append(f"{d} t{t}: no screenshot"); continue
            img = load(f)
            if img.std() < 2: flags.append(f"{d} t{t}: uniform image (mean {img.mean():.0f})")
            r = shots.get(a.ref, {}).get(t)
            if d == a.ref or not r: row.append(f"mean {img.mean():.0f}"); continue
            ref = load(r)
            if ref.shape != img.shape: row.append("size differs"); continue
            ratio = img.mean() / max(ref.mean(), 1e-6); mad = np.abs(img - ref).mean(); off = (np.abs(img - ref).max(2) > 48).mean() * 100
            row.append(f"{ratio:.2f} / {mad:.1f} / {off:.0f}%")
            if ratio < 0.6 or ratio > 1.6 or off > 40: flags.append(f"{d} t{t}: ratio {ratio:.2f}, {off:.0f}% of pixels off")
        L.append(f"| {d} | " + " | ".join(row) + " |")
    L += ["", "## Flags", ""] + ([f"- {x}" for x in flags] or ["(none)"])
    open(os.path.join(a.dir, "parity.md"), "w").write("\n".join(L) + "\n")
    # contact sheet: one row per device, one column per stop, labelled
    first = load(next(iter(shots[devs[0]].values())))
    h, w = first.shape[:2]; s = 0.5; tw, th = int(w * s), int(h * s); lab = 110
    sheet = Image.new("RGB", (lab + tw * len(stops), th * len(devs)), (40, 40, 40)); dr = ImageDraw.Draw(sheet)
    for i, d in enumerate(devs):
        dr.text((6, i * th + th // 2 - 6), d, fill=(255, 255, 255))
        for j, t in enumerate(stops):
            f = shots[d].get(t)
            if f: sheet.paste(Image.open(f).convert("RGB").resize((tw, th)), (lab + j * tw, i * th))
    sheet.save(os.path.join(a.dir, "sheet.png"))
    print("\n".join(L)); print(os.path.join(a.dir, "sheet.png"))


if __name__ == "__main__":
    raise SystemExit(main())
