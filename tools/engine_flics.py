#!/usr/bin/env python3
"""Make Engine's own FLIC textures play: patch the compiled Engine.u and write EngineFli.u with their FLIC data.

    python3 -I tools/engine_flics.py <built Engine.u> <game Engine.u> <out EngineFli.u>

Engine is compiled from scripts, so its FliTextures (CTVE_Bubbles1-3, the underwater bubbles) arrive through
`#exec TEXTURE IMPORT` as plain Textures holding the first frame (exec_assets.py, flic_still.py). Here:
* in the built Engine.u, those exports get the class FliTexture (an export of Engine.u itself; FliTexture serializes as a
  Texture, its script variables take the class defaults: Mode Loop, Rate 1), so they tick as UFliTexture
  (src/native/DS9Native/DS9Flic.h). Only the export table, which is the last thing in the file, is rewritten.
* EngineFli.u holds one Engine.FliData per texture (same name; body as convert_pkg.py writes the companions of the game's
  texture packages). A FliTexture whose own package has no companion looks in "<package>Fli" (DS9Flic.h).
Idempotent.
"""
import hashlib, os, struct, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg
from convert_pkg import ci_bytes, raw_exports
from flic_still import flic_blob


def fstring(s):
    b = s.encode('latin-1') + b'\0'; return ci_bytes(len(b)) + b


def write_package(path, objects):
    """A version-69 package of Engine.FliData objects: objects = [(name, flags, blob)]."""
    names = ['None', 'Core', 'Engine', 'Package', 'Class', 'FliData'] + [n for n, _, _ in objects]
    ni = {n: i for i, n in enumerate(names)}
    name_blob = b''.join(fstring(n) + struct.pack('<I', 0x00070010) for n in names)
    imports = ci_bytes(ni['Core']) + ci_bytes(ni['Package']) + struct.pack('<i', 0) + ci_bytes(ni['Engine'])
    imports += ci_bytes(ni['Core']) + ci_bytes(ni['Class']) + struct.pack('<i', -1) + ci_bytes(ni['FliData'])
    header_size = 4 + 2 + 2 + 4 + 6 * 4 + 16 + 4 + 8
    name_off = header_size; import_off = name_off + len(name_blob); data_off = import_off + len(imports)
    bodies = b''; table = b''
    for n, flags, blob in objects:
        body = ci_bytes(ni['None']) + struct.pack('<i', 1) + ci_bytes(len(blob)) + blob
        table += ci_bytes(-2) + ci_bytes(0) + struct.pack('<i', 0) + ci_bytes(ni[n]) + struct.pack('<I', flags) + ci_bytes(len(body)) + ci_bytes(data_off + len(bodies))
        bodies += body
    export_off = data_off + len(bodies)
    guid = hashlib.md5(name_blob + bodies).digest()
    header = struct.pack('<IHHI', 0x9E2A83C1, 69, 0, 1) + struct.pack('<6i', len(names), name_off, len(objects), export_off, 2, import_off)
    header += guid + struct.pack('<i', 1) + struct.pack('<ii', len(objects), len(names))
    assert len(header) == header_size
    open(path, 'wb').write(header + name_blob + imports + bodies + table)


def main(built, game, out):
    pb, pg = uepkg.Package(built), uepkg.Package(game)
    fli_class = next((i + 1 for i, e in enumerate(pb.exports) if e['name'] == 'FliTexture' and pb.class_name_of(e['cls']) == 'Class'), None)
    if not fli_class: raise SystemExit(f'{built}: no FliTexture class')
    in_game = {e['name'].lower(): e for e in pg.exports if pg.class_name_of(e['cls']) == 'FliTexture'}
    ex_raw, end = raw_exports(pb)
    if end != len(pb.data): raise SystemExit(f'{built}: the export table is not the last thing in the file')
    objects = []; patched = 0
    for i, e in enumerate(pb.exports):
        g = in_game.get(e['name'].lower())
        if not g or pb.class_name_of(e['cls']) not in ('Texture', 'FliTexture'): continue
        blob = flic_blob(pg, g['name'])
        if not blob: continue
        if ex_raw[i][0] != fli_class: ex_raw[i][0] = fli_class; patched += 1
        objects.append((e['name'], g['flags'] & ~0x02000000 | 0x00070004, blob))
    if patched:
        table = b''.join(ci_bytes(c) + ci_bytes(s) + struct.pack('<i', pk) + ci_bytes(n) + struct.pack('<I', f) + ci_bytes(sz) + (ci_bytes(off) if sz > 0 else b'')
                         for c, s, pk, n, f, sz, off in ex_raw)
        open(built, 'wb').write(bytes(pb.data[:pb.export_off]) + table)
    write_package(out, objects)
    print(f'FLIC textures of {os.path.basename(built)}: {len(objects)} ({patched} given the class FliTexture now); data in {os.path.basename(out)}')


if __name__ == '__main__':
    if len(sys.argv) != 4: raise SystemExit(__doc__)
    main(*sys.argv[1:])
