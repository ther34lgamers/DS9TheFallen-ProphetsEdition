#!/usr/bin/env python3
"""DS9 The Fallen larger textures: will a result map cleanly? Its borders (level textures tile) and the edges of the parts a mesh
uses of its skin. docs/TEXTURE_DETAIL.md.

  hd_geom.py seam <source> ... [--work DIR] [--ids FOLDER]
      level textures only. Across each border (last column against the first, last row against the first: neighbours when the
      texture repeats) the mean step of the picture, over the mean step between neighbouring columns/rows inside. 1 = the border is
      like any other place; well above 1 = a visible seam where the texture repeats. The original's own figure is printed beside.
  hd_geom.py uv <source> ... [--work DIR] [--ids FOLDER] [--game DIR] [--sheet out.png]
      mesh skins named Tex_<Mesh>_<n> (the mesh's triangles with texture n, from the game's package: LodMesh faces, wedges, materials).
      used    share of the skin the mesh's triangles cover
      edge    how much the source differs from the non-neural base in the band one texel inside the parts' edges, over how much it
              differs deep inside (1 = the edges are treated as the rest; above = something happens at the edges: colour from
              outside the part drawn in, or the edge moved)
      pull    in that band, the share of the source's difference from the base that goes toward the colour just outside the part
              (0.5 = no preference; near 1 = the outside is bleeding in, which shows as a dark or light line along mesh seams)
      --sheet: for the first source, the worst skins: the picture with the parts' edges drawn.

Sources: base, x8, or folders of the work folder (a model's or a recipe's pictures), compared at their own factor (at most 4x).
"""
import argparse, concurrent.futures, json, os, re, sys
HERE = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, HERE)
import gen_materials as gm
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage as nd
import uepkg, c3d, hd_eval, hd_post


def rows_of(work, ids):
    rows = json.load(open(os.path.join(work, "index.json")))
    if ids: have = {int(f[:5]) for f in os.listdir(os.path.join(work, ids)) if f[:5].isdigit()}; rows = [r for r in rows if r["id"] in have]
    return rows


def picture(work, r, source):
    """A source's picture of a texture at up to 4x (the base made at that factor directly)."""
    if source == "base":
        o = np.asarray(Image.open(os.path.join(work, "orig", f"{r['id']:05d}.png")).convert("RGB"), np.float32) / 255
        return hd_post.base(o, 4, not r["mesh"])
    hd_eval.SOURCE = source; _, m = hd_eval.pair(work, r, 4); return m


def seam_fig(a):
    L = a @ hd_eval.LUMA
    cx = np.abs(L[:, 0] - L[:, -1]).mean() / (np.abs(np.diff(L, axis=1)).mean() + 1e-6); cy = np.abs(L[0] - L[-1]).mean() / (np.abs(np.diff(L, axis=0)).mean() + 1e-6)
    return float(max(cx, cy))


def seam_one(job):
    work, r, sources = job
    o = Image.open(os.path.join(work, "orig", f"{r['id']:05d}.png")).convert("RGB")
    # what no seam reads as: the wrapped original plainly enlarged 4x (a border is then like any other place of an enlarged picture)
    p = Image.fromarray(np.pad(np.asarray(o), ((8, 8), (8, 8), (0, 0)), mode="wrap")); ref = np.asarray(p.resize((p.width * 4, p.height * 4), Image.LANCZOS), np.float32)[32:-32, 32:-32] / 255
    out = [seam_fig(np.asarray(o, np.float32) / 255), seam_fig(ref)]
    for s in sources:
        try: out.append(seam_fig(picture(work, r, s)))
        except Exception: out.append(None)
    return r["id"], out


def seam(work, rows, sources, jobs=0):
    rows = [r for r in rows if not r["mesh"] and ".tex_" not in r["name"].lower() and min(r["w"], r["h"]) >= 16]; by = {r["id"]: r for r in rows}
    os.environ["OMP_NUM_THREADS"] = "1"; res = {}
    with concurrent.futures.ProcessPoolExecutor(jobs or max(1, (os.cpu_count() or 2) // 2)) as ex:
        for i, out in ex.map(seam_one, [(work, r, sources) for r in rows], chunksize=4): res[i] = out
    print(f"{len(res)} level textures. The step across a border over the step between neighbours inside; 'plain' = the wrapped original")
    print("enlarged 4x by Lanczos (no seam by construction): a source is seamless where its figure is about its texture's plain figure.")
    for k, s in enumerate(sources):
        # only textures that tile: whose original's border is like its inside (figure 0.5 to 1.5). A panel with a frame, a sign,
        # a light, a flat colour have no border to keep: their figures say nothing about seams (a flat one divides by nothing).
        tiles = {i for i, out in res.items() if 0.5 <= out[0] <= 1.5 and out[1] >= 0.5}
        v = [(out[2 + k] / max(out[1], 0.2), i) for i, out in res.items() if out[2 + k] is not None and i in tiles]
        print(f"{len(tiles)} of them tile (the original's own figure 0.5 to 1.5); the rest are left out.")
        if not v: continue
        a = np.array([x[0] for x in v])
        print(f"{s}: {len(v)} textures; figure over the plain one: median {np.median(a):.2f}, 90th percentile {np.percentile(a, 90):.2f}, above 1.5: {int((a > 1.5).sum())}, above 2: {int((a > 2).sum())}")
        for ratio, i in sorted(v, reverse=True)[:12]: print(f"   {ratio:5.2f}  (original {res[i][0]:.2f}, plain {res[i][1]:.2f}, {s} {res[i][2 + k]:.2f})  {by[i]['name']} {by[i]['kind']} {by[i]['w']}x{by[i]['h']}")


_pkg = {}


def uv_mask(game, r, k):
    """The share of the skin r that its mesh's triangles use, as a mask at k times the skin's size (None: no such mesh)."""
    m = re.match(r"(?i)^([^.]+)\.(?:.*\.)?Tex_(.+)_(\d+)$", r["name"])
    if not m: return None
    if m.group(1).lower() not in _pkg:
        path = gm.package_files(game).get(m.group(1).lower()); _pkg[m.group(1).lower()] = uepkg.Package(path) if path else None
    p = _pkg[m.group(1).lower()]
    if p is None: return None
    ex = [e for e in c3d.meshes(p) if e["name"].lower() == m.group(2).lower()]
    if not ex: return None
    try: mesh = c3d.decode(p, ex[0])
    except Exception: return None
    if not getattr(mesh, "faces", None): return None
    W, H = r["w"] * k, r["h"] * k; im = Image.new("L", (W, H), 0); dr = ImageDraw.Draw(im); n = int(m.group(3)); any_ = False
    for a, b, c, mat in mesh.faces:
        if mat >= len(mesh.materials) or mesh.materials[mat][1] != n: continue
        pts = [(mesh.wedges[i][1] / 256.0 * W, mesh.wedges[i][2] / 256.0 * H) for i in (a, b, c)]; dr.polygon(pts, fill=255, outline=255); any_ = True
    return (np.asarray(im) > 0) if any_ else None


def uv_one(job):
    work, r, sources, game = job; out = []; used = None
    o = np.asarray(Image.open(os.path.join(work, "orig", f"{r['id']:05d}.png")).convert("RGB"), np.float32) / 255
    for s in sources:
        try: pic = picture(work, r, s)
        except Exception: out.append("missing"); continue
        k = pic.shape[0] // r["h"]; mask = uv_mask(game, r, k)
        if mask is None: out.append("no mesh"); continue
        used = float(mask.mean())
        if mask.all() or not mask.any(): out.append("whole skin"); continue
        din = nd.distance_transform_edt(mask) / k; band = mask & (din <= 1.0); deep = mask & (din > 2.5)
        if band.sum() < 50 or deep.sum() < 50: out.append("too small"); continue
        b = hd_post.base(o, k, False); d = pic - b; e = float(np.abs(d[band]).mean() / (np.abs(d[deep]).mean() + 1e-4))
        idx = nd.distance_transform_edt(mask, return_distances=False, return_indices=True)            # the nearest texel outside the part
        outside = b[idx[0], idx[1]]; toward = ((outside - b) * d).sum(2)[band]
        out.append((e, float((toward > 0).mean()), float(np.abs(d[band]).mean() * 255)))
    return r["id"], used, out


def uv(work, rows, sources, game, sheet, jobs=0):
    rows = [r for r in rows if ".tex_" in r["name"].lower()]; by = {r["id"]: r for r in rows}      # (skins a map also uses on a surface included)
    os.environ["OMP_NUM_THREADS"] = "1"; res = {}
    with concurrent.futures.ProcessPoolExecutor(jobs or max(1, (os.cpu_count() or 2) // 2)) as ex:
        for i, used, out in ex.map(uv_one, [(work, r, sources, game) for r in rows], chunksize=2): res[i] = (used, out)
    print(f"{len(res)} skins named Tex_<Mesh>_<n>.")
    for k, s in enumerate(sources):
        why = {}
        for used, out in res.values():
            if isinstance(out[k], str): why[out[k]] = why.get(out[k], 0) + 1
        v = [(out[k], i) for i, (used, out) in res.items() if not isinstance(out[k], str)]
        print(f"{s}: measured {len(v)}; not measured: {why}")
        if not v: continue
        e = np.array([x[0][0] for x in v]); pl = np.array([x[0][1] for x in v])
        print(f"   edge (difference from the base in the band one texel inside the parts' edges over that deep inside): median {np.median(e):.2f}, 90th percentile {np.percentile(e, 90):.2f}, above 2: {int((e > 2).sum())}")
        print(f"   pull (share of it toward the colour outside the part; 0.5 = none): median {np.median(pl):.2f}, above 0.65: {int((pl > 0.65).sum())}, above 0.75: {int((pl > 0.75).sum())}")
        worst = sorted(v, key=lambda x: -(x[0][1] - 0.5) * x[0][2])[:12]             # bleeding in: toward the outside, and by much
        for (ee, pp, amount), i in worst: print(f"   pull {pp:.2f} edge {ee:.2f} band differs {amount:4.1f}/255  used {res[i][0] * 100:3.0f}%  {by[i]['name']} {by[i]['kind']} {by[i]['w']}x{by[i]['h']}")
        if sheet and k == 0:
            pick = [by[i] for _, i in worst[:4]]; C = 640; im = Image.new("RGB", (C * len(pick), C + 14), (30, 30, 30)); dr = ImageDraw.Draw(im)
            for n, r in enumerate(pick):
                pic = picture(work, r, s); kk = pic.shape[0] // r["h"]; mask = uv_mask(game, r, kk)
                a = (np.clip(pic, 0, 1) * 255).astype(np.uint8); edge = mask ^ nd.binary_erosion(mask); a[edge] = (0, 255, 0); a[~mask] = a[~mask] // 3
                im.paste(Image.fromarray(a).resize((C, C), Image.LANCZOS), (n * C, 14)); dr.text((n * C + 2, 1), r["name"].split(".")[-1], fill=(255, 255, 0))
            im.save(sheet); print("   the four with the most pull ->", sheet)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=("seam", "uv")); ap.add_argument("sources", nargs="+")
    ap.add_argument("--work", default=os.path.join(HERE, "../../../build/ds9/hd/work")); ap.add_argument("--ids"); ap.add_argument("--game", default=gm.default_game()); ap.add_argument("--sheet"); ap.add_argument("--jobs", type=int, default=0)
    a = ap.parse_args(); rows = rows_of(a.work, a.ids)
    if a.cmd == "seam": seam(a.work, rows, a.sources, a.jobs)
    else: uv(a.work, rows, a.sources, a.game, a.sheet, a.jobs)
