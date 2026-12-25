#!/usr/bin/env python3
"""DS9 The Fallen larger textures: which textures are parts of one picture? (docs/TEXTURE_DETAIL.md, src/materials/ds9-hd-mosaics.txt)

  hd_find_mosaics.py [--work DIR] [--fit 0.12] [--sheet out.png]

For every two exported textures of one package with a side of the same length: does the one's right edge go on in the other's left
edge (or its bottom in the other's top)? The misfit is the mean difference of the two touching lines of texels over what is on them
(1 + their mean brightness and spread, of 255): a continuing picture gives about 0.02 to 0.1. Not counted: edges with next to
nothing on them (spread under 10: black space, a flat frame: they fit anything), a texture against itself, and pairs where each
texture's own opposite edge fits as well (two textures that both tile, of one family). The pairs found are joined into pictures
(grids) and printed as lines for the mosaics list: rows of names separated by " / ", "-" for an empty place.
--sheet: the pictures found, assembled from the originals, to check by eye.
"""
import argparse, collections, json, os, sys
HERE = os.path.dirname(os.path.abspath(__file__))
import numpy as np
from PIL import Image, ImageDraw


def misfit(x, y):
    return float(np.abs(x - y).mean() / (1.0 + (x.mean() + y.mean() + x.std() + y.std()) / 4))


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("--work", default=os.path.join(HERE, "../../../build/ds9/hd/work")); ap.add_argument("--fit", type=float, default=0.12); ap.add_argument("--sheet")
    a = ap.parse_args(); rows = json.load(open(os.path.join(a.work, "index.json")))
    pk = collections.defaultdict(list)
    for r in rows:
        if min(r["w"], r["h"]) >= 32: pk[r["name"].split(".")[0].lower()].append(r)
    E = {}

    def edges(r):
        if r["id"] not in E:
            p = np.asarray(Image.open(os.path.join(a.work, "orig", f"{r['id']:05d}.png")).convert("RGB"), np.float32)
            E[r["id"]] = dict(l=p[:, 0], r=p[:, -1], t=p[0], b=p[-1])
        return E[r["id"]]
    right, down = {}, {}                                     # id -> (misfit, id of the texture that goes on to the right / below)
    for name, rs in pk.items():
        for A in rs:
            ea = edges(A)
            for B in rs:
                if A is B: continue
                eb = edges(B)
                for side, other, key, store in (("r", "l", "h", right), ("b", "t", "w", down)):
                    if A[key] != B[key]: continue
                    x, y = ea[side], eb[other]
                    if x.std() < 10 or y.std() < 10: continue
                    m = misfit(x, y)
                    if m > a.fit: continue
                    # both tile on their own along this axis as well: a family of tiling textures, not a cut picture
                    own_a = misfit(ea[side], ea[other]); own_b = misfit(eb[side], eb[other])
                    if own_a < m * 1.5 and own_b < m * 1.5: continue
                    if A["id"] not in store or m < store[A["id"]][0]: store[A["id"]] = (m, B["id"])
    by = {r["id"]: r for r in rows}
    # the best partner must be mutual: B's best left neighbour is A
    left = {}
    for i, (m, j) in right.items():
        if j not in left or m < left[j][0]: left[j] = (m, i)
    up = {}
    for i, (m, j) in down.items():
        if j not in up or m < up[j][0]: up[j] = (m, i)
    R = {i: j for i, (m, j) in right.items() if left.get(j, (0, None))[1] == i}; D = {i: j for i, (m, j) in down.items() if up.get(j, (0, None))[1] == i}
    # join into grids: flood from each texture over right/left/down/up, placing by coordinates
    L = {j: i for i, j in R.items()}; U = {j: i for i, j in D.items()}; seen = set(); found = []
    for start in sorted(set(R) | set(L) | set(D) | set(U)):
        if start in seen: continue
        pos = {start: (0, 0)}; todo = [start]; ok = True
        while todo:
            i = todo.pop(); x, y = pos[i]
            for j, p in ((R.get(i), (x + 1, y)), (L.get(i), (x - 1, y)), (D.get(i), (x, y + 1)), (U.get(i), (x, y - 1))):
                if j is None: continue
                if j in pos:
                    if pos[j] != p: ok = False
                    continue
                pos[j] = p; todo.append(j)
        seen |= set(pos)
        if len(pos) < 2 or not ok or len(set(pos.values())) != len(pos): continue
        x0 = min(p[0] for p in pos.values()); y0 = min(p[1] for p in pos.values()); W = max(p[0] for p in pos.values()) - x0 + 1; H = max(p[1] for p in pos.values()) - y0 + 1
        grid = [[None] * W for _ in range(H)]
        for i, (x, y) in pos.items(): grid[y - y0][x - x0] = by[i]
        fits = [right[i][0] for i in pos if i in R] + [down[i][0] for i in pos if i in D]
        found.append((grid, max(fits)))
    found.sort(key=lambda g: g[0][0][0]["name"].lower() if g[0][0][0] else "")
    print(f"# {len(found)} pictures cut into several textures (hd_find_mosaics.py, fit {a.fit}); the worst misfit of each after it")
    for grid, worst in found:
        print(" / ".join(" ".join(r["name"] if r else "-" for r in row) for row in grid) + f"      # {len(grid[0])}x{len(grid)}, misfit up to {worst:.3f}")
    if a.sheet and found:
        T = 160; cols = 4; cells = []
        for grid, worst in found:
            W, H = len(grid[0]), len(grid); cw = max(r["w"] for row in grid for r in row if r); ch = max(r["h"] for row in grid for r in row if r)
            im = Image.new("RGB", (W * cw, H * ch), (60, 0, 60))
            for y, row in enumerate(grid):
                for x, r in enumerate(row):
                    if r: im.paste(Image.open(os.path.join(a.work, "orig", f"{r['id']:05d}.png")).convert("RGB"), (x * cw, y * ch))
            z = min(T * 2 / im.width, T * 2 / im.height); cells.append((im.resize((max(1, int(im.width * z)), max(1, int(im.height * z))), Image.LANCZOS), grid[0][0]["name"].split(".", 1)[1][:34] if grid[0][0] else "?"))
        s = Image.new("RGB", (cols * T * 2, ((len(cells) + cols - 1) // cols) * (T * 2 + 14)), (30, 30, 30)); dr = ImageDraw.Draw(s)
        for i, (im, n) in enumerate(cells):
            s.paste(im, ((i % cols) * T * 2, (i // cols) * (T * 2 + 14) + 14)); dr.text(((i % cols) * T * 2 + 2, (i // cols) * (T * 2 + 14) + 1), f"{i} {n}", fill=(255, 255, 0))
        s.save(a.sheet); print("#", len(cells), "->", a.sheet)


if __name__ == "__main__":
    main()
