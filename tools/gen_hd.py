#!/usr/bin/env python3
"""DS9 The Fallen larger textures: every level texture and mesh skin 8, 4 and 2 times larger, made from the player's own install with
a neural upscaler (Real-ESRGAN ncnn-vulkan, an optional download) and finished by material class (hd_post.py). docs/TEXTURE_DETAIL.md.

  gen_hd.py player  [--game DIR] [--work DIR] [--out DIR] [--tool FILE] [--only SUBSTR]      all of it for one install (scripts/hd.sh):
                           export, the upscaler's 4x pictures, the cut pictures, the recipes, the packs <out>/recipe/hd4 and hd2;
                           without the upscaler's file the non-neural packs <out>/base/hd4 and hd2
  gen_hd.py all     [--game DIR] [--work DIR] [--out DIR] [--tool FILE] [--only SUBSTR] [--jobs N]      the four steps below
  gen_hd.py export   ...   the textures (those gen_materials.py lists: every map's, and the mesh skins) as PNG, each with 8 texels of
                           border (wrapped for level textures, which tile; repeated for mesh skins) so that the upscaler sees what lies
                           across the edge; a masked texture's holes filled with the colours around them, the mask kept beside
  gen_hd.py upscale  ...   the upscaler over them: 4x with the class's model, then 2x (hd_post.MODEL); steps already done are skipped
  gen_hd.py finish   ...   border off, hd_post.finish (colours, grain), the 8x picture reduced to 4x and 2x, each as BC1 (BC3 with the
                           mask as alpha) with mips
  gen_hd.py pack     ...   <out>/<source>/hd8, hd4, hd2: NabHD_<texture package>[_<n>].u (CompMips, as gen_materials.py writes packages; a new
                           file every 1 GB) and DS9HD.txt, one line per texture:  Package.Group.Name=NabHD_Package.Group.Name;<masked 0/1>

Sizes are multiples of the original's (256x128 -> 2048x1024), so every surface's and mesh's mapping stays as it is.
Made from the player's game data: built locally, never committed or published. Work files: <work> (default build/ds9/hd/work).
"""
import argparse, collections, concurrent.futures, json, os, subprocess, sys, time
HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, HERE)
import gen_materials as gm
import shutil
GAME_FOLDER_HD = os.path.dirname(HERE)                                   # (puts the repository's tools on the path)
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import uepkg, uepkg_assets as ua, bcn, hd_post

PAD = 8; SCALES = (4, 2); SPLIT = 1 << 30      # the ceiling is 4x (the player, 2026-11-30): packs hd4 and hd2
MODEL_DIR = "x4h"                                # the folder of <work> with the heavy model's 4x pictures
Image.MAX_IMAGE_PIXELS = None


def tiles(a):
    """(along x, along y): does the picture a (H, W, 3) repeat along that axis? Its step across that border is then like its steps
    between neighbours inside (0.5 to 1.5 times). A framed panel, a sign, a planet's quarter, a flat colour do not."""
    L = np.asarray(a, np.float32) @ np.array([0.299, 0.587, 0.114], np.float32); out = []
    for inner, edge in ((np.abs(np.diff(L, axis=1)).mean(), np.abs(L[:, 0] - L[:, -1]).mean()), (np.abs(np.diff(L, axis=0)).mean(), np.abs(L[0] - L[-1]).mean())):
        out.append(bool(inner > 0.03 and edge / inner <= 1.5))      # (no lower limit: lines running across a border step less than inside,
                                                                    # and such a texture tiles: a lower limit of 0.5 made 23 more seams)
    return tuple(out)


def bordered(a, is_mesh):
    """a with PAD texels of border for the model: along an axis the picture repeats on, its own other side (what lies there when it
    tiles); else its edge texels repeated. (Until 2026-11-30 every level texture got its other side on both axes: beside a
    planet's quarter the model then saw the planet again and drew a trace of it along the picture's outer edge: the faint square
    around Bajor.) Mesh skins: edges repeated."""
    tx, ty = (False, False) if is_mesh else tiles(a)
    a = np.pad(a, ((0, 0), (PAD, PAD), (0, 0)), mode="wrap" if tx else "edge")
    return np.pad(a, ((PAD, PAD), (0, 0), (0, 0)), mode="wrap" if ty else "edge")


def repad(work, tool, model_dir):
    """The bordered pictures of <work>/in made again by `bordered` where that changes them (level textures that do not tile on an
    axis), the model's 4x pictures of those made again (the Vulkan tool) into <work>/<model_dir>, their finished data removed."""
    rows = json.load(open(os.path.join(work, "index.json"))); redo = []
    for r in rows:
        if r["mesh"]: continue
        a = np.asarray(Image.open(os.path.join(work, "orig", f"{r['id']:05d}.png")).convert("RGB")); p = bordered(a, False)
        f = os.path.join(work, "in", r["model"], f"{r['id']:05d}.png")
        if not np.array_equal(np.asarray(Image.open(f).convert("RGB")), p): Image.fromarray(p).save(f); redo.append(r)
    print(f"repad: {len(redo)} of {sum(not r['mesh'] for r in rows)} level textures get another border", flush=True)
    model_again(work, tool, model_dir, redo)


def model_again(work, tool, model_dir, redo):
    if not redo: return
    tmp = os.path.join(work, "in_again"); out = os.path.join(work, "out_again"); t = time.time()
    for d in (tmp, out):
        shutil.rmtree(d, ignore_errors=True); os.makedirs(d)
    for r in redo: shutil.copy(os.path.join(work, "in", r["model"], f"{r['id']:05d}.png"), tmp)
    subprocess.run([tool, "-i", tmp, "-o", out, "-n", "realesrgan-x4plus", "-s", "4", "-g", "0", "-m", os.path.join(os.path.dirname(tool), "models"), "-f", "png"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    n = 0
    for r in redo:
        a = os.path.join(out, f"{r['id']:05d}.png")
        if not os.path.exists(a): print("the model made no picture of", r["name"]); continue
        dst = os.path.join(work, model_dir, f"{r['id']:05d}.png")
        if os.path.isdir(os.path.join(work, model_dir, r["model"])): dst = os.path.join(work, model_dir, r["model"], f"{r['id']:05d}.png")
        shutil.copy(a, dst); n += 1
        for sdir in [os.path.join(work, "bc-recipe", str(x)) for x in SCALES]:
            p = os.path.join(sdir, f"{r['id']:05d}.bin")
            if os.path.exists(p): os.remove(p)
    print(f"the model's pictures of {n} textures made again in {time.time() - t:.0f} s", flush=True)


def export(game, work, only=None):
    listed = gm.read_list(); ident = gm.Identifier()
    level = gm.level_textures(game); mesh = {k: v for k, v in gm.mesh_textures(game).items() if k not in level}
    bypkg = collections.defaultdict(dict)
    for src, is_mesh in ((level, False), (mesh, True)):
        for n, path in src.values():
            if not only or any(p in n.lower() for p in only.lower().split(",")): bypkg[path][n.split(".", 1)[1].lower()] = (n, is_mesh)
    rows = []; kinds = collections.Counter(); texels = 0
    for d in ("orig", "in/light", "in/heavy"): os.makedirs(os.path.join(work, d), exist_ok=True)
    for path, names in sorted(bypkg.items()):
        for p, ex, k, n in ua.objects(path, {"Texture"}):
            hit = names.pop(n.lower(), None)
            if not hit: continue
            full, is_mesh = hit
            try:
                r = uepkg.Reader(p.data, ex["offset"]); props = ua.read_props(p, r); t = ua.texture_image(p, ex)
            except Exception: t = None
            if t is None: continue
            us, vs, data, pal = t
            if min(us, vs) < 2 or max(us, vs) > 512: continue
            img = Image.frombytes("P", (us, vs), bytes(data)); img.putpalette([c for rgb in pal for c in rgb])
            kind = gm.identify(listed, ident, full, img, is_mesh)[0]; model = hd_post.model_of(kind)
            a = np.asarray(img.convert("RGB")).copy(); idx = np.frombuffer(bytes(data), np.uint8).reshape(vs, us)
            masked = "bMasked" in props and bool((idx == 0).any()) and not bool((idx == 0).all())
            i = len(rows); base = f"{i:05d}.png"
            if masked:                                       # the holes take the nearest solid colour: no dark fringe after enlarging
                hole = idx == 0; near = nd.distance_transform_edt(hole, return_distances=False, return_indices=True)
                a = a[near[0], near[1]]
                Image.fromarray(np.where(hole, 0, 255).astype(np.uint8)).save(os.path.join(work, "orig", f"{i:05d}.mask.png"))
            Image.fromarray(a).save(os.path.join(work, "orig", base))
            Image.fromarray(bordered(a, is_mesh)).save(os.path.join(work, "in", model, base))
            rows.append(dict(id=i, name=full, kind=kind, model=model, w=us, h=vs, masked=masked, mesh=is_mesh)); kinds[kind] += 1; texels += us * vs
            if masked: rows[-1]["hole"] = [int(c) for c in pal[0]]      # the colour the original has in its holes (palette entry 0)
    json.dump(rows, open(os.path.join(work, "index.json"), "w"), indent=0)
    print(f"export: {len(rows)} textures, {texels / 1e6:.1f} million texels, {sum(r['masked'] for r in rows)} masked, "
          f"{sum(r['model'] == 'heavy' for r in rows)} for the heavy model; classes {dict(kinds.most_common())}")


def upscale(work, tool):
    models = os.path.join(os.path.dirname(tool), "models")
    for model, first in (("light", "realesr-animevideov3"), ("heavy", "realesrgan-x4plus")):
        for src, dst, name, s in ((f"in/{model}", f"x4/{model}", first, 4), (f"x4/{model}", f"x8/{model}", "realesr-animevideov3", 2)):
            a, b = os.path.join(work, src), os.path.join(work, dst); os.makedirs(b, exist_ok=True)
            n = len(os.listdir(a))
            if n == 0 or len(os.listdir(b)) == n: print(f"upscale: {dst}: {n} done already"); continue
            t = time.time()
            r = subprocess.run([tool, "-i", a, "-o", b, "-n", name, "-s", str(s), "-g", "0", "-m", models, "-f", "png"], stdout=subprocess.DEVNULL, stderr=subprocess.PIPE)
            got = len(os.listdir(b))
            print(f"upscale: {dst}: {got} of {n} pictures with {name} {s}x in {time.time() - t:.0f} s", flush=True)
            if got != n: sys.exit(f"the upscaler left {n - got} pictures out (exit code {r.returncode}): {r.stderr.decode(errors='replace')[-400:]}")


def base4(work, only=None, limit=0):
    """<work>/in4base/<id>.png: hd_post.base at 4x of the exported (bordered) pictures, for a 2x model to finish (hd_torch.py without
    --x4): the first `limit` pictures and those whose name contains one of the comma-separated parts of `only`."""
    rows = json.load(open(os.path.join(work, "index.json"))); parts = [p.lower() for p in (only or "").split(",") if p]
    pick = [r for r in rows if r["id"] < limit or any(p in r["name"].lower() for p in parts)] if (parts or limit) else rows
    d = os.path.join(work, "in4base"); os.makedirs(d, exist_ok=True)
    for r in pick:
        a = np.asarray(Image.open(os.path.join(work, "in", r["model"], f"{r['id']:05d}.png")).convert("RGB"), np.float32) / 255
        Image.fromarray((hd_post.base(a, 4, False) * 255 + 0.5).astype(np.uint8)).save(os.path.join(d, f"{r['id']:05d}.png"))
    print(f"base4: {len(pick)} pictures -> {d}")


def bil2(work, only=None, limit=0):
    """<work>/in2bil/<id>.png: the exported (bordered) pictures twice as large, bilinear: the first link of the chain
    bilinear 2x -> a 2x model -> reduced 2x (hd_torch.py --down 2), a net 2x. Chosen as base4's."""
    rows = json.load(open(os.path.join(work, "index.json"))); parts = [p.lower() for p in (only or "").split(",") if p]
    pick = [r for r in rows if r["id"] < limit or any(p in r["name"].lower() for p in parts)] if (parts or limit) else rows
    d = os.path.join(work, "in2bil"); os.makedirs(d, exist_ok=True)
    for f in os.listdir(d): os.remove(os.path.join(d, f))
    for r in pick:
        im = Image.open(os.path.join(work, "in", r["model"], f"{r['id']:05d}.png")).convert("RGB")
        im.resize((im.width * 2, im.height * 2), Image.BILINEAR).save(os.path.join(d, f"{r['id']:05d}.png"))
    print(f"bil2: {len(pick)} pictures -> {d}")


def heavy(work, tool):
    """<work>/x4h/<model>/<id>.png: realesrgan-x4plus 4x of every exported picture (the model the recipes are made for)."""
    models = os.path.join(os.path.dirname(tool), "models")
    for m in ("light", "heavy"):
        a, b = os.path.join(work, "in", m), os.path.join(work, "x4h", m); os.makedirs(b, exist_ok=True); n = len(os.listdir(a))
        if len(os.listdir(b)) == n: print(f"heavy: x4h/{m}: {n} done already"); continue
        t = time.time(); subprocess.run([tool, "-i", a, "-o", b, "-n", "realesrgan-x4plus", "-s", "4", "-g", "0", "-m", models, "-f", "png"], stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        print(f"heavy: x4h/{m}: {len(os.listdir(b))} of {n} pictures in {time.time() - t:.0f} s", flush=True)


MOSAICS = os.path.join(GAME_FOLDER_HD, "src/materials/ds9-hd-mosaics.txt")


def mosaic_arrange(pics):
    """Four quarters of one picture given in any order -> their order (top-left, top-right, bottom-left, bottom-right)."""
    import itertools

    def cost(o):                                             # how badly the touching edges fit, over how much there is on them: four
        a, b, c, d = (pics[i] for i in o)                    # black corners of space fit each other perfectly too
        pairs = ((a[:, -1], b[:, 0]), (c[:, -1], d[:, 0]), (a[-1], c[0]), (b[-1], d[0]))
        return sum(np.abs(x - y).mean() for x, y in pairs) / (1.0 + sum(x.mean() + y.mean() + x.std() + y.std() for x, y in pairs) / 8)
    return min(itertools.permutations(range(4)), key=cost)


def mosaic(work, tool, model_dir, pad_only=False):
    """Pictures that are cut into several textures (a planet in four quarters, a sky's panorama, a door in two halves):
    src/materials/ds9-hd-mosaics.txt, one picture per line: rows of its parts' names, the rows separated by " / ", "-" for an empty
    place (four names without "/": quarters in any order; their places are found). Where a part touches another, its border for
    the model is the neighbour's texels and not its own other side (as a tiling texture's), and the border blend is left off along
    that axis; its other sides stay as before. The parts' bordered pictures in <work>/in are made again, the rows marked, and the
    model's 4x pictures of those made again (the Vulkan tool) into <work>/<model_dir>."""
    rows = json.load(open(os.path.join(work, "index.json"))); by = {r["name"].lower(): r for r in rows}; redo = {}
    ld = lambda r: np.asarray(Image.open(os.path.join(work, "orig", f"{r['id']:05d}.png")).convert("RGB"))
    for r in rows: r.pop("mosaic", None)
    shutil.rmtree(os.path.join(work, "inmask"), ignore_errors=True); os.makedirs(os.path.join(work, "inmask"))
    lm = lambda r: np.asarray(Image.open(os.path.join(work, "orig", f"{r['id']:05d}.mask.png")).convert("L")) if r["masked"] else np.full((r["h"], r["w"]), 255, np.uint8)
    n_pic = 0
    for l in open(MOSAICS, encoding="utf-8"):
        l = l.split("#")[0].strip()
        if not l: continue
        if "/" not in l and len(l.split()) == 4:
            parts = [by.get(n.lower()) for n in l.split()]
            if None in parts: print("mosaic: not in the export:", l); continue
            o = mosaic_arrange([ld(r).astype(np.float32) for r in parts]); grid = [[parts[o[0]], parts[o[1]]], [parts[o[2]], parts[o[3]]]]
        else:
            grid = [[None if n == "-" else by.get(n.lower(), n) for n in row.split()] for row in l.split("/")]
            miss = [x for row in grid for x in row if isinstance(x, str)]
            if miss: print("mosaic: not in the export:", " ".join(miss)); continue
        H, W = len(grid), max(len(row) for row in grid); grid = [row + [None] * (W - len(row)) for row in grid]; n_pic += 1
        at = lambda y, x: grid[y][x] if 0 <= y < H and 0 <= x < W else None
        for y in range(H):
            for x in range(W):
                r = grid[y][x]
                if r is None: continue
                a = ld(r); h, w = a.shape[:2]; P = bordered(a, r["mesh"]).copy(); ax = {"x": False, "y": False}
                tx, ty = (False, False) if r["mesh"] else tiles(a)       # the mask's border: as the picture's, then the neighbours' masks
                M = np.pad(np.pad(lm(r), ((0, 0), (PAD, PAD)), mode="wrap" if tx else "edge"), ((PAD, PAD), (0, 0)), mode="wrap" if ty else "edge")
                for dy, dx in ((0, -1), (0, 1), (-1, 0), (1, 0), (-1, -1), (-1, 1), (1, -1), (1, 1)):
                    nb = at(y + dy, x + dx)
                    if nb is None: continue
                    b = ld(nb)
                    if (dx and not dy and b.shape[0] != h) or (dy and not dx and b.shape[1] != w): continue      # (the touching sides must be as long)
                    if dx and dy and (at(y + dy, x) is None or at(y, x + dx) is None): continue
                    ys = slice(PAD, PAD + h) if dy == 0 else (slice(0, PAD) if dy < 0 else slice(PAD + h, 2 * PAD + h))
                    xs = slice(PAD, PAD + w) if dx == 0 else (slice(0, PAD) if dx < 0 else slice(PAD + w, 2 * PAD + w))
                    by_ = slice(None) if dy == 0 else (slice(-PAD, None) if dy < 0 else slice(0, PAD)); bx = slice(None) if dx == 0 else (slice(-PAD, None) if dx < 0 else slice(0, PAD))
                    src = b[by_, bx]
                    if src.shape[:2] != P[ys, xs].shape[:2]: continue
                    P[ys, xs] = src; M[ys, xs] = lm(nb)[by_, bx]
                    if dx and not dy: ax["x"] = True
                    if dy and not dx: ax["y"] = True
                Image.fromarray(P).save(os.path.join(work, "in", r["model"], f"{r['id']:05d}.png")); r["mosaic"] = ax; redo[r["id"]] = r
                if r["masked"] or any(g is not None and g["masked"] for row in grid for g in row): Image.fromarray(M).save(os.path.join(work, "inmask", f"{r['id']:05d}.png"))
        print("mosaic:", " / ".join(" ".join(r["name"].split(".")[-1] if r else "-" for r in row) for row in grid))
    json.dump(rows, open(os.path.join(work, "index.json"), "w"), indent=0); redo = list(redo.values())
    if not redo: return
    n = len(redo)
    if pad_only: print(f"mosaic: {n_pic} pictures, {n} parts: bordered pictures made again (the model's pictures are to be made: all of them, elsewhere)"); return
    model_again(work, tool, model_dir, redo)
    print(f"mosaic: {n_pic} pictures, {n} parts: bordered pictures and the model's pictures made again; now: gen_hd.py finish --source recipe --model-dir {model_dir}, then pack")


def mip_sizes(w, h, block):
    out = []
    while True:
        out.append((w // 4) * (h // 4) * block)
        if min(w, h) <= 4: return out
        w //= 2; h //= 2


def wrap_blend(pic, orig, p, B, do_x=True, do_y=True):
    """A tiling texture's borders made to meet. The model draws the strip just right of the left border twice: at the picture's
    left end, and again in the border beyond its right end (the neighbouring tile); its view reaches further than the 8 texels of
    border, so the two differ a little and the repeat shows a step (2026-11-30: 87 of 663 tiling textures above 1.5 times a
    seamless enlargement's figure, the base 1). Over B pixels inside each border the two drawings are cross-faded, half and half
    at the border itself. Only along an axis the ORIGINAL tiles on (its step across that border at most 1.5 times its step
    between neighbours inside): a framed panel's opposite sides are not neighbours.  pic: bordered by p pixels; orig: unbordered."""
    L = orig @ hd_post.LUMA; out = pic.copy(); H, W = pic.shape[0] - 2 * p, pic.shape[1] - 2 * p; B = min(B, p)
    t = (0.5 + 0.5 * (np.arange(B) + 0.5) / B).astype(np.float32)             # the share of a place's own drawing, from the border inward
    ix = np.abs(np.diff(L, axis=1)).mean(); iy = np.abs(np.diff(L, axis=0)).mean()
    tx, ty = tiles(orig * 255.0)
    if do_x and tx:
        w = t[None, :, None]
        out[:, p:p + B] = pic[:, p:p + B] * w + pic[:, p + W:p + W + B] * (1 - w)
        out[:, p + W - B:p + W] = pic[:, p + W - B:p + W] * w[:, ::-1] + pic[:, p - B:p] * (1 - w[:, ::-1])
        pic = out.copy()
    if do_y and ty:
        w = t[:, None, None]
        out[p:p + B] = pic[p:p + B] * w + pic[p + H:p + H + B] * (1 - w)
        out[p + H - B:p + H] = pic[p + H - B:p + H] * w[::-1] + pic[p - B:p] * (1 - w[::-1])
    return out


def border_tone(pic, base_pic, orig, p, k, r):
    """Borders that do not tile: the picture's tone brought to the faithful enlargement's there. What lies beside such a border in
    a level is another texture, drawn to go with the original's colours at the edge; the model's own shade there (a little lighter,
    a little darker) shows as the texture's outline. Over three texels inside each such border the broad difference from the base
    (smoothed over a texel) is taken off, wholly at the border, not at all three texels in; the drawn detail stays.
    Not on an axis the texture tiles on (wrap_blend's) or has mosaic neighbours on."""
    tx, ty = (False, False) if r["mesh"] else tiles(orig * 255.0); mo = r.get("mosaic") or {}
    H, W = pic.shape[0] - 2 * p, pic.shape[1] - 2 * p; B = 3 * k
    wx = np.zeros(pic.shape[1], np.float32); wy = np.zeros(pic.shape[0], np.float32); ramp = 1.0 - (np.arange(B) + 0.5) / B
    if not tx and not mo.get("x") and W > 2 * B: wx[p:p + B] = ramp; wx[p + W - B:p + W] = ramp[::-1]; wx[:p] = 1; wx[p + W:] = 1
    if not ty and not mo.get("y") and H > 2 * B: wy[p:p + B] = ramp; wy[p + H - B:p + H] = ramp[::-1]; wy[:p] = 1; wy[p + H:] = 1
    w = np.maximum(wx[None, :], wy[:, None])[..., None]
    if not w.any(): return pic
    d = nd.gaussian_filter(base_pic - pic, (k * 1.0, k * 1.0, 0))
    return pic + w * d


def keep_flat(pic, orig_bordered, k):
    """Where the original is one flat colour (black space around a planet, a plain panel field) the result is that colour exactly.
    A model draws faint streaks and clouds into such fields, and a field that is to vanish against what is behind it (black on
    black) then shows as the picture's outline. Flat: no channel varies by more than 1 of 255 within two texels around."""
    o8 = np.round(orig_bordered * 255).astype(np.int16); rng = (nd.maximum_filter(o8, size=(5, 5, 1)) - nd.minimum_filter(o8, size=(5, 5, 1))).max(2)
    flat = rng <= 1
    if not flat.any(): return pic
    m = nd.zoom(flat.astype(np.float32), k, order=0); m = np.clip(nd.gaussian_filter(m, k * 0.5) * 2 - 1, 0, 1)[..., None]      # sure of itself half a texel inside the field
    return pic * (1 - m) + np.repeat(np.repeat(orig_bordered, k, 0), k, 1) * m


def recipe_picture(work, r):
    """The 4x picture of a texture by its class's recipe: the bordered original and the heavy model's bordered 4x picture
    (<work>/x4h/<model>/<id>.png, gen_hd.py heavy) through hd_post.<recipe> at 4x, the override list, grain put back for the rough
    classes in the measure the recipe had to fall back on the base (a model wipes fine grain; the base keeps it soft), the border
    cut off last. -> (picture, share from the base)."""
    i = r["id"]; ld = lambda f: np.asarray(Image.open(f).convert("RGB"), np.float32) / 255
    f = os.path.join(work, MODEL_DIR, f"{i:05d}.png")       # hd_torch.py's folder (all in one), or gen_hd.py heavy's (per model)
    if not os.path.exists(f): f = os.path.join(work, MODEL_DIR, r["model"], f"{i:05d}.png")
    op = ld(os.path.join(work, "in", r["model"], f"{i:05d}.png")); mp = ld(f); k = 4
    if mp.shape[0] != op.shape[0] * k: raise ValueError(f"{r['name']}: the model's picture is {mp.shape}, wanted {k}x {op.shape}")
    name = hd_post.recipe_for(r["kind"]); res = getattr(hd_post, name)(op, mp, k, False); c, took = res[0], res[1]
    b = hd_post.base(op, k, False); c, _ = hd_post.apply_overrides(c, b, k, r["name"], PAD)
    g = hd_post.GRAIN.get(r["kind"], 0.0) if name == "rough_surface" else 0.0
    if g > 0 and took > 0.05:
        keep = dict(hd_post.GRAIN); hd_post.GRAIN[r["kind"]] = g * min(1.0, took * 2)
        try: c = c + (hd_post.finish(op, c, r["kind"], r["name"]) - c) * 1.0
        finally: hd_post.GRAIN.clear(); hd_post.GRAIN.update(keep)
    p = PAD * k; c = np.clip(c, 0, 1)
    c = keep_flat(border_tone(c, b, op[PAD:-PAD, PAD:-PAD], p, k, r), op, k)
    if not r["mesh"]:                                        # (along an axis a mosaic's part has neighbours on, they are other textures)
        mo = r.get("mosaic") or {}; c = wrap_blend(c, op[PAD:-PAD, PAD:-PAD], p, 6 * k, not mo.get("x"), not mo.get("y"))
    return c[p:-p, p:-p], float(took)


def mask_bordered(work, r):
    """A masked texture's mask (255 solid, 0 hole) with PAD texels of border, as its picture's: what mosaic() wrote for a part of a
    cut picture (<work>/inmask/<id>.png: the neighbours' masks on the sides that touch), else the mask's own other side along an
    axis the picture tiles on and its edge repeated otherwise."""
    i = r["id"]; f = os.path.join(work, "inmask", f"{i:05d}.png")
    if os.path.exists(f): return np.asarray(Image.open(f).convert("L"))
    m = np.asarray(Image.open(os.path.join(work, "orig", f"{i:05d}.mask.png")).convert("L"))
    tx, ty = (False, False) if r["mesh"] else tiles(np.asarray(Image.open(os.path.join(work, "orig", f"{i:05d}.png")).convert("RGB")))
    m = np.pad(m, ((0, 0), (PAD, PAD)), mode="wrap" if tx else "edge")
    return np.pad(m, ((PAD, PAD), (0, 0)), mode="wrap" if ty else "edge")


def alpha_of(work, r, k):
    """The mask k times larger, smooth and then crisp again, as alpha 0..1. Worked on the bordered mask and cut afterwards: until
    2026-11-30 the mask was enlarged as if every texture tiled (its other side beyond each border), which drew a half-transparent
    line where a planet's quarters meet (solid there, space on the quarter's other side) and a faint solid line along the
    picture's outer border: the player's "tiling seams and faint lines around the border" of Bajor."""
    m = mask_bordered(work, r).astype(np.float32) / 255
    m = nd.zoom(m, k, order=1, mode="nearest", grid_mode=True); m = nd.gaussian_filter(m, k * 0.35, mode="nearest")
    p = PAD * k; return np.clip((m[p:-p, p:-p] - 0.5) * 6.0 + 0.5, 0, 1)


def hole_back(pic, alpha, r, k):
    """A masked picture's own hole colour (palette entry 0) back where the opaque polygons show it (rows with keep_hole: NAB's
    textures on masked and on opaque polygons; their holes were filled for the model like every masked one's). From half a texel
    beyond what the mask keeps (alpha above 0) it fades in, whole from one texel on: a masked polygon's filtered edge never reaches
    it (the smooth edges first: the player, 2026-12-02), an opaque one shows the shapes up to one texel wider."""
    if not r.get("keep_hole") or alpha is None: return pic
    from scipy import ndimage as snd
    d = snd.distance_transform_edt(_host(alpha) <= 0.0)
    w = np.clip((d - k * 0.5) / (k * 0.5), 0, 1)[..., None].astype(np.float32)
    return pic * (1 - w) + (np.asarray(r["hole"], np.float32) / 255) * w


def _host(a): return a.get() if hasattr(a, "get") else a


def finish_one(job):
    global MODEL_DIR
    work, r, source, MODEL_DIR = job; i = r["id"]; out = [os.path.join(work, "bc-" + source, str(s), f"{i:05d}.bin") for s in SCALES]
    if all(os.path.exists(f) for f in out): return i, 0.0
    ld = lambda f: np.asarray(Image.open(f).convert("RGB"), np.float32) / 255
    o = ld(os.path.join(work, "orig", f"{i:05d}.png")); k = SCALES[0]
    if source == "recipe":                                    # the heavy model's 4x picture through its class's recipe (hd_post.recipe_for)
        up, r["_took"] = recipe_picture(work, r)
        Image.fromarray((np.clip(up, 0, 1) * 255 + 0.5).astype(np.uint8)).save(os.path.join(work, "recipe4", f"{i:05d}.png"))
    elif source == "base": up = hd_post.base(o, k, not r["mesh"])
    else:
        up = ld(os.path.join(work, "x8", r["model"], f"{i:05d}.png") if source == "x8" else os.path.join(work, source, f"{i:05d}.png"))
        s0 = up.shape[0] // (o.shape[0] + 2 * PAD); up = up[PAD * s0:-PAD * s0, PAD * s0:-PAD * s0]      # (a folder's pictures may be larger than the ceiling)
        if s0 > k: up = hd_post.reduce(up, s0 // k)
    if up.shape[0] != o.shape[0] * k or up.shape[1] != o.shape[1] * k: raise ValueError(f"{r['name']}: the upscaler gave {up.shape}, wanted {k}x {o.shape}")
    f = up if source == "recipe" else hd_post.finish(o, up, r["kind"], r["name"]); alpha = None
    if r["masked"]:
        alpha = alpha_of(work, r, k)
        # (The holes' colour stays the filling made for the model: the colours around them. Putting the original's hole colour back
        # was tried 2026-11-30 and taken out: it is the mask colour, magenta on the planets, and would fringe at every mask edge.)
    back = float(np.abs(hd_post.reduce(f, k) - o).mean() * 255); f = hole_back(f, alpha, r, k)     # (measured on the filled picture, as made)
    for s, path in zip(SCALES, out):
        q = k // s; rgb = hd_post.reduce(f, q) if q > 1 else f; al = None if alpha is None else (hd_post.reduce(alpha[..., None], q)[..., 0] if q > 1 else alpha)
        tmp = path + ".tmp"; open(tmp, "wb").write(b"".join(bcn.colour_mips(rgb, al))); os.replace(tmp, path)
    return i, back if source != "recipe" else (back, r.get("_took", 0.0), hd_post.recipe_for(r["kind"]))


def finish(work, jobs=0, source="base", only=None):
    rows = json.load(open(os.path.join(work, "index.json")))
    for s in SCALES: os.makedirs(os.path.join(work, "bc-" + source, str(s)), exist_ok=True)
    os.environ["OMP_NUM_THREADS"] = os.environ["OPENBLAS_NUM_THREADS"] = "1"
    if source == "recipe": os.makedirs(os.path.join(work, "recipe4"), exist_ok=True)
    t = time.time(); backs = []; took = {}; todo = sorted(rows, key=lambda r: -r["w"] * r["h"])
    if only: todo = [r for r in todo if any(p in r["name"].lower() for p in only.lower().split(","))]
    with concurrent.futures.ProcessPoolExecutor(jobs or max(1, (os.cpu_count() or 2) // 2)) as ex:
        for n, (i, back) in enumerate(ex.map(finish_one, [(work, r, source, MODEL_DIR) for r in todo], chunksize=1)):
            if isinstance(back, tuple): took[i] = back[1:]; back = back[0]
            if back: backs.append(back)
            if (n + 1) % 200 == 0: print(f"finish: {n + 1} of {len(rows)}, {time.time() - t:.0f} s", flush=True)
    if backs: print(f"finish: {len(backs)} textures in {time.time() - t:.0f} s; reduced back to the original's size they differ from it by "
                    f"{np.mean(backs):.2f} of 255 in the mean (the worst {np.max(backs):.2f})")
    else: print("finish: all done already")
    if took:                                                 # per recipe: how much of the pictures the gate took from the base
        old = {}
        p = os.path.join(work, "recipe-took.json")
        if os.path.exists(p): old = json.load(open(p))
        old.update({str(i): v for i, v in took.items()}); json.dump(old, open(p, "w"))
        by = collections.defaultdict(list)
        for v in took.values(): by[v[1]].append(v[0])
        for n, v in sorted(by.items()): print(f"finish: {n}: {len(v)} textures, from the base {np.mean(v) * 100:.0f}% in the mean, over half in {sum(x > 0.5 for x in v)}")


def pack(work, out, source="base"):
    rows = json.load(open(os.path.join(work, "index.json"))); per = collections.defaultdict(list)
    for r in rows: per[r["name"].split(".")[0]].append(r)
    for s in SCALES:
        d = os.path.join(out, source, f"hd{s}"); os.makedirs(d, exist_ok=True)
        for f in os.listdir(d):
            if f.startswith("NabHD_") or f == "DS9HD.txt": os.remove(os.path.join(d, f))
        table = []; total = 0; files = 0

        def flush(pkg, part, items):
            nonlocal total, files
            if not items: return
            f = os.path.join(d, f"NabHD_{pkg}{'_%d' % part if part else ''}.u"); gm.write_package(f, items); total += os.path.getsize(f); files += 1
        for pkg, rs in sorted(per.items()):
            items, size, part = [], 0, 0
            for r in sorted(rs, key=lambda r: r["name"].lower()):
                w, h = r["w"] * s, r["h"] * s; block = 16 if r["masked"] else 8
                data = open(os.path.join(work, "bc-" + source, str(s), f"{r['id']:05d}.bin"), "rb").read(); mips = []; p = 0
                for n in mip_sizes(w, h, block): mips.append(data[p:p + n]); p += n
                if p != len(data): raise ValueError(f"{r['name']}: {len(data)} bytes, {p} expected")
                if size + len(data) > SPLIT and items: flush(pkg, part, items); items, size, part = [], 0, part + 1
                rest = r["name"].split(".", 1)[1]; group, leaf = rest.rsplit(".", 1) if "." in rest else ("", rest)
                items.append((group, leaf, w, h, mips, 7 if r["masked"] else 3)); size += len(data)
                table.append(f"{r['name']}=NabHD_{pkg}{'_%d' % part if part else ''}.{rest};{int(r['masked'])}")
            flush(pkg, part, items)
        with open(os.path.join(d, "DS9HD.txt"), "w", encoding="latin-1", newline="\r\n") as f:
            f.write(f"# made by gen_hd.py from the player's DS9 The Fallen, {s}x: texture=larger picture;masked\n" + "".join(x + "\n" for x in sorted(table, key=str.lower)))
        print(f"pack: {s}x: {len(table)} textures in {files} packages, {total / 1e6:.0f} MB -> {d}", flush=True)


def main():
    global MODEL_DIR
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    ap.add_argument("cmd", choices=("all", "export", "upscale", "finish", "pack", "base4", "bil2", "heavy", "mosaic", "repad", "player"))
    ap.add_argument("--game", default=gm.default_game()); ap.add_argument("--work", default=os.path.join(gm.root, "build/ds9/hd/work"))
    ap.add_argument("--out", default=os.path.join(gm.root, "build/ds9/hd")); ap.add_argument("--only"); ap.add_argument("--jobs", type=int, default=0)
    ap.add_argument("--tool", default=os.path.join(gm.root, "build/ds9/upscale/tool/realesrgan-ncnn-vulkan"))
    ap.add_argument("--source", default="base", help="recipe: the heavy model's 4x pictures (gen_hd.py heavy) through each class's recipe and the override list, then 2x without a model; base: hd_post.base, the non-neural enlargement (no upscaler needed); x8: the upscale step's "
                    "pictures; else a folder of <work> with 8x pictures of the export (hd_torch.py's)")
    ap.add_argument("--limit", type=int, default=0)
    ap.add_argument("--pad-only", action="store_true", help="mosaic: only the bordered pictures (before a model pass over everything, as scripts/hd-remote.sh's)")
    ap.add_argument("--model-dir", default=MODEL_DIR, help="the folder of the work folder with the heavy model's 4x pictures (default x4h; hd-remote-test.sh's result folder)")
    a = ap.parse_args(); t = time.time()
    MODEL_DIR = a.model_dir
    if a.cmd == "player":
        # everything, for a player's own install (scripts/hd.sh): with the upscaler (its file given by --tool and there) the recipes'
        # packs; without it the non-neural packs (hd_post.base: no download, no GPU: firmer edges, nothing redrawn)
        export(a.game, a.work, a.only)
        if a.tool and os.path.isfile(a.tool):
            heavy(a.work, a.tool); MODEL_DIR = "x4h"; mosaic(a.work, a.tool, MODEL_DIR); finish(a.work, a.jobs, "recipe", a.only); pack(a.work, a.out, "recipe")
        else:
            print("player: no upscaler (--tool): the non-neural packs"); finish(a.work, a.jobs, "base", a.only); pack(a.work, a.out, "base")
        print(f"player: {time.time() - t:.0f} s"); return
    if a.cmd == "heavy": heavy(a.work, a.tool); return
    if a.cmd == "mosaic": mosaic(a.work, a.tool, a.model_dir, a.pad_only); return
    if a.cmd == "repad": repad(a.work, a.tool, a.model_dir); return
    if a.cmd == "base4": base4(a.work, a.only, a.limit); return
    if a.cmd == "bil2": bil2(a.work, a.only, a.limit); return
    if a.cmd in ("all", "export"): export(a.game, a.work, a.only)
    if a.cmd == "upscale" or (a.cmd == "all" and a.source == "x8"): upscale(a.work, a.tool)
    if a.cmd in ("all", "finish"): finish(a.work, a.jobs, a.source, a.only)
    if a.cmd in ("all", "pack"): pack(a.work, a.out, a.source)
    print(f"{a.cmd}: {time.time() - t:.0f} s")


if __name__ == "__main__":
    main()
