#!/usr/bin/env python3
"""DS9 The Fallen materials: normal maps and reflection values for the level textures and the mesh skins, generated from the
player's own install. (After tools/gen_materials.py; the same machinery: tools/material_maps.py, tools/bcn.py.)

  gen_materials.py list     [--game DIR] [--meshes]            the level textures (every map's Texture imports, from textures/*.utx
                                                               and the script packages); --meshes: the mesh skins (the Skins
                                                               groups and SKIN_EXTRA of the script packages)
  gen_materials.py classes  [--game DIR] [--meshes]            each texture's class (listed, or identified: marked '?')
  gen_materials.py sheets   <outdir> [--game DIR] [--unlisted] [--meshes]
                                                               contact sheets (12 x 10, index, name, predicted class) for
                                                               identifying by eye
  gen_materials.py train    [--game DIR]                       features of the listed textures -> the fallback's table (committed)
  gen_materials.py generate [--game DIR] [--out DIR] [--only SUBSTR] [--jobs N] [--hd WORK]
                                                               the packages and the table (default build/ds9/materials)

Identification: src/materials/ds9-materials.txt names the class of every texture above, identified by eye from
`sheets`; a level texture it does not list (a custom map's) is identified from 17 colour and structure statistics, the 9 nearest
listed textures voting (ds9-features.json, made by `train`; until there is one, Klingon Honor Guard's table). Mesh skins only ever
from the list: unlisted ones get none, and so do skins (faces and hands: a normal map made from a face's painted shading greys
the skin and leaves blotches; DS9Materials.h skips skin lines of older tables too). The class picks a preset (tools/material_maps.py) and the normal map is derived from the
texture and written as DXT5 (x in alpha, y in green for the patched XOpenGLDrv and NabGpuDrv; the full normal in red/green/blue
for a stock XOpenGLDrv).

Output: <out>/NabNrm_<P>.u per texture package P that has any (written here, no ucc: 469e's layout, BC3 in CompMips with a flat
P8 fallback) and <out>/DS9Materials.txt, the table DS9Layout reads (src/native/DS9Native/DS9Materials.h), one line per texture:
    Package.Group.Name=NabNrm_Package.Group.Name;<reflection>;<gloss>;<metal tint>;<class>
Made from the player's game data: built locally, never committed or published.
"""
import argparse, collections, concurrent.futures, itertools, json, os, re, shutil, struct, subprocess, sys, tempfile
HERE = os.path.dirname(os.path.abspath(__file__))
GAME_FOLDER = os.path.dirname(HERE)
root = os.path.dirname(os.path.dirname(GAME_FOLDER))
if not os.path.exists(os.path.join(root, "tools/uepkg.py")): root = GAME_FOLDER          # the release repository and the Kit are flat
sys.path.insert(0, os.path.join(root, "tools"))
import numpy as np
from PIL import Image
from scipy import ndimage as nd
import uepkg, uepkg_assets, bcn, material_maps as mm

LIST = os.path.join(GAME_FOLDER, "src/materials/ds9-materials.txt")
FEATURES = os.path.join(GAME_FOLDER, "src/materials/ds9-features.json")
FEATURES_KHG = os.path.join(root, "src/materials/khg-features.json")
# packages that are not lit surfaces (effects, fonts, skies, the editor's, pictures)
EXCLUDE_PKG = re.compile(r"(?i)fx\d*$|sky|effects|palettes|fonts?$|editor|edithelp|logos|objectives|enviro|liquid|force|dolly|wete|^engine$|^uwindow$|^umenu$")
EXCLUDE_GROUP = re.compile(r"(?i)^(hud|icons?|ds9_icons|smoke|effects|.*font|explo)")
CLASSES = ["stone", "marble", "rock", "ground", "wood", "metal", "glass", "fabric", "organic", "hide", "plant", "graphic", "painted", "plastic", "skin", "none"]
# the script packages whose Skins groups are mesh skins; SKIN_EXTRA: ungrouped or differently grouped ones worth a map
MESH_PACKAGES = ["PLYR", "PAWNAI", "DS9", "FED", "BAJ", "CARD", "ARD", "JER", "SR3", "LOCKNKEY", "EXPLO", "Shared"]
# DS9's art: painted panel lines on clean panels; metal as Unreal Gold's, a little less glossy
TUNING = {"metal": {"spec": 0.45, "gloss": 32},
          "stone": {"strength": 1.8, "tilt_cap": 0.45, "macro": 0.3},      # Bajor's mottled plaster and carved stone: at the preset's 3.0 it looked molten
          "marble": {"strength": 0.9}, "fabric": {"strength": 0.8}, "hide": {"strength": 1.2}}


def default_game():
    return os.environ.get("DS9_GAME_DIR") or os.path.expanduser("~/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen")


def find_ci(folder, name):
    for f in os.listdir(folder):
        if f.lower() == name.lower(): return os.path.join(folder, f)
    return None


def package_files(game):
    """{lower package name: path}: textures/*.utx and system/*.u (a .u wins over a .utx of the same name, as the engine loads it)."""
    out = {}
    for d, ext in (("textures", ".utx"), ("system", ".u")):
        folder = find_ci(game, d)
        for f in sorted(os.listdir(folder)):
            if f.lower().endswith(ext): out[os.path.splitext(f)[0].lower()] = os.path.join(folder, f)
    return out


def map_files(game):
    folder = find_ci(game, "maps")
    return sorted(os.path.join(folder, f) for f in os.listdir(folder) if f.lower().endswith((".dsm", ".unr")))


def full_name(p, im):
    parts = [im["name"]]; o = im["package"]
    while o < 0:
        x = p.imports[-o - 1]; parts.append(x["name"]); o = x["package"]
    return ".".join(reversed(parts))


def wanted(n):
    t = n.split(".")
    return len(t) > 1 and not EXCLUDE_PKG.search(t[0]) and not (len(t) > 2 and EXCLUDE_GROUP.search(t[1]))


def level_textures(game):
    """{lower name: (Package.Group.Name, package path)} for every plain Texture a map imports, its package spelled as its file."""
    files = package_files(game); out = {}
    for f in map_files(game):
        try: p = uepkg.Package(f)
        except uepkg.PackageError as e: print(f"note: {os.path.basename(f)}: {e}", file=sys.stderr); continue
        for im in p.imports:
            if im["class_name"] != "Texture": continue
            n = full_name(p, im); pk = n.split(".")[0]
            if pk.lower() not in files or not wanted(n): continue
            path = files[pk.lower()]; n = os.path.splitext(os.path.basename(path))[0] + n[len(pk):]
            out.setdefault(n.lower(), (n, path))
    return dict(sorted(out.items()))


def mesh_textures(game):
    files = package_files(game); out = {}
    for pk in MESH_PACKAGES:
        path = files.get(pk.lower())
        if not path: continue
        pk = os.path.splitext(os.path.basename(path))[0]
        for p, ex, k, n in uepkg_assets.objects(path, {"Texture"}):
            if re.match(r"(?i)skins?(\.|$)", n) and "." in n: out.setdefault((pk + "." + n).lower(), (pk + "." + n, path))
    return dict(sorted(out.items()))


def read_list(path=LIST):
    out = {}
    if not os.path.exists(path): return out
    for l in open(path, encoding="utf-8"):
        l = l.split("#")[0].strip()
        if not l: continue
        t = l.split(); opts = {}
        for x in t[2:]:
            k, _, v = x.partition("="); opts[k.lower()] = v
        if t[1] not in CLASSES: sys.exit(f"{path}: unknown class {t[1]} for {t[0]}")
        out[t[0].lower()] = (t[1], opts)
    return out


def textures_with_images(game, only=None, meshes=False):
    tex = mesh_textures(game) if meshes else level_textures(game); bypkg = collections.defaultdict(dict)
    if meshes:                                          # a skin a map uses on a surface too is already among the level textures
        lv = level_textures(game); tex = {k: v for k, v in tex.items() if k not in lv}
    for n, path in tex.values():
        if not only or only.lower() in n.lower(): bypkg[path][n.split(".", 1)[1].lower()] = n
    for path, names in sorted(bypkg.items()):
        for p, ex, k, n in uepkg_assets.objects(path, {"Texture"}):
            full = names.pop(n.lower(), None)
            if not full: continue
            try: t = uepkg_assets.texture_image(p, ex)
            except Exception: t = None
            if t is None: print(f"skip {full}: not an 8-bit texture", file=sys.stderr); continue
            us, vs, data, pal = t
            img = Image.frombytes("P", (us, vs), bytes(data)); img.putpalette([c for rgb in pal for c in rgb])
            yield full, img
        for n in names.values(): print(f"skip {n}: not in {os.path.basename(path)}", file=sys.stderr)


# --- identification fallback (as Unreal Gold's) ----------------------------------------------------------------------------------

def features(img):
    small = img.convert("RGB").resize((min(128, img.width), min(128, img.height)))
    a = np.asarray(small, np.float32) / 255; hsv = np.asarray(small.convert("HSV"), np.float32) / 255
    L = a @ mm.LUMA; h, s, v = hsv[..., 0], hsv[..., 1], hsv[..., 2]
    gx = nd.sobel(L, 1, mode="wrap"); gy = nd.sobel(L, 0, mode="wrap")
    jxx, jyy, jxy = (nd.gaussian_filter(x, 2, mode="wrap") for x in (gx * gx, gy * gy, gx * gy))
    coh = np.sqrt((jxx - jyy) ** 2 + 4 * jxy ** 2) / (jxx + jyy + 1e-6)
    hp = L - nd.gaussian_filter(L, 1.2, mode="wrap"); mid = L - nd.gaussian_filter(L, 6, mode="wrap")
    cs = s > 0.2; hc = np.cos(2 * np.pi * h); hs = np.sin(2 * np.pi * h)
    return [float(x) for x in (
        np.median(L), np.percentile(L, 95), np.percentile(L, 5), np.median(s), (hc * s).mean(), (hs * s).mean(),
        (cs & (h > 0.03) & (h < 0.14) & (v > 0.15)).mean(), (cs & (h > 0.18) & (h < 0.45)).mean(), (cs & (h > 0.5) & (h < 0.72)).mean(),
        np.median(np.abs(hp)), np.median(np.abs(mid)), np.median(coh), (L > 0.85).mean(), (L < 0.06).mean(), ((s > 0.6) & (v > 0.6)).mean(),
        np.std(L), np.mean(np.abs(gx) > np.abs(gy) * 2) - np.mean(np.abs(gy) > np.abs(gx) * 2))]


class Identifier:
    K = 9

    def __init__(self):
        d = json.load(open(FEATURES if os.path.exists(FEATURES) else FEATURES_KHG))
        self.mu = np.array(d["mean"]); self.sd = np.array(d["sd"])
        self.cls = np.array([r[0] for r in d["rows"]])
        self.Z = (np.array([r[2:] for r in d["rows"]]) - self.mu) / self.sd
        c = np.array([(self.cls == k).sum() for k in CLASSES]) + 1.0; self.prior = np.log(c / c.sum())

    def __call__(self, img):
        z = (np.array(features(img)) - self.mu) / self.sd
        nn = np.argsort(((self.Z - z) ** 2).sum(1))[:self.K]
        votes = np.array([(self.cls[nn] == k).sum() for k in CLASSES]) + 0.5
        return CLASSES[int(np.argmax(np.log(votes / self.K) + self.prior))]


def train(game):
    listed = read_list(); rows = []
    for n, img in textures_with_images(game):
        if n.lower() in listed: rows.append([listed[n.lower()][0], ""] + [round(x, 5) for x in features(img)])
    X = np.array([r[2:] for r in rows])
    json.dump({"note": "colour/structure statistics of the listed DS9 The Fallen level textures (gen_materials.py train): the identification fallback",
               "mean": X.mean(0).round(5).tolist(), "sd": (X.std(0) + 1e-9).round(5).tolist(), "rows": rows},
              open(FEATURES, "w"), separators=(",", ":"))
    print(f"{len(rows)} textures -> {FEATURES}")


def identify(listed, ident, name, img, mesh=False):
    if name.lower() in listed: return listed[name.lower()][0], listed[name.lower()][1], True
    if mesh: return "none", {}, False
    return ident(img), {}, False


# --- outputs --------------------------------------------------------------------------------------------------------------

def material(kind, opts, img):
    m = mm.preset(kind) if kind in mm.PRESETS else mm.preset("painted")
    for k, v in TUNING.get(kind, {}).items(): setattr(m, k, v)
    if kind == "stone":
        rough = mm.features(img)["rough"]; smooth = float(np.clip(1.0 - (rough - 0.017) / 0.04, 0.0, 1.0))
        m.spec, m.gloss = 0.08 + 0.40 * smooth, 12 + 32 * smooth
    for k in ("strength", "spec", "gloss", "metal"):
        if k in opts: setattr(m, k, float(opts[k]))
    if opts.get("mortar") == "light": m.mortar = True
    elif "mortar" in opts: sys.exit(f"mortar={opts['mortar']}: only mortar=light is known")
    return m


def make_one(job):
    name, img, kind, opts = job[:4]; hd = job[4] if len(job) > 4 else None
    m = material(kind, opts, img)
    up = 2 if img.width * img.height <= 128 * 128 else 1
    if hd and not m.mortar:
        # From the larger picture (tools/gen_hd.py: <work>/recipe4/<id>.png, 4x): the relief follows what is drawn there (firm edges,
        # redrawn rough detail), at twice the original's size for every texture. The preset's strengths, blur and cap stay in the
        # original's texel units: normal_field's enlargement of the original's brightness is replaced by the larger picture's,
        # reduced to 2x; nothing else of it changes. (Light mortar joints: the original's, their height is made from it.)
        up = 2; big = np.asarray(Image.open(hd).convert("RGB"), np.float32) / 255; q = big.shape[0] // (img.height * up)
        if q >= 1 and big.shape[0] == img.height * up * q and big.shape[1] == img.width * up * q:
            hl = big.reshape(img.height * up, q, img.width * up, q, 3).mean((1, 3)) @ mm.LUMA; keep = mm._wrap_resize
            mm._wrap_resize = lambda h, u: hl if (u == up and h.shape == (img.height, img.width)) else keep(h, u)
            try: nx, ny = mm.normal_field(img, m, up)
            finally: mm._wrap_resize = keep
            # as much relief as before: the larger pictures are cleaner (less grain, thinner lines), and their maps came out with
            # 0.5 to 0.9 of the tilt of the maps made from the originals, which the player had judged good. The new map is scaled to
            # the old one's mean tilt (at most doubled), then held to the preset's cap again.
            ox, oy = mm.normal_field(img, m, 1); told, tnew = float(np.hypot(ox, oy).mean()), float(np.hypot(nx, ny).mean())
            if tnew > 1e-5 and told > tnew:
                g = min(told / tnew, 2.0); nx, ny = nx * g, ny * g
                if m.tilt_cap > 0:
                    t = np.sqrt(nx * nx + ny * ny) + 1e-9; fcap = np.where(t > m.tilt_cap, m.tilt_cap / t, 1.0); nx, ny = (nx * fcap).astype(np.float32), (ny * fcap).astype(np.float32)
            return name, nx.shape[1], nx.shape[0], bcn.normal_mips(nx, ny, rgb=True), (m.spec, m.gloss, m.metal, m.kind)
    nx, ny = mm.normal_field(img, m, up)
    return name, nx.shape[1], nx.shape[0], bcn.normal_mips(nx, ny, rgb=True), (m.spec, m.gloss, m.metal, m.kind)


def ci(v):                                              # compact index
    neg, v = v < 0, abs(v); out = bytearray(); b = (0x80 if neg else 0) | (v & 0x3F); v >>= 6
    if v: b |= 0x40
    out.append(b)
    while v:
        b = v & 0x7F; v >>= 7
        if v: b |= 0x80
        out.append(b)
    return bytes(out)


def write_package(path, textures):
    """A texture-only package in the layout 469e's UCC gives imported DXT5 textures (measured on NAB RePumped's NabNrm packages;
    the writer is UE1 Materials Editor's): version 69, Mips = a P8 fallback down to 1x1 (here a flat normal at an eighth of the size,
    every texel index 0: the engine scales to whichever it uses) with its Palette export, bHasComp, CompFormat = 7 (TEXF_BC3), the BC3 levels in CompMips. textures: [(group, name, w, h, mips)]"""
    names, idx = [], {}

    def nm(s):
        if s.lower() not in idx: idx[s.lower()] = len(names); names.append(s)
        return idx[s.lower()]
    nm("None"); nm(os.path.splitext(os.path.basename(path))[0])
    imports = []

    def imp(cp, cn, outer, n): imports.append((nm(cp), nm(cn), outer, nm(n))); return -len(imports)
    eng = imp("Core", "Package", 0, "Engine"); core = imp("Core", "Package", 0, "Core")
    i_tex = imp("Core", "Class", eng, "Texture"); i_pkg = imp("Core", "Class", core, "Package"); i_pal = imp("Core", "Class", eng, "Palette")
    exports, groups = [], {}

    def group_ref(g):
        if not g: return 0
        if g.lower() not in groups:
            parent, _, leaf = g.rpartition("."); outer = group_ref(parent)
            exports.append(dict(cls=i_pkg, outer=outer, name=nm(leaf), flags=0x70004, data=ci(nm("None")))); groups[g.lower()] = len(exports)
        return groups[g.lower()]

    def mip_array(mips, start):
        out = bytearray(ci(len(mips)))
        for data, w, h in mips:
            size = ci(len(data)); end = start + len(out) + 4 + len(size) + len(data)
            out += struct.pack("<i", end) + size + data + struct.pack("<iiBB", w, h, w.bit_length() - 1, h.bit_length() - 1)
        return bytes(out)
    for g, *_ in textures: group_ref(g)
    for g, n, w, h, mips, *fx in textures:                                             # fx: the CompMips format (default BC3)
        outer = group_ref(g)
        exports.append(dict(cls=i_pal, outer=outer, name=nm(n + "Pal"), flags=0x70000, data=ci(nm("None")) + ci(256) + bytes((128, 128, 255, 0)) * 256))
        fw, fh = max(w // 8, 1), max(h // 8, 1); props = b""
        for pn, kind, v in (("bHasComp", "bool", 1), ("CompFormat", "byte", fx[0] if fx else 7), ("Palette", "obj", len(exports)), ("USize", "int", fw), ("VSize", "int", fh),
                            ("UClamp", "int", fw), ("VClamp", "int", fh), ("UBits", "byte", fw.bit_length() - 1), ("VBits", "byte", fh.bit_length() - 1)):
            props += ci(nm(pn))
            if kind == "bool": props += b"\x83"
            elif kind == "byte": props += bytes((1, v))
            elif kind == "int": props += b"\x22" + struct.pack("<i", v)
            else:
                ref = ci(v); code = {1: 0, 2: 1, 4: 2}.get(len(ref))
                props += (bytes((0x55, len(ref))) if code is None else bytes((0x05 | (code << 4),))) + ref
        props += ci(nm("None"))

        def body(off, props=props, w=w, h=h, mips=mips):
            p8, bc, (a, b) = [], [], (max(w // 8, 1), max(h // 8, 1))
            while True:
                p8.append((bytes(a * b), a, b))
                if a == b == 1: break
                a, b = max(a // 2, 1), max(b // 2, 1)
            a, b = w, h
            for d in mips: bc.append((d, a, b)); a, b = max(a // 2, 1), max(b // 2, 1)
            first = mip_array(p8, off + len(props))
            return props + first + mip_array(bc, off + len(props) + len(first))
        exports.append(dict(cls=i_tex, outer=outer, name=nm(n), flags=0xF0004, data=body))
    blob = b""
    for n in names: e = n.encode("latin-1") + b"\0"; blob += ci(len(e)) + e + struct.pack("<I", 0x70010)
    pos = 64 + len(blob); tmp = path + ".tmp"
    with open(tmp, "wb") as f:
        f.seek(64); f.write(blob)
        for e in exports:
            d = e["data"](pos) if callable(e["data"]) else e["data"]
            e["off"], e["size"] = pos, len(d); f.write(d); pos += len(d)
        ib = b"".join(ci(a) + ci(b) + struct.pack("<i", o) + ci(n) for a, b, o, n in imports)
        xb = b"".join(ci(e["cls"]) + ci(0) + struct.pack("<i", e["outer"]) + ci(e["name"]) + struct.pack("<I", e["flags"]) + ci(e["size"]) + ci(e["off"]) for e in exports)
        f.write(ib); f.write(xb); f.seek(0)
        import hashlib
        guid = hashlib.md5(os.path.basename(path).encode() + blob).digest()        # the same content gives the same file
        f.write(struct.pack("<IHHIiiiiii", 0x9E2A83C1, 69, 0, 1, len(names), 64, len(exports), pos + len(ib), len(imports), pos) + guid
                + struct.pack("<iii", 1, len(exports), len(names)))
    os.replace(tmp, path)


def generate(game, out, only=None, jobs=0, hd=None):
    listed = read_list(); ident = Identifier(); os.makedirs(out, exist_ok=True); hds = {}
    if hd and os.path.exists(os.path.join(hd, "index.json")):       # --hd <gen_hd.py's work folder>: the larger pictures by texture name
        for r in json.load(open(os.path.join(hd, "index.json"))):
            p = os.path.join(hd, "recipe4", f"{r['id']:05d}.png")
            if os.path.exists(p): hds[r["name"].lower()] = p
        print(f"larger pictures of {len(hds)} textures ({hd})")
    for d in os.listdir(out):
        if re.match(r"(?i)NabNrm_.*\.u$", d) or d == "DS9Materials.txt": os.remove(os.path.join(out, d))
    kinds = collections.Counter(); guessed = 0; todo = []
    for name, img, mesh in itertools.chain(((n, i, False) for n, i in textures_with_images(game, only)),
                                           ((n, i, True) for n, i in textures_with_images(game, only, meshes=True))):
        kind, opts, seen = identify(listed, ident, name, img, mesh)
        kinds[kind] += 1; guessed += not seen
        if kind in ("none", "skin") or img.width * img.height > 1024 * 1024 or min(img.width, img.height) < 4: continue
        todo.append((name, img, kind, opts, hds.get(name.lower())))
    per = collections.defaultdict(list); rows = []
    with concurrent.futures.ProcessPoolExecutor(jobs or os.cpu_count()) as ex:
        for name, w, h, mips, m in ex.map(make_one, todo, chunksize=8):
            pkg, rest = name.split(".", 1); group, leaf = rest.rsplit(".", 1) if "." in rest else ("", rest)
            per[pkg].append((group, leaf, w, h, mips)); rows.append(f"{name}=NabNrm_{name};{m[0]:.3f};{m[1]:.1f};{m[2]:.2f};{m[3]}")
    size = 0
    for pkg, items in sorted(per.items()):
        f = os.path.join(out, f"NabNrm_{pkg}.u"); write_package(f, items); size += os.path.getsize(f)
    with open(os.path.join(out, "DS9Materials.txt"), "w", encoding="latin-1", newline="\r\n") as f:
        f.write("# made by gen_materials.py from the player's DS9 The Fallen: texture=normal map;reflection;gloss;metal;class\n" + "".join(r + "\n" for r in sorted(rows, key=str.lower)))
    print("classes:", dict(kinds.most_common()), f"({guessed} not in the list)")
    print(f"{len(rows)} normal maps ({sum(1 for t in todo if t[4])} from the larger pictures) in {len(per)} packages, {size / 1e6:.0f} MB -> {out}")


def sheets(game, outdir, unlisted=False, meshes=False):
    """Contact sheets per package: each texture with its index, name and the class the list or the fallback gives it (a '?' after
    the class: from the fallback)."""
    from PIL import ImageDraw
    listed = read_list(); ident = Identifier(); os.makedirs(outdir, exist_ok=True); cur = None; chunk = []

    def flush():
        if not chunk: return
        cols, T, rows = 10, 150, 8; per = cols * rows
        for s in range(0, len(chunk), per):
            part = chunk[s:s + per]
            im = Image.new("RGB", (cols * T, ((len(part) + cols - 1) // cols) * (T + 24)), (40, 40, 40)); dr = ImageDraw.Draw(im)
            for i, (n, img, k) in enumerate(part):
                x, y = (i % cols) * T, (i // cols) * (T + 24)
                r = min((T - 2) / img.width, (T - 2) / img.height); im.paste(img.convert("RGB").resize((max(1, int(img.width * r)), max(1, int(img.height * r)))), (x, y))
                dr.text((x + 1, y + T - 1), f"{s + i} {'.'.join(n.split('.')[1:])[-22:]}", fill=(255, 255, 0))
                dr.text((x + 1, y + T + 10), k, fill=(120, 255, 120) if not k.endswith("?") else (255, 160, 120))
            im.save(os.path.join(outdir, f"{cur}_{s // per}.png"))
        with open(os.path.join(outdir, f"{cur}.txt"), "w") as f: f.write("".join(f"{i}\t{n}\t{k}\n" for i, (n, _, k) in enumerate(chunk)))
    for n, img in sorted(textures_with_images(game, meshes=meshes), key=lambda x: x[0].lower()):
        if unlisted and n.lower() in listed: continue
        pkg = n.split(".")[0]
        if pkg != cur: flush(); cur, chunk = pkg, []
        k, _, seen = identify(listed, ident, n, img)              # (for sheets the fallback guesses mesh skins too)
        chunk.append((n, img, k + ("" if seen else "?")))
    flush()


def main():
    ap = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    sub = ap.add_subparsers(dest="cmd", required=True)
    cmds = {c: sub.add_parser(c) for c in ("list", "classes", "sheets", "train", "generate")}
    for c in cmds.values(): c.add_argument("--game", default=default_game())
    cmds["sheets"].add_argument("outdir"); cmds["sheets"].add_argument("--unlisted", action="store_true")
    for c in ("list", "sheets", "classes"): cmds[c].add_argument("--meshes", action="store_true")
    cmds["generate"].add_argument("--out", default=os.path.join(root, "build/ds9/materials")); cmds["generate"].add_argument("--only")
    cmds["generate"].add_argument("--jobs", type=int, default=0)
    cmds["generate"].add_argument("--hd", help="tools/gen_hd.py's work folder: normal maps from its larger pictures (recipe4), at 2x for every texture")
    a = ap.parse_args()
    if a.cmd == "list": print("\n".join(n for n, _ in (mesh_textures(a.game) if a.meshes else level_textures(a.game)).values()))
    elif a.cmd == "classes":
        listed = read_list(); ident = Identifier()
        for n, img in textures_with_images(a.game, meshes=a.meshes):
            k, _, seen = identify(listed, ident, n, img, a.meshes); print(f"{k:8}{' ' if seen else '?'} {n}")
    elif a.cmd == "sheets": sheets(a.game, a.outdir, a.unlisted, a.meshes)
    elif a.cmd == "train": train(a.game)
    else: generate(a.game, a.out, a.only, a.jobs, a.hd)


if __name__ == "__main__":
    main()
