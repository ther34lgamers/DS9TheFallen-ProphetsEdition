#!/usr/bin/env python3
"""DS9 The Fallen larger textures: does a result keep the original's geometry and boundaries? (docs/TEXTURE_DETAIL.md)
Redrawing is allowed (the player, 2026-11-30); what counts is that every shape's outline stays where the original has it.

  hd_bound.py <source> [<source> ...] [--work DIR] [--ids FOLDER] [--sheet out.png [--worst N]]
      sources: base, x8 (gen_hd.py upscale's pictures), or folders of the work folder (a model's pictures).
      --ids FOLDER: only the pictures that folder has (to compare sources on the same set). A table per source and class.
      --sheet: for the first source, its worst pictures: original outlines (green) and the result's (red; yellow where both) over the result.

Both pictures at twice the original's size (the original by Lanczos, the result reduced with block means), brightness and the
two colour-difference channels; an outline is where the gradient is in the original's top fifth. In original texels:
  moved   mean distance from the original's outline points to the result's nearest (0 = every outline where it was)
  lost    share of the original's outline points with no outline of the result within 1 texel (a boundary gone or shifted)
  new     share of the result's outline points with none of the original's within 1 texel (a boundary invented)
  width   the result's outline area over the original's (above 1: lines and edges thicker)
"""
import argparse, concurrent.futures, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import hd_eval


def outlines(a, thr=None, pct=80):
    """a: (H, W, 3) at 2x -> (gradient strength over three channels, the threshold used, the outline mask)."""
    y = a @ hd_eval.LUMA; ch = (y, (a[..., 0] - y) * 0.7, (a[..., 2] - y) * 0.7); g = 0
    for c in ch:
        c = nd.gaussian_filter(c, 0.8); g = g + nd.sobel(c, 0) ** 2 + nd.sobel(c, 1) ** 2
    g = np.sqrt(g)
    if thr is None: thr = max(float(np.percentile(g, pct)), 0.04)
    return g, thr, g > thr


def measure(job):
    work, r, source = job; hd_eval.SOURCE = source
    try: ref, m = hd_eval.pair(work, r, 2)
    except Exception: return r["id"], None
    if min(ref.shape[:2]) < 32: return r["id"], None
    _, thr, eo = outlines(ref); _, _, em = outlines(m, thr)
    if eo.sum() < 20: return r["id"], None
    do = nd.distance_transform_edt(~eo) / 2.0; dm = nd.distance_transform_edt(~em) / 2.0 if em.any() else np.full(eo.shape, 99.0)
    return r["id"], dict(moved=round(float(dm[eo].mean()), 3), lost=round(float((dm[eo] > 1).mean()), 4),
                         new=round(float((do[em] > 1).mean()) if em.any() else 0.0, 4), width=round(float(em.sum() / eo.sum()), 3))


def sheet(work, rows, res, source, out, worst):
    from PIL import ImageDraw
    pick = sorted([r for r in rows if r["id"] in res], key=lambda r: -(res[r["id"]]["lost"] + res[r["id"]]["new"]))[:worst]
    C = 512; s = Image.new("RGB", (C * 3, (C + 14) * len(pick)), (30, 30, 30)); dr = ImageDraw.Draw(s); hd_eval.SOURCE = source
    for y, r in enumerate(pick):
        ref, m = hd_eval.pair(work, r, 2); _, thr, eo = outlines(ref); _, _, em = outlines(m, thr)
        ov = (m * 0.45 * 255).astype(np.uint8); ov[eo & ~em] = (0, 255, 0); ov[em & ~eo] = (255, 0, 0); ov[eo & em] = (255, 255, 0)
        e = res[r["id"]]; im = lambda v: Image.fromarray(v).resize((C, C), Image.NEAREST if v.shape[0] < C else Image.LANCZOS)
        dr.text((2, y * (C + 14) + 1), f"{r['name']} {r['w']}x{r['h']} {r['kind']}: moved {e['moved']} lost {e['lost']} new {e['new']} width {e['width']}   | original (Lanczos) | {source} | outlines: green lost, red new, yellow kept |", fill=(255, 255, 0))
        for c, v in enumerate(((ref * 255).astype(np.uint8), (np.clip(m, 0, 1) * 255).astype(np.uint8), ov)): s.paste(im(v), (c * C, y * (C + 14) + 14))
    s.save(out); print(len(pick), "rows ->", out)


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("sources", nargs="+"); ap.add_argument("--work", default=os.path.join(HERE, "../../../build/ds9/hd/work"))
    ap.add_argument("--ids"); ap.add_argument("--sheet"); ap.add_argument("--worst", type=int, default=4); ap.add_argument("--jobs", type=int, default=0)
    a = ap.parse_args(); rows = json.load(open(os.path.join(a.work, "index.json")))
    if a.ids: have = {int(f[:5]) for f in os.listdir(os.path.join(a.work, a.ids)) if f[:5].isdigit()}; rows = [r for r in rows if r["id"] in have]
    os.environ["OMP_NUM_THREADS"] = "1"
    print(f"{'source':10} {'class':8} {'n':>5} | moved   lost    new  width   (means; texels, shares)")
    for k, source in enumerate(a.sources):
        with concurrent.futures.ProcessPoolExecutor(a.jobs or max(1, (os.cpu_count() or 2) // 2)) as ex:
            res = {i: v for i, v in ex.map(measure, [(a.work, r, source) for r in rows], chunksize=8) if v}
        json.dump(res, open(os.path.join(a.work, f"bound-{source}.json"), "w"))
        by = {}
        for r in rows:
            if r["id"] in res: by.setdefault(r["kind"], []).append(res[r["id"]]); by.setdefault("ALL", []).append(res[r["id"]])
        for kind, v in sorted(by.items(), key=lambda x: -len(x[1])):
            if len(v) < 3 and kind != "ALL" and not a.ids: continue
            print(f"{source:10} {kind:8} {len(v):5} | " + "  ".join(f"{np.mean([x[f] for x in v]):5.3f}" for f in ("moved", "lost", "new", "width")))
        if a.sheet and k == 0: sheet(a.work, rows, res, source, a.sheet, a.worst)


if __name__ == "__main__":
    main()
