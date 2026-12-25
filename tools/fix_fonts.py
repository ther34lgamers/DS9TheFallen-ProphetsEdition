#!/usr/bin/env python3
"""Give the fonts of a compiled package the character tables of the game's own fonts (in place).

    python3 -I tools/fix_fonts.py <built package.u> <game package.u>

Engine's fonts reach 469e through `#exec Font Import` of the game's exported font pages (exec_assets.py). A compiled page is
packed glyphs, not an importable font sheet, so 469e's importer finds no glyph boxes and every character comes out
(0, 0, 0, 0): text in those fonts draws nothing (the LCARS menu labels). The page picture itself is the game's, so the game's
table fits it: UFont::Serialize writes Pages (each: Texture, Characters of StartU, StartV, USize, VSize as ints) and
CharactersPerPage. A font is patched when both have the same pages with the same character counts and page sizes.
Idempotent.
"""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d
import uepkg_assets


def fonts(p):
    out = {}
    for ex in p.exports:
        if p.class_name_of(ex['cls']) != 'Font': continue
        r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags']); pages = []
        for _ in range(r.ci()):
            tex = r.ci(); n = r.ci(); pages.append((tex, r.p, n)); r.p += 16 * n
        out[ex['name'].lower()] = (ex, pages)
    return out


def page_size(p, ref):
    if ref <= 0: return None
    tex = p.exports[ref - 1]; r = uepkg.Reader(p.data, tex['offset']); uepkg_assets.read_props(p, r)
    if r.ci() < 1: return None
    uepkg_assets.lazy_bytes(r); return r.i32(), r.i32()


def main(built, game):
    pb, pg = uepkg.Package(built), uepkg.Package(game)
    fb, fg = fonts(pb), fonts(pg); data = bytearray(pb.data); fixed = same = skipped = 0
    for key, (ex, pages) in fb.items():
        if key not in fg: continue
        gex, gpages = fg[key]
        if len(pages) != len(gpages) or any(n != gn or page_size(pb, t) != page_size(pg, gt) for (t, _, n), (gt, _, gn) in zip(pages, gpages)):
            skipped += 1; print(f'{ex["name"]}: pages differ from the game\'s, left as built'); continue
        changed = False
        for (_, at, n), (_, gat, _) in zip(pages, gpages):
            new = pg.data[gat:gat + 16 * n]
            if data[at:at + 16 * n] != new: data[at:at + 16 * n] = new; changed = True
        fixed += changed; same += not changed
    if fixed: open(built, 'wb').write(data)
    print(f'fonts: {fixed} given the game\'s character tables, {same} already had them, {skipped} left as built')


if __name__ == '__main__':
    if len(sys.argv) != 3: raise SystemExit(__doc__)
    main(sys.argv[1], sys.argv[2])
