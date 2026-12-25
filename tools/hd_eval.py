#!/usr/bin/env python3
"""DS9 The Fallen larger textures: is an upscaler's result still the original picture? (docs/TEXTURE_DETAIL.md)

  hd_eval.py score [--work DIR] [--jobs N]          every picture of gen_hd.py's work folder against a Lanczos enlargement of its
                                                    source (the non-neural reference) -> <work>/eval.json and a summary by class
  hd_eval.py sheet <out.png> [--work DIR] [--worst N | --name PART ...] [--kind K]
                                                    rows: Lanczos 8x | the upscaler's 8x, whole picture and a close crop

Figures, both pictures at 4 times the original's size:
  shape   correlation of the two pictures' brightness gradients after smoothing over half an original texel: 1 = every edge where and
          as the original has it; low = lines moved, merged or invented (what reads as a "bad AI upscale")
  flat    share of the original's fine contrast that is left (below 1: wiped smooth, the oil-paint look)
  tone    mean colour difference of the two, smoothed over two original texels, of 255
"""
import argparse, concurrent.futures, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
import numpy as np
from PIL import Image
from scipy import ndimage as nd
Image.MAX_IMAGE_PIXELS = None
SOURCE = "x8"; PAD = 8; UNBORDERED = {"recipe4"}      # gen_hd.py finish --source recipe's 4x pictures
LUMA = np.array([0.299, 0.587, 0.114], np.float32)


def pair(work, r, k=4):
    """(Lanczos, the source's picture) at k times the original's size, float RGB; at the source's own factor where that is smaller
    (a 2x chain's pictures are compared at 2x)."""
    i = r["id"]; o = Image.open(os.path.join(work, "orig", f"{i:05d}.png")).convert("RGB")
    if SOURCE not in ("base", "x8"):
        n = Image.open(os.path.join(work, SOURCE, f"{i:05d}.png")).convert("RGB")
        if SOURCE in UNBORDERED: s = n.width // o.width; k = min(k, s)          # finished pictures: no border
        else:
            s = n.width // (o.width + 2 * PAD); k = min(k, s)
            n = n.crop((PAD * s, PAD * s, n.width - PAD * s, n.height - PAD * s))
        if k != s: n = n.resize((o.width * k, o.height * k), Image.BOX)
        return np.asarray(o.resize((o.width * k, o.height * k), Image.LANCZOS), np.float32) / 255, np.asarray(n, np.float32) / 255
    ref = np.asarray(o.resize((o.width * k, o.height * k), Image.LANCZOS), np.float32) / 255
    if SOURCE == "base":
        sys.path.insert(0, HERE); import hd_post
        return ref, hd_post.reduce(hd_post.base(np.asarray(o, np.float32) / 255, 8, not r["mesh"]), 8 // k)
    n = Image.open(os.path.join(work, SOURCE, r["model"] if SOURCE == "x8" else "", f"{i:05d}.png")).convert("RGB")
    n = n.crop((PAD * 8, PAD * 8, n.width - PAD * 8, n.height - PAD * 8))
    if k != 8: n = n.resize((o.width * k, o.height * k), Image.BOX)
    return ref, np.asarray(n, np.float32) / 255


def score_one(job):
    global SOURCE
    work, r, SOURCE = job
    try: a, b = pair(work, r)
    except Exception as e: return r["id"], None
    La, Lb = a @ LUMA, b @ LUMA; s = 2.0
    ga = np.stack([nd.gaussian_filter(La, s, order=(0, 1)), nd.gaussian_filter(La, s, order=(1, 0))]); gb = np.stack([nd.gaussian_filter(Lb, s, order=(0, 1)), nd.gaussian_filter(Lb, s, order=(1, 0))])
    shape = float((ga * gb).sum() / (np.sqrt((ga * ga).sum() * (gb * gb).sum()) + 1e-9))
    ha, hb = La - nd.gaussian_filter(La, 4.0), Lb - nd.gaussian_filter(Lb, 4.0)
    flat = float(np.abs(hb).mean() / (np.abs(ha).mean() + 1e-6))
    tone = float(np.abs(nd.gaussian_filter(a - b, (8, 8, 0))).mean() * 255)
    return r["id"], dict(shape=round(shape, 4), flat=round(flat, 3), tone=round(tone, 2), contrast=round(float(np.abs(ha).mean() * 255), 2))


def score(work, jobs):
    rows = json.load(open(os.path.join(work, "index.json"))); out = {}
    os.environ["OMP_NUM_THREADS"] = "1"
    with concurrent.futures.ProcessPoolExecutor(jobs or os.cpu_count()) as ex:
        for i, s in ex.map(score_one, [(work, r, SOURCE) for r in rows], chunksize=16):
            if s: out[i] = s
    json.dump(out, open(os.path.join(work, f"eval-{SOURCE}.json"), "w"))
    by = {}
    for r in rows:
        if r["id"] in out: by.setdefault((r["model"], r["kind"]), []).append(out[r["id"]])
    print(f"{'model':6} {'class':8} {'n':>5}  shape: mean  p10   <0.85 | flat: mean  p10 | tone")
    for (m, k), v in sorted(by.items(), key=lambda x: -len(x[1])):
        sh = np.array([x["shape"] for x in v]); fl = np.array([x["flat"] for x in v]); to = np.array([x["tone"] for x in v])
        print(f"{m:6} {k:8} {len(v):5}        {sh.mean():.3f} {np.percentile(sh, 10):.3f} {int((sh < 0.85).sum()):5} |       {fl.mean():.2f} {np.percentile(fl, 10):.2f} | {to.mean():.2f}")
    sh = np.array([x["shape"] for x in out.values()])
    print(f"all: {len(out)} pictures; shape below 0.95: {int((sh < 0.95).sum())}, below 0.90: {int((sh < 0.9).sum())}, below 0.85: {int((sh < 0.85).sum())}, below 0.75: {int((sh < 0.75).sum())}")


def sheet(work, out, worst, names, kind):
    from PIL import ImageDraw
    rows = json.load(open(os.path.join(work, "index.json"))); ev = {int(k): v for k, v in json.load(open(os.path.join(work, f"eval-{SOURCE}.json"))).items()}
    rows = [r for r in rows if r["id"] in ev and (not kind or r["kind"] == kind)]
    if names: pick = [r for r in rows if any(n.lower() in r["name"].lower() for n in names)]
    else: pick = sorted([r for r in rows if r["w"] * r["h"] >= 128 * 128 and ev[r["id"]]["contrast"] > 2], key=lambda r: ev[r["id"]]["shape"])[:worst]
    C = 384; s = Image.new("RGB", (C * 4, (C + 14) * len(pick)), (30, 30, 30)); dr = ImageDraw.Draw(s)
    for y, r in enumerate(pick):
        a, b = pair(work, r, 8); e = ev[r["id"]]; h, w = a.shape[:2]; cw = min(h, w) // 3; x0, y0 = (w - cw) // 2, (h - cw) // 2
        im = lambda v: Image.fromarray((np.clip(v, 0, 1) * 255 + 0.5).astype(np.uint8))
        cells = [im(a).resize((C, C), Image.LANCZOS), im(b).resize((C, C), Image.LANCZOS), im(a).crop((x0, y0, x0 + cw, y0 + cw)).resize((C, C), Image.LANCZOS), im(b).crop((x0, y0, x0 + cw, y0 + cw)).resize((C, C), Image.LANCZOS)]
        dr.text((2, y * (C + 14) + 1), f"{r['name']} {r['w']}x{r['h']} {r['kind']} {r['model']}: shape {e['shape']} flat {e['flat']} tone {e['tone']}   | Lanczos | upscaler | Lanczos, centre | upscaler, centre |", fill=(255, 255, 0))
        for c, x in enumerate(cells): s.paste(x, (c * C, y * (C + 14) + 14))
    s.save(out); print(len(pick), "rows ->", out)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=("score", "sheet")); ap.add_argument("out", nargs="?")
    ap.add_argument("--work", default=os.path.join(HERE, "../../../build/ds9/hd/work")); ap.add_argument("--jobs", type=int, default=0)
    ap.add_argument("--worst", type=int, default=6); ap.add_argument("--name", nargs="*"); ap.add_argument("--kind")
    ap.add_argument("--source", default="x8", help="x8: gen_hd.py's upscaler results; base: hd_post.base (non-neural); else a folder of <work> with 8x pictures (hd_torch.py's)")
    a = ap.parse_args(); SOURCE = a.source
    if a.cmd == "score": score(a.work, a.jobs)
    else: sheet(a.work, a.out, a.worst, a.name, a.kind)
