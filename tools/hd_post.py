#!/usr/bin/env python3
"""DS9 The Fallen larger textures: what is done to an upscaler's result, by material class (docs/TEXTURE_DETAIL.md).

  finish(orig, up, kind, name) -> RGB float array (the upscaled picture's size)
      orig: the game's texture, up: the neural upscaler's k-times larger picture (both HxWx3 float 0..1), kind: its class
      (src/materials/ds9-materials.txt), name: the texture's full name (the grain's seed: the same picture on every PC).

  1. Colours: the result is pulled back to the original (result + enlarged(original - reduced result)): seen at the original's size
     it is the original in its broad shades (the difference is smoothed over 1.5 original texels first: all of it brought blocky edges back).
  2. Grain: the upscalers wipe fine grain (plaster, rock, cloth come out flat). The original's grain strength is measured where it is
     (its highest octave, locally), and noise of the octaves the enlargement added is laid on with that strength falling by octave,
     in brightness only, tiling as the texture does. GRAIN gives the share per class (0: none, for clean panels, screens, faces).

  hd_post.py trial <upscale dir> <out.png> <name part> ...     sheets of build/ds9/upscale (sample, x8a, x8): original | light | light finished | heavy finished
"""
import os, sys, zlib
import numpy as np
import numpy as _np                     # always the host's NumPy: hd_gpu.enable() points `np` and `nd` at CuPy, these stay
from scipy import ndimage as nd


def _resize(a, size, how):
    """PIL's resize of one channel (float, "F"), back as this module's array: a CuPy array is brought to the host for PIL and
    the result taken back to the GPU (hd_gpu.py); with NumPy nothing moves.
    HD_RESIZE=bilinear (a trial, docs/HD_TEXTURES.md): Lanczos becomes bilinear; a whole-factor enlargement of a
    CuPy array then stays on the GPU (cupyx zoom, order 1, grid mode: PIL's bilinear to 1e-7)."""
    from PIL import Image
    if how == Image.LANCZOS and os.environ.get("HD_RESIZE", "lanczos") == "bilinear": how = Image.BILINEAR
    if how == Image.BILINEAR and hasattr(a, "get") and size[0] % a.shape[1] == 0 and size[0] // a.shape[1] == size[1] // a.shape[0] \
            and size[1] == a.shape[0] * (size[0] // a.shape[1]):
        return nd.zoom(a, size[0] // a.shape[1], order=1, mode="nearest", grid_mode=True)
    h = a.get() if hasattr(a, "get") else a
    return np.asarray(_np.asarray(Image.fromarray(_np.ascontiguousarray(h), "F").resize(size, how)))


def _noise(rng, shape):
    """Normal noise from the host's seeded generator (the same grain on every PC, with or without the GPU)."""
    return np.asarray(rng.standard_normal(shape).astype(_np.float32))

LUMA = np.array([0.299, 0.587, 0.114], np.float32)
# the upscaler's model per class ("light": realesr-animevideov3 4x then 2x; "heavy": realesrgan-x4plus 4x, then animevideov3 2x)
MODEL = {"skin": "heavy", "hide": "heavy"}
# grain put back, as a share of the original's own grain strength
GRAIN = {"stone": 1.0, "rock": 1.0, "ground": 1.0, "marble": 0.5, "plant": 0.7, "fabric": 0.7, "wood": 0.6, "organic": 0.6,
         "metal": 0.35, "painted": 0.35, "plastic": 0.2, "hide": 0.2, "skin": 0.1, "glass": 0.0, "graphic": 0.0, "none": 0.0,
         "carpet": 0.0}                                       # (carpet: plush makes its own nap)

# how uneven the grain is (0: as strong everywhere as the original's grain was; 1: gathered where the colour is even, in patches)
UNEVEN = {"rock": 1.0}


def model_of(kind): return MODEL.get(kind, "light")


def reduce(a, k):
    h, w = a.shape[0] // k, a.shape[1] // k
    return a[:h * k, :w * k].reshape(h, k, w, k, -1).mean((1, 3))


def enlarge(a, k):                                          # smooth, wrapping as the texture tiles
    return np.stack([nd.zoom(a[..., c], k, order=3, mode="grid-wrap", grid_mode=True) for c in range(a.shape[2])], -1)


def finish(orig, up, kind, name):
    k = up.shape[0] // orig.shape[0]
    res = orig - reduce(up, k)                              # 1. the original's colours: the broad difference only (the whole of it
    res = np.stack([nd.gaussian_filter(res[..., c], 1.5, mode="wrap") for c in range(3)], -1)      # brought the blocky edges back)
    out = up + enlarge(res, k)
    g = GRAIN.get(kind, 0.3)
    if g > 0 and k > 1:
        L = orig @ LUMA
        hp = L - nd.gaussian_filter(L, 1.0, mode="wrap")    # the original's finest octave
        amp = np.sqrt(nd.gaussian_filter(hp * hp, 3.0, mode="wrap"))
        edge = nd.gaussian_filter(np.hypot(nd.sobel(L, 0, mode="wrap"), nd.sobel(L, 1, mode="wrap")), 1.5, mode="wrap")
        amp = amp / (1.0 + 6.0 * edge)                      # grain, not drawn lines: less where the picture has edges
        amp = np.clip(nd.zoom(amp, k, order=1, mode="grid-wrap", grid_mode=True), 0, 0.08)
        rng = _np.random.default_rng(zlib.crc32(name.lower().encode())); H, W = out.shape[:2]; n = np.zeros((H, W), np.float32); o = 0
        while (1 << o) < k:                                 # one octave of noise per doubling, each finer one weaker
            s = k / (1 << (o + 1)); x = _noise(rng, (H, W))
            x = nd.gaussian_filter(x, s * 0.5, mode="wrap") - nd.gaussian_filter(x, s, mode="wrap"); x /= x.std() + 1e-9
            n += x * 0.7 ** o; o += 1
        Lo = out @ LUMA
        u = UNEVEN.get(kind, 0.0)
        if u > 0:                                           # uneven grain: more where the enlarged picture's colour is even, and in patches
            m = nd.gaussian_filter(Lo, k * 0.75, mode="wrap"); sd = np.sqrt(np.maximum(nd.gaussian_filter(Lo * Lo, k * 0.75, mode="wrap") - m * m, 0))
            flat = 2.0 / (1.0 + (sd / (np.median(sd) + 1e-6)) ** 2)                      # 1 at the picture's median evenness, up to 2 where flat
            x = nd.gaussian_filter(_noise(rng, (H, W)), k * 3.0, mode="wrap"); x /= x.std() + 1e-9
            amp = amp * ((1 - u) + u * flat * np.clip(1.0 + 0.5 * x, 0.3, 1.8))
        out = out *(1.0 + (g * 1.6 * amp * n / np.maximum(Lo, 0.08)))[..., None]      # in brightness, the colour kept
    return np.clip(out, 0, 1)


def trial(d, out, parts):
    from PIL import Image, ImageDraw
    C = 480; rows = []
    for part in parts:
        f = [x for x in sorted(os.listdir(d + "/sample")) if part.lower() in x.lower()][0]; kind, name = f[:-4].split("__")
        ld = lambda p: np.asarray(Image.open(p).convert("RGB"), np.float32) / 255
        o = ld(f"{d}/sample/{f}"); a = ld(f"{d}/x8a/{f}"); b = ld(f"{d}/x8/{f}"); k = 8
        fa, fb = finish(o, a, kind, name), finish(o, b, kind, name)
        back = np.abs(reduce(fa, k) - o).mean() * 255
        w = o.shape[1]; cw = w // 4; x0 = int(w * float(os.environ.get("CX", "0.4"))); y0 = int(o.shape[0] * float(os.environ.get("CY", "0.3")))
        im = lambda v, kk: Image.fromarray((np.clip(v, 0, 1) * 255 + 0.5).astype(np.uint8)).crop((x0 * kk, y0 * kk, (x0 + cw) * kk, (y0 + cw) * kk)).resize((C, C), Image.BILINEAR if kk == 1 else Image.LANCZOS)
        rows.append((f"{f}  model {model_of(kind)}, grain {GRAIN.get(kind, 0.3)}; reduced back, differs from the original by {back:.2f}/255", [im(o, 1), im(a, k), im(fa, k), im(fb, k)]))
    s = Image.new("RGB", (C * 4, (C + 14) * len(rows)), (30, 30, 30)); dr = ImageDraw.Draw(s)
    for r, (t, cells) in enumerate(rows):
        dr.text((2, r * (C + 14) + 1), t + "   | original | light 8x | light 8x finished | heavy 8x finished |", fill=(255, 255, 0))
        for c, x in enumerate(cells): s.paste(x, (c * C, r * (C + 14) + 14))
        print(t)
    s.save(out)


if __name__ == "__main__":
    if len(sys.argv) > 4 and sys.argv[1] == "trial": trial(sys.argv[2], sys.argv[3], sys.argv[4:])
    else: sys.exit(__doc__)


_BASE_LAST = None      # (orig, k, wrap, result): a recipe and gen_hd.recipe_picture ask for the same picture's base in turn


def base(orig, k, wrap=True):
    global _BASE_LAST
    if _BASE_LAST is not None and _BASE_LAST[0] is orig and _BASE_LAST[1:3] == (k, wrap): return _BASE_LAST[3].copy()
    r = _base(orig, k, wrap); _BASE_LAST = (orig, k, wrap, r)
    return r.copy()


def _base(orig, k, wrap=True):
    """The non-neural enlargement: Lanczos, then only where the picture has a drawn edge or line (a clear single direction: the
    structure tensor's coherence) it is smoothed along that direction (the stair-steps of a pixelled line go) and sharpened across
    it (HD_SHARP, default 0.5), every value held between the darkest and the lightest of the 3x3 original texels around it. Grain
    (no single direction) is left as Lanczos gives it: sharpening it joined neighbouring grains into blobs.
    wrap: the texture tiles (level textures); else its edge texels are repeated (mesh skins)."""
    from PIL import Image
    P = 4; p = np.pad(orig, ((P, P), (P, P), (0, 0)), mode="wrap" if wrap else "edge"); H, W = p.shape[0] * k, p.shape[1] * k

    def rs(a, how): return np.stack([_resize(a[..., c], (W, H), how) for c in range(3)], -1)
    u = rs(p, Image.LANCZOS)
    lo = rs(nd.minimum_filter(p, size=(3, 3, 1)), Image.BILINEAR); hi = rs(nd.maximum_filter(p, size=(3, 3, 1)), Image.BILINEAR)
    u = np.clip(u, lo, hi)                                  # Lanczos' own ringing
    L = u @ LUMA; gx = nd.gaussian_filter(L, k * 0.5, order=(0, 1)); gy = nd.gaussian_filter(L, k * 0.5, order=(1, 0))
    jxx, jyy, jxy = (nd.gaussian_filter(v, k * 1.5) for v in (gx * gx, gy * gy, gx * gy))
    tr = jxx + jyy; coh = np.sqrt((jxx - jyy) ** 2 + 4 * jxy * jxy) / (tr + 1e-12)
    strong = np.clip(tr / (np.percentile(tr, 90) * 0.25 + 1e-12), 0, 1)             # not where there is next to nothing
    w = (np.clip((coh - 0.35) / 0.4, 0, 1) ** 2 * strong).astype(np.float32)[..., None]
    th = 0.5 * np.arctan2(2 * jxy, jxx - jyy) + np.pi / 2; tx, ty = np.cos(th), np.sin(th)       # along the edge
    yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); s = np.zeros_like(u); tot = 0.0
    for t in range(-3, 4):
        g = float(np.exp(-0.5 * (t / 1.6) ** 2)); d = t * k * 0.25; tot += g
        for c in range(3): s[..., c] += g * nd.map_coordinates(u[..., c], [yy + ty * d, xx + tx * d], order=1, mode="nearest")
    u = u + w * (s / tot - u)
    amount = float(os.environ.get("HD_SHARP", "0.5"))
    u = np.clip(u + amount * w * (u - nd.gaussian_filter(u, (k * 0.5, k * 0.5, 0))), lo, hi)
    return np.clip(u[P * k:-P * k, P * k:-P * k], 0, 1)


def conform(orig, model, k, wrap=True, base_pic=None, pct=80, shape=None):
    """A detail-adding model's picture made to keep the original's geometry: wherever the model's outlines are the original's
    (hd_bound.outlines, at twice the original's size) its picture stays, redrawn detail and all; around an outline it lost, moved
    by more than a texel, or invented, and where it wiped the fine contrast away, the non-neural base takes over, blended over a
    texel. Returns (picture, the share of it taken from the base)."""
    import hd_bound
    from PIL import Image
    b = base(orig, k, wrap) if base_pic is None else base_pic; h, w = orig.shape[:2]
    ref = np.stack([_resize(orig[..., c], (w * 2, h * 2), Image.LANCZOS) for c in range(3)], -1)
    m2 = reduce(model, k // 2); _, thr, eo = hd_bound.outlines(ref, None, pct); _, _, em = hd_bound.outlines(m2, thr)      # pct: the outlines guarded are the top (100 - pct)% of the gradient
    do = nd.distance_transform_edt(~eo) if eo.any() else np.full(eo.shape, 99.0); dm = nd.distance_transform_edt(~em) if em.any() else np.full(eo.shape, 99.0)
    bad = (eo & (dm > 2)) | (em & (do > 2))                 # (distances in half texels)
    # single specks are not lost outlines: a dithered edge in the original (a frame's beaded rim) gives outline points here and
    # there that no redrawn clean edge has, and each drew a round patch of the soft base into the clean edge (the bar shelf's
    # brown dots, traced 2026-11-30). Only runs of at least HD_SPECK (6) points, about 1.5 texels of outline, count (4 left one dot; 10 let more through than needed).
    lab, n = nd.label(bad, structure=np.ones((3, 3)))
    if n: bad = np.concatenate([np.zeros(1, bool), np.bincount(lab.ravel())[1:] >= int(os.environ.get("HD_SPECK", "6"))])[lab]
    bad = nd.binary_dilation(bad, iterations=3)
    Lr, Lm = ref @ LUMA, m2 @ LUMA                          # wiped: under half of the original's fine contrast left
    fr = nd.gaussian_filter(np.abs(Lr - nd.gaussian_filter(Lr, 2.0)), 4.0); fm = nd.gaussian_filter(np.abs(Lm - nd.gaussian_filter(Lm, 2.0)), 4.0)
    wiped = np.clip((0.6 - fm / (fr + 1e-4)) / 0.3, 0, 1) * (fr > 0.004)
    wt = np.maximum(nd.gaussian_filter(bad.astype(np.float32), 1.5) * 1.6, wiped).clip(0, 1)
    if shape is not None:
        # small shapes: an outline test passes a figure redrawn as another one inside the old one's reach (a glyph's hook drawn as
        # a plain stroke; an eye's white drawn over the lid's highlight). The detail of both pictures (brightness minus its mean
        # over 1.5 texels) is compared place by place over about a texel and a half: where the original has detail and the
        # result's does not go with it (correlation under `shape`), the base.
        ho, hm = Lr - nd.gaussian_filter(Lr, 3.0), Lm - nd.gaussian_filter(Lm, 3.0); S = 3.0
        eo, em2, x = nd.gaussian_filter(ho * ho, S), nd.gaussian_filter(hm * hm, S), nd.gaussian_filter(ho * hm, S)
        ncc = x / np.sqrt(eo * em2 + 1e-12)
        there = np.clip((np.sqrt(eo) - 0.015) / 0.02, 0, 1)
        sh = np.clip((shape - ncc) / 0.25, 0, 1) * there
        wt = np.maximum(wt, nd.gaussian_filter(sh.astype(np.float32), 1.0) * 1.3).clip(0, 1)
        # and where the original packs many outlines into a small place (a glyph, a dial, small lettering: more of them than
        # texels can draw, so any redrawing is a guess that reduces to the same texels) the original's own form is kept readable:
        # up to HD_DENSE (0.65) of the base where over 45% of the points within three texels are outline points
        dens = nd.gaussian_filter(eo.astype(np.float32), 6.0)
        wt = np.maximum(wt, np.clip((dens - float(os.environ.get("HD_DENSE_AT", "0.38"))) / 0.14, 0, 1) * float(os.environ.get("HD_DENSE", "0.65"))).clip(0, 1)
    wt = nd.zoom(wt, k // 2, order=1, mode="nearest", grid_mode=True)[..., None]
    return model * (1 - wt) + b * wt, float(wt.mean())


def keep_curves(orig, model, k, wrap=True, base_pic=None, ratio=None):
    """Hard-edged things (machinery): the model's hard edges are right where the original's gradient is short (a step over a
    texel or two: an edge, a cast shadow) and wrong where it is wide (shading spread over several texels: a curved surface, a
    hinge's barrel), which the model also cuts into edges. Per place in the original: the steepest fine slope nearby over the
    broad slope (brightness smoothed over 2.5 texels). A step has a fine slope many times the broad one; shading about the same.
    Below ratio[0] the base's smooth picture, above ratio[1] the model's; only where the broad slope is there at all.
    HD_CURVE=a,b: other ratios (default 2.0,3.5; smaller = more of the model's hard edges). Returns (picture, share from the base)."""
    from PIL import Image
    if ratio is None: ratio = tuple(float(x) for x in os.environ.get("HD_CURVE", "2.0,3.5").split(","))
    b = base(orig, k, wrap) if base_pic is None else base_pic; h, w = orig.shape[:2]
    L = _resize(orig @ LUMA, (w * 2, h * 2), Image.LANCZOS)
    fine = np.hypot(nd.gaussian_filter(L, 1.0, order=(0, 1)), nd.gaussian_filter(L, 1.0, order=(1, 0))) * 2.0       # per texel
    fine = nd.maximum_filter(fine, 3)                                                                               # within half a texel
    broad = np.hypot(nd.gaussian_filter(L, 5.0, order=(0, 1)), nd.gaussian_filter(L, 5.0, order=(1, 0))) * 2.0
    wt = np.clip((ratio[1] - fine / (broad + 1e-5)) / (ratio[1] - ratio[0]), 0, 1) * np.clip((broad - 0.006) / 0.008, 0, 1)
    wt = nd.gaussian_filter(wt.astype(np.float32), 1.5)
    wt = nd.zoom(wt, k // 2, order=1, mode="nearest", grid_mode=True)[..., None]
    return model * (1 - wt) + b * wt, float(wt.mean())


def straighten(u, k, with_mask=False):
    """Line work made precise: where the picture has one clear direction that stays the same over about three texels (a straight
    line or edge, not a curve or a corner), it is averaged along that direction over three texels: wobble and stair-steps go, the
    line's place and width stay. Curves, corners and grain are left alone."""
    L = u @ LUMA; gx = nd.gaussian_filter(L, k * 0.4, order=(0, 1)); gy = nd.gaussian_filter(L, k * 0.4, order=(1, 0))
    jxx, jyy, jxy = (nd.gaussian_filter(v, k * 1.0) for v in (gx * gx, gy * gy, gx * gy))
    tr = jxx + jyy; coh = np.sqrt((jxx - jyy) ** 2 + 4 * jxy * jxy) / (tr + 1e-12)
    c2, s2 = (jxx - jyy), 2 * jxy                                                   # the direction as a double-angle vector, weighted
    mc, ms, mt = (nd.gaussian_filter(v, k * 3.0) for v in (c2, s2, np.hypot(c2, s2)))
    straight = np.hypot(mc, ms) / (mt + 1e-12)                                      # 1: one direction all around
    strong = np.clip(tr / (np.percentile(tr, 90) * 0.25 + 1e-12), 0, 1)
    w = (np.clip((coh - 0.5) / 0.3, 0, 1) * np.clip((straight - 0.8) / 0.15, 0, 1) * strong).astype(np.float32)[..., None]
    fine = nd.gaussian_filter(np.hypot(nd.gaussian_filter(L, k * 0.25, order=(0, 1)), nd.gaussian_filter(L, k * 0.25, order=(1, 0))), k * 0.25)
    w = w * np.clip(fine / (np.percentile(fine, 97) * 0.5 + 1e-9), 0, 1).astype(np.float32)[..., None]      # the line itself, not the grain beside it
    th = 0.5 * np.arctan2(ms, mc) + np.pi / 2; tx, ty = np.cos(th), np.sin(th)       # along the line, from the direction around
    H, W = L.shape; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); s = np.zeros_like(u); tot = 0.0
    for t in range(-4, 5):
        g = float(np.exp(-0.5 * (t / 2.2) ** 2)); d = t * k * 0.375; tot += g
        for c in range(3): s[..., c] += g * nd.map_coordinates(u[..., c], [yy + ty * d, xx + tx * d], order=1, mode="nearest")
    out = u + w * (s / tot - u)
    return (out, w) if with_mask else out


def hard_surface(orig, model, k, wrap=True, share=None):
    """Machinery and other hard-edged things, from a model that draws hard edges (realesrgan-x4plus): wide gradients smooth again
    (keep_curves), the original's shading back under the model's edges (the difference smoothed over 0.8 texels), a share of the base
    mixed in (HD_HARD_BASE, default 0.25: the player's choice); before all that the model's picture is put in register (align); then the geometry: the base wherever an outline of the result is not
    the original's (conform), and straight lines made precise (straighten). Returns (picture, share of it that conform took from the base)."""
    if share is None: share = float(os.environ.get("HD_HARD_BASE", "0.25"))
    model, _ = align(orig, model, k)
    b = base(orig, k, wrap); c, _ = keep_curves(orig, model, k, wrap, b)
    res = orig - reduce(c, k); res = np.stack([nd.gaussian_filter(res[..., i], 0.8, mode="wrap" if wrap else "nearest") for i in range(3)], -1)
    c = np.clip(c + enlarge(res, k), 0, 1) * (1 - share) + b * share
    c, took = conform(orig, c, k, wrap, b, 80, float(os.environ.get("HD_SHAPE", "0.6")))
    return np.clip(straighten(c, k), 0, 1), took


def align(orig, model, k):
    """A model's picture put back in register with the original. The Real-ESRGAN ncnn tool's pictures sit half an output pixel off
    (measured 2026-11-30: an eighth of a texel at 4x, both axes, nearly every picture; hd_torch.py's and the base are in register):
    on a surface or a mesh that moves every drawn thing. The shift that fits best (brightness against a Lanczos enlargement, to
    a sixteenth of a pixel at up to 4x) is found and undone. Returns (picture, (dy, dx) in texels that it was off by)."""
    from PIL import Image
    q = min(k, 4); h, w = orig.shape[:2]
    a = _resize(orig @ LUMA, (w * q, h * q), Image.LANCZOS); b = reduce(model, k // q) @ LUMA
    a = nd.gaussian_filter(a, 2.0); b = nd.gaussian_filter(b, 2.0)       # both smoothed alike first: a fractional shift blurs, and against a
                                                                     # smooth reference a blurred sharp picture "fits" half a pixel off
    best = (1e9, 0.0, 0.0)

    def search(best, dys, dxs):                              # every candidate's misfit first, read back at once (on a GPU one wait,
        cand = [(dy, dx) for dy in dys for dx in dxs]        # not one per candidate), then chosen in the same order as one by one
        if min(h, w) * q > 24: errs = [np.abs(nd.shift(b, (dy, dx), order=1, mode="nearest") - a)[8:-8, 8:-8].mean() for dy, dx in cand]
        else: errs = [0.0] * len(cand)
        errs = np.stack(errs) if min(h, w) * q > 24 else errs
        errs = errs.get() if hasattr(errs, "get") else errs
        for (dy, dx), e in zip(cand, errs):
            e = float(e)
            if e < best[0] - 1e-7: best = (e, float(dy), float(dx))
        return best
    best = search(best, _np.arange(-1.5, 1.51, 0.25), _np.arange(-1.5, 1.51, 0.25))
    cy, cx = best[1], best[2]                                # then to a sixteenth of a pixel around it
    best = search(best, _np.arange(cy - 0.1875, cy + 0.19, 0.0625), _np.arange(cx - 0.1875, cx + 0.19, 0.0625))
    dy, dx = best[1] * k / q, best[2] * k / q
    if dy or dx: model = np.stack([nd.shift(model[..., c], (dy, dx), order=3, mode="nearest") for c in range(3)], -1)
    return model, (-dy / k, -dx / k)


def rough_surface(orig, model, k, wrap=True):
    """Stone, rock, wood: the model's redrawn rough detail where it keeps the original's geometry (align, the original's shading
    over 1.5 texels, conform: the base where an outline is not the original's or the surface was wiped), and along the straight
    edges such textures have (block joints, plank edges, carved lines) machinery's precision: the model's hard edge made straight
    (straighten), nothing else changed there. Returns (picture, share conform took from the base,
    share along straight edges)."""
    model, _ = align(orig, model, k); b = base(orig, k, wrap)
    res = orig - reduce(model, k); res = np.stack([nd.gaussian_filter(res[..., i], 1.5, mode="wrap" if wrap else "nearest") for i in range(3)], -1)
    body, took = conform(orig, np.clip(model + enlarge(res, k), 0, 1), k, wrap, b, 93)       # only the strong outlines are guarded: the grain is to be redrawn
    # (machinery's whole recipe along the edges, its 25% of the base and its stricter gate, smeared the grain beside every joint
    # into soft blobs: tried 2026-11-30. The model's own edge is the definition here; only its straightness is added.)
    out, w = straighten(body, k, True)
    return out, took, float(w.mean())


def plush(orig, model, k, wrap=True):
    """Short-pile carpet (NAB's padded arena floors and walls; the player, 2026-12-02: "supposed to be plush like a short carpet"):
    the surface models redraw its soft folds as sharp cracks. The base with the model's detail at HD_PLUSH (default 0.35) of its
    strength, that detail softened over a third of a texel; the original's shading put back (over 0.8 texels); then a fine nap,
    HD_NAP (default 0.025) of the brightness, one to two 4x pixels across. Returns (picture, share of it from the base)."""
    share = float(os.environ.get("HD_PLUSH", "0.35")); m = "wrap" if wrap else "nearest"
    model, _ = align(orig, model, k); b = base(orig, k, wrap)
    d = np.stack([nd.gaussian_filter(model[..., i] - b[..., i], k * 0.33, mode=m) for i in range(3)], -1)
    c = b + share * d
    res = orig - reduce(c, k); res = np.stack([nd.gaussian_filter(res[..., i], 0.8, mode=m) for i in range(3)], -1)
    c = np.clip(c + enlarge(res, k), 0, 1)
    h = orig.get() if hasattr(orig, "get") else orig          # (the nap's seed from the picture itself: the same on CPU and GPU)
    rng = _np.random.default_rng(zlib.crc32(_np.ascontiguousarray(_np.round(h * 255).astype(_np.uint8)).tobytes()))
    x = _noise(rng, c.shape[:2]); x = nd.gaussian_filter(x, 0.6, mode="wrap") - nd.gaussian_filter(x, 2.0, mode="wrap"); x /= x.std() + 1e-9
    c = c * (1.0 + float(os.environ.get("HD_NAP", "0.025")) * x)[..., None]
    return np.clip(c, 0, 1), 1.0 - share


def face(orig, model, k, wrap=False):
    """Faces and hands, from the heavy model, which the player finds good on them: in register (align), the original's shading over
    one texel put back (its colours too: an iris stays its colour), and the geometry held: the base where an outline is not the
    original's or a small shape is drawn as another (conform with the shape test: the eye's white stays off the lower lid's
    highlight). Returns (picture, share from the base)."""
    model, _ = align(orig, model, k); b = base(orig, k, wrap)       # (align_local tried here 2026-11-30: it did not square the bar
                                                                    # shelf's kettle and made the frame's inner edge wobble: not used)
    res = orig - reduce(model, k); res = np.stack([nd.gaussian_filter(res[..., i], 1.0, mode="nearest") for i in range(3)], -1)
    return conform(orig, np.clip(model + enlarge(res, k), 0, 1), k, wrap, b, 80, float(os.environ.get("HD_SHAPE", "0.6")))


FIT_LOG = []      # what each "fit" rectangle found: (texture, rectangle, shear, dx, dy), texels
OVERRIDES = os.path.join(os.path.dirname(os.path.abspath(__file__)), "../src/materials/ds9-hd-overrides.txt")
_overrides = None


def overrides(name):
    """The hand-kept places of a texture where the original's own form is kept (src/materials/ds9-hd-overrides.txt): small glyphs
    and labels, a few texels across, that a model redraws as another figure while every test at the original's resolution passes
    (the crate's hook drawn as a "U"). -> [(x0, y0, x1, y1, share of the base)], in the original's texels."""
    global _overrides
    if _overrides is None:
        _overrides = {}
        if os.path.exists(OVERRIDES):
            for l in open(OVERRIDES, encoding="utf-8"):
                t = l.split("#")[0].split()
                if len(t) >= 5: _overrides.setdefault(t[0].lower(), []).append(tuple(float(x) for x in t[1:5]) + (float(t[5]) if len(t) > 5 else 1.0, t[6] if len(t) > 6 else "base"))
    return _overrides.get(name.lower(), [])


def apply_overrides(pic, base_pic, k, name, pad=0):
    """pic with the listed rectangles of the texture `name` taken from base_pic (their share of it), feathered over a texel; pad: the
    texels of border both pictures carry. -> (picture, number of rectangles)."""
    rects = overrides(name)
    if not rects: return pic, 0
    for x0, y0, x1, y1, share, md in rects:
        if md != "fit": continue
        # "fit": the picture's own drawing kept, moved and sheared inside the rectangle by the little that makes it sit on the
        # original best (a thing the model drew leaning or a fraction of a texel off): shift up to 0.75 texels each way, shear up to
        # 0.08 texels sideways per texel of height, both pictures' brightness smoothed alike (half a texel) and compared.
        m = int(1.5 * k); ya, yb, xa, xb = int((y0 + pad) * k) - m, int((y1 + pad) * k) + m, int((x0 + pad) * k) - m, int((x1 + pad) * k) + m
        ya, xa = max(ya, 0), max(xa, 0); P = pic[ya:yb, xa:xb]; B = nd.gaussian_filter(base_pic[ya:yb, xa:xb] @ LUMA, k * 0.5); A = nd.gaussian_filter(P @ LUMA, k * 0.5)
        Y, X = np.mgrid[0:P.shape[0], 0:P.shape[1]].astype(np.float32); yc = P.shape[0] / 2.0; best = (1e9, 0.0, 0.0, 0.0)
        for sh in _np.arange(-0.08, 0.081, 0.01):
            for dx in _np.arange(-0.75, 0.751, 0.125):
                for dy in (-0.25, 0.0, 0.25):
                    e = float(np.abs(nd.map_coordinates(A, [Y + dy * k, X + dx * k + sh * (Y - yc)], order=1, mode="nearest") - B)[m:-m, m:-m].mean())
                    if e < best[0] - 1e-7: best = (e, float(sh), float(dx), float(dy))
        _, sh, dx, dy = best
        if sh or dx or dy:
            Wd = np.stack([nd.map_coordinates(P[..., c], [Y + dy * k, X + dx * k + sh * (Y - yc)], order=3, mode="nearest") for c in range(3)], -1)
            w = np.zeros(P.shape[:2], np.float32); w[m:-m, m:-m] = share; w = nd.gaussian_filter(w, k * 0.5)[..., None]
            pic = pic.copy(); pic[ya:yb, xa:xb] = P * (1 - w) + Wd * w
        FIT_LOG.append((name, (x0, y0, x1, y1), sh, dx, dy))
    for x0, y0, x1, y1, share, md in rects:
        if md not in ("rows", "mirrorx", "regular", "bars", "hedge"): continue
        ya, yb, xa, xb = int((y0 + pad) * k), int((y1 + pad) * k), int((x0 + pad) * k), int((x1 + pad) * k); P = pic[ya:yb, xa:xb]
        if md == "rows":            # bars and bands that run straight across: each row of the rectangle one colour (its mean): perfectly even, level
            Q = np.broadcast_to(P.mean(1, keepdims=True), P.shape)
        elif md == "mirrorx":       # a thing that is left/right symmetrical in the original: the mean of the drawing and its mirror image
            Q = (P + P[:, ::-1]) / 2
        else:                       # "regular": a row of like things (a grate's bars, a row of slots): the spacing is measured on the faithful
            # enlargement (the strongest repeat of its mean row, from 1.5 texels up to a third of the width) and every one is drawn
            # as the mean of itself and its two neighbours on each side: all alike, evenly spaced
            prof = (base_pic[ya:yb, xa:xb] @ LUMA).mean(0); prof = prof - prof.mean(); n = len(prof); best = (0.0, 0)
            for lag in range(int(1.5 * k), max(int(1.5 * k) + 1, n // 3)):
                c = float((prof[:-lag] * prof[lag:]).mean() / (prof.var() + 1e-9))
                if c > best[0]: best = (c, lag)
            lag = best[1]; Q = P
            if lag and best[0] > 0.3:
                wts = {0: 1.0, 1: 0.8, -1: 0.8, 2: 0.5, -2: 0.5}; Q = sum(w * np.roll(P, j * lag, 1) for j, w in wts.items()) / sum(wts.values())
            FIT_LOG.append((name, (x0, y0, x1, y1), "regular: every %.2f texels, likeness %.2f" % (lag / k, best[0])))
        if md == "hedge":
            # a level edge that upright bars (or anything else) meet, made straight: the rectangle brackets the edge. The edge's
            # height is where the rows' mean brightness changes most; the side whose rows are even along x (the frame) gets each
            # row's mean, the other side (the bars) each column's colour from the rectangle's far row, carried up to the edge:
            # every bar ends on one straight line, and nothing else of the bars changes.
            PL = P @ LUMA; rm = PL.mean(1); ye = int(np.argmax(np.abs(np.diff(nd.gaussian_filter1d(rm, k * 0.25))))) + 1
            ye = min(max(ye, 1), P.shape[0] - 1); top_even = np.abs(np.diff(PL[:ye], axis=1)).mean() < np.abs(np.diff(PL[ye:], axis=1)).mean(); Q = P.copy()      # (bars change from texel to texel; a frame with a mark or two does not)
            if top_even: Q[:ye] = P[:ye].mean(1, keepdims=True); Q[ye:] = P[-1][None]
            else: Q[ye:] = P[ye:].mean(1, keepdims=True); Q[:ye] = P[0][None]
            a1 = max(1, k // 4)                                  # the edge itself a quarter of a texel wide: firm, not jagged
            Q = np.stack([nd.gaussian_filter1d(Q[..., c], a1 * 0.5, axis=0) for c in range(3)], -1)
            FIT_LOG.append((name, (x0, y0, x1, y1), "hedge: the edge %.2f texels below the rectangle's top, the even side %s" % (ye / k, "above" if top_even else "below")))
        if md == "bars":
            # a grate: upright bars with straight sides and square ends. The band is rebuilt from two profiles: one across (the
            # bars, made all alike and evenly spaced as "regular" does) and one down (where the bars begin and end), each made
            # steep (twice pushed toward the darkest and lightest within 1.5 texels around, a smooth step): every bar the same
            # rectangle. Colour by channel, the band's own.
            def steep(p):
                r = max(1, int(k * 1.5))
                for _ in range(2):
                    lo, hi = nd.minimum_filter1d(p, 2 * r + 1, axis=0), nd.maximum_filter1d(p, 2 * r + 1, axis=0); t = np.clip((p - lo) / np.maximum(hi - lo, 1e-4), 0, 1)
                    p = np.where(hi - lo > 0.04, lo + (hi - lo) * (t * t * (3 - 2 * t)), p)
                return p
            prof = (base_pic[ya:yb, xa:xb] @ LUMA).mean(0); prof = prof - prof.mean(); n = len(prof); best = (0.0, 0)
            for lag in range(int(1.5 * k), max(int(1.5 * k) + 1, n // 3)):
                c = float((prof[:-lag] * prof[lag:]).mean() / (prof.var() + 1e-9))
                if c > best[0]: best = (c, lag)
            PL = P @ LUMA; across = PL.mean(0)                    # brightness only: one profile across, one down
            if best[1] and best[0] > 0.3: across = sum(wt * np.roll(across, j * best[1], 0) for j, wt in {0: 1.0, 1: 0.8, -1: 0.8, 2: 0.5, -2: 0.5}.items()) / 3.6
            down = PL.mean(1); across, down = steep(across), steep(down)
            ta = np.clip((across - across.min()) / max(across.max() - across.min(), 1e-4), 0, 1); td = np.clip((down - down.min()) / max(down.max() - down.min(), 1e-4), 0, 1)
            ta, td = np.clip((ta - 0.5) * 3 + 0.5, 0, 1), np.clip((td - 0.5) * 3 + 0.5, 0, 1)      # every bar as light as the next, edges a third as wide
            # the band's own two colours: its darkest and its lightest (the means of the darkest and the lightest tenth of it)
            # (colours of the faithful enlargement: the model's bars were dimmer than the original's)
            flat = base_pic[ya:yb, xa:xb].reshape(-1, 3); o = np.argsort(flat @ LUMA); n10 = max(1, len(o) // 10); lo, hi = flat[o[:n10]].mean(0), flat[o[-n10:]].mean(0)
            Q = lo + (hi - lo) * (td[:, None] * ta[None, :])[..., None]
            FIT_LOG.append((name, (x0, y0, x1, y1), "bars: every %.2f texels, likeness %.2f" % (best[1] / k, best[0])))
        w = np.zeros(P.shape[:2], np.float32); f = max(1, int(k * 0.5)); w[:] = share
        if P.shape[0] > 4 * f: w[:f] *= ((np.arange(f) + 0.5) / f)[:, None]; w[-f:] *= ((np.arange(f) + 0.5) / f)[::-1, None]      # soft above and below
        fx = int(k * 2)                                      # and at the sides, over two texels, unless the rectangle is the picture's whole width
        if md == "rows" and P.shape[1] > 4 * fx and (xb - xa) < pic.shape[1] - 2 * pad * k: w[:, :fx] *= ((np.arange(fx) + 0.5) / fx)[None, :]; w[:, -fx:] *= ((np.arange(fx) + 0.5) / fx)[None, ::-1]
        pic = pic.copy(); pic[ya:yb, xa:xb] = P * (1 - w[..., None]) + Q * w[..., None]
    crisp = None
    for mode in ("base", "crisp", "firm"):
        w = np.zeros(pic.shape[:2], np.float32)
        for x0, y0, x1, y1, share, md in rects:
            if md != mode: continue
            m = np.zeros_like(w); m[int((y0 + pad) * k):int((y1 + pad) * k), int((x0 + pad) * k):int((x1 + pad) * k)] = share; w = np.maximum(w, m)
        if not w.any(): continue
        src = base_pic
        if mode != "base":                                   # the original's own shapes with their outlines made firm: the base sharpened
            lo = nd.minimum_filter(base_pic, size=(2 * k + 1, 2 * k + 1, 1)); hi = nd.maximum_filter(base_pic, size=(2 * k + 1, 2 * k + 1, 1)); src = base_pic
            # twice (over 0.6 and 0.3 texels), held between its neighbourhood's darkest and lightest. "crisp": strongly (small flat marks);
            # "firm": mildly (a thing with shading and grain of its own, which the strong one turns blotchy)
            for sg, am in ((k * 0.6, 1.2 if mode == "crisp" else 0.5), (k * 0.3, 0.8 if mode == "crisp" else 0.25)): src = np.clip(src + am * (src - nd.gaussian_filter(src, (sg, sg, 0))), lo, hi)
        w = nd.gaussian_filter(w, k * 0.5)[..., None]; pic = pic * (1 - w) + src * w
    return pic, len(rects)


def tighten(u, k, length=2.0, with_mask=False):
    """Straight lines AND curves tightened, corners kept. Each point of a line is averaged with the points before and after it
    along the line, the path following the line's own direction step by step (so it bends with a curve: a bottle's shoulder, a
    ring), over `length` texels each way. Only where there is one direction at the point (coherence of the structure tensor over
    0.6 texels): at a corner two directions meet, coherence falls and nothing is averaged, so corners stay as sharp as they are.
    Only on the line itself (the fine gradient), not on the grain beside it."""
    L = u @ LUMA; gx = nd.gaussian_filter(L, k * 0.35, order=(0, 1)); gy = nd.gaussian_filter(L, k * 0.35, order=(1, 0))
    jxx, jyy, jxy = (nd.gaussian_filter(v, k * 0.6) for v in (gx * gx, gy * gy, gx * gy))
    tr = jxx + jyy; coh = np.sqrt((jxx - jyy) ** 2 + 4 * jxy * jxy) / (tr + 1e-12)
    fine = nd.gaussian_filter(np.hypot(gx, gy), k * 0.25)
    w = np.clip((coh - 0.55) / 0.25, 0, 1) * np.clip(fine / (np.percentile(fine, 95) * 0.5 + 1e-9), 0, 1)
    w = nd.minimum_filter(w, int(k * 0.75) | 1)                                       # and not within a third of a texel of a corner
    w = nd.gaussian_filter(w, k * 0.25).astype(np.float32)[..., None]
    th = 0.5 * np.arctan2(2 * jxy, jxx - jyy) + np.pi / 2; tx, ty = np.cos(th).astype(np.float32), np.sin(th).astype(np.float32)
    H, W = L.shape; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32); acc = u.copy(); tot = 1.0
    step = k * 0.25; n = max(1, int(round(length / 0.25)))
    for sign in (1.0, -1.0):
        py, px = yy.copy(), xx.copy(); dy, dx = ty * sign, tx * sign
        for i in range(1, n + 1):
            py += dy * step; px += dx * step
            ny = nd.map_coordinates(ty, [py, px], order=1, mode="nearest"); nx = nd.map_coordinates(tx, [py, px], order=1, mode="nearest")
            flip = np.where(ny * dy + nx * dx < 0, -1.0, 1.0).astype(np.float32); dy, dx = ny * flip, nx * flip       # the direction field has no sign
            g = float(np.exp(-0.5 * (i / (n * 0.6)) ** 2)); tot += g
            for c in range(3): acc[..., c] += g * nd.map_coordinates(u[..., c], [py, px], order=1, mode="nearest")
    out = u + w * (acc / tot - u)
    return (out, w) if with_mask else out


def detailed(orig, model, k, wrap=True):
    """Pictures of many small things (a shelf of bottles, a console's parts): the heavy model under the tight gate (face's: in
    register, the original's shading and colours over one texel, the base where an outline or a small shape is not the original's),
    then lines and curves tightened with the corners kept (tighten). Returns (picture, share from the base)."""
    c, took = face(orig, model, k, wrap)
    return np.clip(tighten(c, k), 0, 1), took


def align_local(orig, model, k, reach=1.5, window=1.5):
    """A model's picture pulled back onto the original part by part. A model may draw a thing a fraction of a texel off, or leaning
    (the bar shelf's red kettle leaned to the right): too little for the outline test, enough to see. The displacement of the
    model's picture against the original is estimated everywhere (both at up to 4x, smoothed alike; Lucas-Kanade over a window of
    `window` texels, three rounds, at most `reach` texels) and undone by resampling. Returns (picture, mean displacement undone, texels)."""
    from PIL import Image
    q = min(k, 4); h, w = orig.shape[:2]
    a = nd.gaussian_filter(_resize(orig @ LUMA, (w * q, h * q), Image.LANCZOS), 2.0)
    b0 = nd.gaussian_filter(reduce(model, k // q) @ LUMA, 2.0); H, W = a.shape; yy, xx = np.mgrid[0:H, 0:W].astype(np.float32)
    fy = np.zeros((H, W), np.float32); fx = np.zeros((H, W), np.float32); S = window * q
    for _ in range(3):
        b = nd.map_coordinates(b0, [yy + fy, xx + fx], order=1, mode="nearest")
        iy, ix = nd.sobel(b, 0) / 8.0, nd.sobel(b, 1) / 8.0; it = b - a
        sxx, syy, sxy, sxt, syt = (nd.gaussian_filter(v, S) for v in (ix * ix, iy * iy, ix * iy, ix * it, iy * it))
        # damped: along a bare edge (a kettle's side) only the move across the edge can be known, and that one is taken; the move
        # along it stays zero. (Leaving bare edges alone, the first form, left the kettle leaning: its sides are bare edges.)
        lam = float(np.percentile(sxx + syy, 70)) * 0.03 + 1e-12; axx, ayy = sxx + lam, syy + lam; det = axx * ayy - sxy * sxy
        dx = -(ayy * sxt - sxy * syt) / det; dy = -(axx * syt - sxy * sxt) / det
        trust = np.clip((sxx + syy) / (lam * 8), 0, 1)                                                      # nothing to hold on to: no move
        fx = np.clip(nd.gaussian_filter(fx + dx * trust, S * 0.5), -reach * q, reach * q).astype(np.float32)
        fy = np.clip(nd.gaussian_filter(fy + dy * trust, S * 0.5), -reach * q, reach * q).astype(np.float32)
    z = k // q
    if z > 1: fy = nd.zoom(fy, z, order=1) * z; fx = nd.zoom(fx, z, order=1) * z
    Y, X = np.mgrid[0:model.shape[0], 0:model.shape[1]].astype(np.float32)
    out = np.stack([nd.map_coordinates(model[..., c], [Y + fy, X + fx], order=3, mode="nearest") for c in range(3)], -1)
    return out, float(np.hypot(fy, fx).mean() / k)


# the recipe per material class, for the heavy model's pictures (docs/TEXTURE_DETAIL.md: the player's verdicts by material, 2026-11-30)
RECIPE = {"skin": "face", "hide": "face",
          "metal": "hard_surface", "painted": "hard_surface", "plastic": "hard_surface", "glass": "hard_surface",
          "stone": "rough_surface", "rock": "rough_surface", "marble": "rough_surface", "ground": "rough_surface", "wood": "rough_surface",
          "plant": "rough_surface", "fabric": "rough_surface", "organic": "rough_surface",
          "graphic": "detailed", "none": "detailed", "carpet": "plush"}


def recipe_for(kind): return RECIPE.get(kind, "detailed")
