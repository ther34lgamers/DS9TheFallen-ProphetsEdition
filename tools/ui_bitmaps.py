#!/usr/bin/env python3
"""The bitmaps UWindow and UBrowser import, written as 8-bit BMPs from the game's own packages: pixels and palette as they are.

  ui_bitmaps.py <build tree> <game System folder> <Pkg> ...
For every `#exec TEXTURE IMPORT FILE=x.bmp` in <tree>/<Pkg>/Classes whose texture the game's <Pkg>.u holds. Used by
scripts/build-scripts.sh after tools/extract_assets.py, whose 24-bit BMPs (469e's batchexport) lose the palette's order: palette
entry 0 is what a masked texture (FLAGS=2) leaves out, and the menus' mouse pointer was drawn in a red square.
"""
import os, re, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
for d in (os.path.join(here, '..', '..', '..', 'tools'), here): sys.path.insert(0, d)
import uepkg, uepkg_assets


def textures(path):
    p = uepkg.Package(path); pal = {}; out = {}
    for i, e in enumerate(p.exports):
        if p.class_name_of(e['cls']) != 'Palette': continue
        r = uepkg.Reader(p.data, e['offset']); uepkg_assets.read_props(p, r); n = r.ci()
        pal[i + 1] = [p.data[r.p + 4 * k:r.p + 4 * k + 3] for k in range(n)]
    for e in p.exports:
        if p.class_name_of(e['cls']) != 'Texture': continue
        r = uepkg.Reader(p.data, e['offset']); props = uepkg_assets.read_props(p, r)
        if not r.ci() or 'Palette' not in props: continue
        m = uepkg_assets.lazy_bytes(r, p.version); w, h = r.i32(), r.i32()
        if len(m) == w * h and props['Palette'][1] in pal: out[e['name'].lower()] = (w, h, m, pal[props['Palette'][1]])
    return out


def bmp8(w, h, pixels, palette):
    stride = (w + 3) & ~3; body = bytearray()
    for y in range(h - 1, -1, -1): body += pixels[y * w:(y + 1) * w] + bytes(stride - w)
    table = b''.join(bytes((c[2], c[1], c[0], 0)) for c in (palette + [b'\0\0\0'] * 256)[:256])
    off = 14 + 40 + 1024
    return struct.pack('<2sIHHI', b'BM', off + len(body), 0, 0, off) + struct.pack('<IiiHHIIiiII', 40, w, h, 1, 8, 0, len(body), 2835, 2835, 256, 0) + table + bytes(body)


def main():
    tree, system, pkgs = sys.argv[1], sys.argv[2], sys.argv[3:]; done = 0
    for pkg in pkgs:
        src = next((os.path.join(system, f) for f in os.listdir(system) if f.lower() == pkg.lower() + '.u'), None)
        cls = os.path.join(tree, pkg, 'Classes')
        if not src or not os.path.isdir(cls): continue
        tex = textures(src)
        for f in sorted(os.listdir(cls)):
            if not f.endswith('.uc'): continue
            for line in open(os.path.join(cls, f), encoding='latin-1'):
                if not re.match(r'\s*#exec\s+texture\s+import', line, re.I): continue
                d = {k.lower(): v for k, v in re.findall(r'(\w+)\s*=\s*"?([^"\s]+)', line)}
                name, file = d.get('name', '').lower(), d.get('file', '').replace('\\', '/')
                if not file.lower().endswith('.bmp') or name not in tex: continue
                dst = os.path.join(tree, pkg, file); os.makedirs(os.path.dirname(dst), exist_ok=True)
                with open(dst, 'wb') as o: o.write(bmp8(*tex[name]))
                done += 1
    print(f'UI bitmaps from the game: {done}')


if __name__ == '__main__': main()
