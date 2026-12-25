#!/usr/bin/env python3
"""Rewrite one of The Fallen's packages so that OldUnreal 469e's loader accepts it. First stage: enough to LOAD it.

  convert_pkg.py <in package> <out package> [--report]

What it does (docs/FORMAT.md has the formats):
  * header version -> 68 (469e reads class data differently from 70 up);
  * Mesh / LodMesh exports: the `HasC3D` int and the C3D block are cut out, which leaves a stock mesh; a C3D mesh, which
    has no stock vertices, is rebuilt with vertices for every frame (see stock_mesh) and appended to the file. Its C3D
    block is carried verbatim in a new companion object of class Engine.C3DData (same name and outer as the mesh;
    src/native/DS9Native finds it there and takes over the mesh's GetFrame);
  * FliTexture exports: cut after the stock texture part; what follows (two floats and the FLIC frame data) is carried
    verbatim in a companion object of class Engine.FliData (same name and outer; played by src/native/DS9Native).
Objects are rewritten in place (same offset, smaller size, the freed bytes stay behind as unused space), so no other
object moves and no lazy-array offset has to change; only the export table, which is the last thing in the file, is
written again.

  * Sound exports with IMA ADPCM WAV data (nearly all of the game's sounds): rebuilt as Ogg Vorbis decoded to the exact
    length (tools/ds9_sounds.py: 469e's libsndfile decodes past the end of the ADPCM data, so every sound ended in noise),
    FileType "ogg", appended to the file like the rebuilt meshes. Lip-sync data rides along as a Vorbis comment. A package
    of sounds only (the .uax files) is written anew and compact instead (convert_sound_package).
  DS9_KEEP_ADPCM=1 leaves the sounds alone.
Still dropped: the saved animation states in maps.
Maps: the Level object is cut after its stock fields; the tail the game adds goes to <out package>.leveltail when it holds
anything. C3DMESHSTATE objects (saved animation state of actors) are cut down to their properties.
"""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d, ds9_sounds


def ci_bytes(v):
    neg = v < 0; v = abs(v); b0 = (0x80 if neg else 0) | (v & 0x3F); v >>= 6; out = []
    if v: b0 |= 0x40
    out.append(b0)
    while v:
        b = v & 0x7F; v >>= 7
        if v: b |= 0x80
        out.append(b)
    return bytes(out)


def raw_exports(p):
    r = uepkg.Reader(p.data, p.export_off); out = []
    for _ in range(p.export_count):
        cls, sup, pkg, name, flags = r.ci(), r.ci(), r.i32(), r.ci(), r.u32(); size = r.ci(); off = r.ci() if size > 0 else 0
        out.append([cls, sup, pkg, name, flags, size, off])
    return out, r.p


def stock_texture_end(p, ex):
    """File position where UTexture::Serialize ends: tagged properties, then the mips (each: lazy byte array, USize, VSize,
    UBits, VBits)."""
    r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags'])
    for _ in range(r.ci()):
        end = r.i32(); r.p = end; r.take(10)
    return r.p


SOUND_PACKAGE_CLASSES = {'Sound', 'Package', 'TextBuffer', 'Class'}      # none but Sound holds file offsets


def convert_sound_package(p, dst, report=False):
    """A package of sounds (and the odd script class or text) written anew and compact: names, imports, every object back
    to back (each Sound re-serialized: its IMA ADPCM WAV as Ogg Vorbis, tools/ds9_sounds.py, and the lazy array's end offset
    for its new place), the export table. In place rewriting (convert) would keep the old sound data as dead space."""
    ex_raw, _ = raw_exports(p)
    order = sorted(x[6] for x in ex_raw if x[5] > 0)
    if order and not p.name_off < order[0]:
        raise SystemExit(f'{dst}: unexpected table order in the source package')
    names = list(p.names); lower = {n.lower(): i for i, n in enumerate(names)}; new_names = []
    def name(n):
        if n.lower() not in lower: lower[n.lower()] = len(names) + len(new_names); new_names.append(n)
        return lower[n.lower()]
    stats = {'sounds to ogg': 0, 'sound bytes before': 0, 'sound bytes after': 0, 'skipped': []}
    parts = []                                             # per export: None, raw bytes, or (head, payload) of a Sound
    for ex, raw in zip(p.exports, ex_raw):
        if raw[5] <= 0: parts.append(None); continue
        body = bytes(p.data[raw[6]:raw[6] + raw[5]])
        if p.class_name_of(ex['cls']) != 'Sound': parts.append(body); continue
        r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags']); props = bytes(p.data[ex['offset']:r.p])
        ftype = r.ci(); r.i32(); n = r.ci(); payload = bytes(p.data[r.p:r.p + n])
        if r.p + n != ex['offset'] + ex['size']: raise SystemExit(f"{dst}: {ex['name']}: data after the sound's bytes")
        if p.names[ftype].lower() == 'wav':
            try: ogg = ds9_sounds.to_ogg(payload)
            except Exception as e: ogg = None; stats['skipped'].append(f"{ex['name']}: {e}")
            if ogg is not None:
                stats['sounds to ogg'] += 1; stats['sound bytes before'] += len(payload); stats['sound bytes after'] += len(ogg)
                ftype = name('ogg'); payload = ogg
        parts.append((props + ci_bytes(ftype), payload))
    r = uepkg.Reader(p.data, p.name_off)
    for _ in range(p.name_count): r.fstring(); r.u32()
    name_bytes = bytes(p.data[p.name_off:r.p]) + b''.join(ci_bytes(len(n) + 1) + n.encode('latin-1') + b'\0' + struct.pack('<I', 0x00070010) for n in new_names)
    r = uepkg.Reader(p.data, p.import_off)
    for _ in range(p.import_count): r.ci(); r.ci(); r.i32(); r.ci()
    import_bytes = bytes(p.data[p.import_off:r.p])
    out = bytearray(p.data[:p.name_off]); name_off = len(out); out += name_bytes; import_off = len(out); out += import_bytes
    for raw, part in zip(ex_raw, parts):
        if part is None: continue
        start = len(out)
        if isinstance(part, tuple):
            head, payload = part; cnt = ci_bytes(len(payload))
            out += head + struct.pack('<i', start + len(head) + 4 + len(cnt) + len(payload)) + cnt + payload
        else: out += part
        raw[5] = len(out) - start; raw[6] = start
    export_off = len(out)
    out += b''.join(ci_bytes(c) + ci_bytes(s_) + struct.pack('<i', pk) + ci_bytes(n) + struct.pack('<I', f) + ci_bytes(sz) + (ci_bytes(off) if sz > 0 else b'')
                    for c, s_, pk, n, f, sz, off in ex_raw)
    nnames = p.name_count + len(new_names)
    struct.pack_into('<H', out, 4, 68)
    struct.pack_into('<6i', out, 12, nnames, name_off, p.export_count, export_off, p.import_count, import_off)
    gens = struct.unpack_from('<i', out, 52)[0]
    if gens > 0: struct.pack_into('<2i', out, 56 + 8 * (gens - 1), p.export_count, nnames)
    open(dst, 'wb').write(bytes(out))
    if report: print(f"{os.path.basename(dst)}: " + ', '.join(f'{k} {v}' for k, v in stats.items() if k != 'skipped') + (f"; skipped: {stats['skipped'][:3]}" if stats['skipped'] else ''))
    return stats


def convert(src, dst, report=False):
    p = uepkg.Package(src)
    if not os.environ.get('DS9_KEEP_ADPCM') and p.exports and all(p.class_name_of(e['cls']) in SOUND_PACKAGE_CLASSES for e in p.exports):
        return convert_sound_package(p, dst, report)
    data = bytearray(p.data); ex_raw, table_end = raw_exports(p)
    if table_end != len(data): raise SystemExit(f'{src}: the export table is not the last thing in the file ({table_end} of {len(data)})')
    stats = {'meshes': 0, 'c3d meshes given stock vertices': 0, 'c3d blocks carried': 0, 'c3d bytes carried': 0, 'c3d bytes cut': 0, 'flic textures': 0, 'flic bytes carried': 0, 'level tail bytes cut': 0, 'mesh states': 0, 'mesh state bytes cut': 0, 'sounds to ogg': 0, 'sound bytes before': 0, 'sound bytes after': 0, 'skipped': []}
    extra = bytearray()                                    # rebuilt objects: appended where the export table was; the table follows them
    # New names and imports (for the classes of src/native/DS9Native). The name and import tables are only reached through
    # the header, so extended copies are written at the end of the file and the header is pointed at them.
    new_names = []; new_imports = []; lower = {n.lower(): i for i, n in enumerate(p.names)}
    def name(n):
        if n.lower() not in lower: lower[n.lower()] = len(p.names) + len(new_names); new_names.append(n)
        return lower[n.lower()]
    def imp(class_package, class_name, package, obj):
        for i, im in enumerate(p.imports + new_imports):
            if (im['class_name'].lower(), im['package'], im['name'].lower()) == (class_name.lower(), package, obj.lower()): return -(i + 1)
        new_imports.append(dict(class_package=class_package, class_name=class_name, package=package, name=obj)); return -(len(p.imports) + len(new_imports))
    def engine_class(cls):
        for n in ('Core', 'Class', 'Package', 'Engine', cls): name(n)
        return imp('Core', 'Class', imp('Core', 'Package', 0, 'Engine'), cls)
    def none(): return ci_bytes(name('None'))           # the name 'None' (added when a package lacks it)
    companions = []
    for ex, raw in zip(p.exports, ex_raw):
        cls = p.class_name_of(ex['cls'])
        if ex['size'] <= 0: continue
        if cls in ('Mesh', 'LodMesh'):
            try: m = c3d.decode(p, ex)
            except Exception as e: stats['skipped'].append(f"{ex['name']}: {e}"); continue
            if m.c3d_span:
                # a C3D mesh: no stock vertices at all. Rebuilt with stock vertices (appended to the file, see stock_mesh).
                try: new = stock_mesh(p, ex, m, p.export_off + len(extra))
                except Exception as e: stats['skipped'].append(f"{ex['name']}: {e}"); continue
                raw[5] = len(new); raw[6] = p.export_off + len(extra); extra += new
                stats['meshes'] += 1; stats['c3d meshes given stock vertices'] += 1
                # The C3D block itself, verbatim, goes into a companion object of class Engine.C3DData with the mesh's name and
                # outer (objects of different classes may share a name). The mesh keeps its class: packages that import a mesh
                # name its class, and the loader compares the names, so a class change would have to reach every importer.
                block = bytes(p.data[m.c3d_span[0]:m.c3d_span[1]])
                body = none() + struct.pack('<i', 1) + ci_bytes(len(block)) + block
                companions.append([engine_class('C3DData'), 0, raw[2], raw[3], raw[4] & ~0x02000000, len(body), p.export_off + len(extra)]); extra += body
                stats['c3d blocks carried'] += 1; stats['c3d bytes carried'] += len(block)
                continue
            cut_a = (m.c3d_span[0] if m.c3d_span else None)
            if cut_a is None:                              # HasC3D == 0: only the int goes; find it by re-reading up to it
                cut_a = find_hasc3d(p, ex) + 4; cut_b = cut_a
            else: cut_b = m.c3d_span[1]
            a = cut_a - 4; end = ex['offset'] + ex['size']
            new = bytes(data[ex['offset']:a]) + bytes(data[cut_b:end])
            data[ex['offset']:ex['offset'] + len(new)] = new; raw[5] = len(new)
            stats['meshes'] += 1; stats['c3d bytes cut'] += cut_b - a
        elif cls == 'Sound' and not os.environ.get('DS9_KEEP_ADPCM'):
            # USound: tagged properties, FileType (a name), then the lazy array (absolute end offset, count, the file's bytes)
            r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags']); props = bytes(p.data[ex['offset']:r.p])
            ftype = r.ci(); r.i32(); n = r.ci(); wav = bytes(p.data[r.p:r.p + n])
            if p.names[ftype].lower() != 'wav': continue
            try: ogg = ds9_sounds.to_ogg(wav)
            except Exception as e: stats['skipped'].append(f"{ex['name']}: {e}"); continue
            if ogg is None: continue
            start = p.export_off + len(extra); head = props + ci_bytes(name('ogg'))
            body = head + struct.pack('<i', start + len(head) + 4 + len(ci_bytes(len(ogg))) + len(ogg)) + ci_bytes(len(ogg)) + ogg
            raw[5] = len(body); raw[6] = start; extra += body
            stats['sounds to ogg'] += 1; stats['sound bytes before'] += len(wav); stats['sound bytes after'] += len(ogg)
        elif cls == 'C3DMESHSTATE':
            # per-actor animation state, in its own format after the tagged properties (UC3DMESHSTATE::Serialize). Cut for now:
            # the class has no native reader on 469e yet, and the game builds a fresh state for an actor that has none.
            r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags'])
            stats['mesh states'] += 1; stats['mesh state bytes cut'] += ex['offset'] + ex['size'] - r.p; raw[5] = r.p - ex['offset']
        elif cls == 'Level':
            # ULevel::Serialize (0x10405640): after the stock fields (through TravelInfo) the game writes an array, two blocks
            # (dialog and conversation data, by the look of them) and, from version 73, an int. 469e stops at TravelInfo.
            try: end = level_stock_end(p, ex)
            except Exception as e: stats['skipped'].append(f"{ex['name']}: {e}"); continue
            tail = bytes(data[end:ex['offset'] + ex['size']]); raw[5] = end - ex['offset']
            stats['level tail bytes cut'] += len(tail)
            if len(tail) and any(tail): open(dst + '.leveltail', 'wb').write(tail)      # kept beside the map for the native code to come
        elif cls == 'FliTexture':
            try: end = stock_texture_end(p, ex)
            except Exception as e: stats['skipped'].append(f"{ex['name']}: {e}"); continue
            # the two floats (Length, Rate) and the FLIC player (C3DFLIC's native part) that UFliTexture::Serialize writes after
            # the texture go verbatim into a companion object of class Engine.FliData with the texture's name and outer
            # (src/native/DS9Native/DS9Flic.h plays it); the texture keeps its stock part.
            blob = bytes(data[end:ex['offset'] + ex['size']]); raw[5] = end - ex['offset']
            stats['flic textures'] += 1; stats['flic bytes carried'] += len(blob)
            if blob:
                body = none() + struct.pack('<i', 1) + ci_bytes(len(blob)) + blob
                companions.append([engine_class('FliData'), 0, raw[2], raw[3], raw[4] & ~0x02000000, len(body), p.export_off + len(extra)]); extra += body
    table = b''.join(ci_bytes(c) + ci_bytes(s) + struct.pack('<i', pk) + ci_bytes(n) + struct.pack('<I', f) + ci_bytes(sz) + (ci_bytes(off) if sz > 0 else b'')
                     for c, s, pk, n, f, sz, off in ex_raw)
    table += b''.join(ci_bytes(c) + ci_bytes(s_) + struct.pack('<i', pk) + ci_bytes(n) + struct.pack('<I', f) + ci_bytes(sz) + ci_bytes(off) for c, s_, pk, n, f, sz, off in companions)
    out = bytearray(data[:p.export_off]) + extra
    hdr = dict(name_count=p.name_count, name_off=p.name_off, import_count=p.import_count, import_off=p.import_off)
    if new_names:
        r = uepkg.Reader(p.data, p.name_off)
        for _ in range(p.name_count): r.fstring(); r.u32()
        hdr['name_off'] = len(out); hdr['name_count'] = p.name_count + len(new_names)
        out += p.data[p.name_off:r.p] + b''.join(ci_bytes(len(n) + 1) + n.encode('latin-1') + b'\0' + struct.pack('<I', 0x00070010) for n in new_names)
    if new_imports:
        r = uepkg.Reader(p.data, p.import_off)
        for _ in range(p.import_count): r.ci(); r.ci(); r.i32(); r.ci()
        hdr['import_off'] = len(out); hdr['import_count'] = p.import_count + len(new_imports)
        out += p.data[p.import_off:r.p] + b''.join(ci_bytes(name(i['class_package'])) + ci_bytes(name(i['class_name'])) + struct.pack('<i', i['package']) + ci_bytes(name(i['name'])) for i in new_imports)
    export_off = len(out); out += table; nexp = p.export_count + len(companions)
    struct.pack_into('<H', out, 4, 68)
    struct.pack_into('<6i', out, 12, hdr['name_count'], hdr['name_off'], nexp, export_off, hdr['import_count'], hdr['import_off'])
    gens = struct.unpack_from('<i', out, 52)[0]            # the last generation records the export and name counts
    if gens > 0: struct.pack_into('<2i', out, 56 + 8 * (gens - 1), nexp, hdr['name_count'])
    out = bytes(out)
    open(dst, 'wb').write(out)
    if report: print(f"{os.path.basename(src)}: " + ', '.join(f'{k} {v}' for k, v in stats.items() if k != 'skipped') + (f"; skipped: {stats['skipped'][:3]}" if stats['skipped'] else ''))
    return stats


def stock_mesh(p, ex, m, base):
    """A C3D mesh as a stock mesh object that 469e can load, draw and collide with, serialized for file position `base`.

    The game stores no stock vertices for C3D meshes (the C3D block is the mesh). The stock renderer, bounding boxes and
    collision index vertices by animation frame, and a plain Mesh with triangles and no vertices crashes 469e's loader.
    So every frame gets vertices: the C3D vertex keys when the mesh is vertex-animated and has one key per frame (exact),
    otherwise the first key or the bind pose, repeated. Scale and rotation origin are set so that the stock path gives the
    positions the original engine produces (checked against the bind pose in experiment E3); bounding boxes and spheres are
    recomputed per frame. The C3D block is cut (this stage); the native C3DMesh class will need it carried along.
    """
    import c3d_to_3d
    fr, scale, exact = c3d_to_3d.frames(m); nf = max(1, m.anim_frames); fv = m.frame_verts
    # 469e cuts each sequence to the stock frames when it loads the mesh (StartFrame 0, NumFrames at most AnimFrames), and its
    # PlayAnim takes a sequence of one frame for a still pose: rate 0, notifies off. Twelve character meshes have one stock frame
    # (the Kahl-taan leaders, the snow soldiers, Dukat, Damar, Winn, ...), so none of their animations played: no shots, no
    # death falls. Two frames keep them animated; C3DFixAnimRates (C3DRuntime.h) gives every cut sequence the game's length.
    if nf == 1 and any(s[3] > 1 for s in m.seqs): nf = 2
    if fv == 0: frames = []                                # an animation library (shared.Male): nothing to draw
    elif len(fr) == nf and all(len(f) == fv for f in fr): frames = fr
    else:
        first = (list(fr[0]) + [0] * fv)[:fv]; frames = [first] * nf
    verts = b''.join(struct.pack(f'<{fv}I', *f) for f in frames)
    r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags'])
    out = bytearray(p.data[ex['offset']:r.p])
    def copy(n): out.extend(r.take(n))
    def lazy(size, replace=None):
        r.i32(); n = r.ci(); body = r.take(n * size) if n else b''
        if replace is not None: body = replace; n = len(body) // size
        cnt = ci_bytes(n); out.extend(struct.pack('<i', base + len(out) + 4 + len(cnt) + len(body)) + cnt + body)
    copy(25); copy(16); lazy(4, verts); lazy(20)
    a = r.p
    for _ in range(r.ci()):
        r.ci(); r.ci(); r.i32(); r.i32()
        for _ in range(r.ci()): r.f32(); r.ci()
        r.f32()
    out.extend(p.data[a:r.p])
    lazy(8); copy(25); copy(16); lazy(4)
    a = r.p
    for _ in range(r.ci()): r.ci()
    out.extend(p.data[a:r.p])
    if r.i32() != 1 or r.p != m.c3d_span[0]: raise ValueError('HasC3D is not where the decoder found it')
    r.p = m.c3d_span[1]
    for size in (25, 16):                                  # the stored per-frame boxes and spheres go
        n = r.ci(); r.take(n * size)
    def unpack(v): return ((v & 0x7ff) - (0x800 if v & 0x400 else 0), ((v >> 11) & 0x7ff) - (0x800 if v & 0x200000 else 0), ((v >> 22) & 0x3ff) - (0x400 if v & 0x80000000 else 0))
    boxes = b''; spheres = b''
    for f in frames:
        pts = [unpack(v) for v in f]; lo = [min(q[i] for q in pts) for i in range(3)]; hi = [max(q[i] for q in pts) for i in range(3)]
        cen = [(lo[i] + hi[i]) / 2 for i in range(3)]; rad = max(sum((q[i] - cen[i]) ** 2 for i in range(3)) for q in pts) ** 0.5
        boxes += struct.pack('<6fB', *lo, *hi, 1); spheres += struct.pack('<4f', *cen, rad)
    out.extend(ci_bytes(len(frames)) + boxes + ci_bytes(len(frames)) + spheres)
    r.i32(); r.i32(); out.extend(struct.pack('<2i', fv, len(frames) if frames else m.anim_frames))
    copy(8)                                                # AndFlags, OrFlags
    r.take(36); out.extend(struct.pack('<3f3f3i', *scale, 0.0, 0.0, 0.0, 0, -16384, -16384))      # Scale, Origin, RotOrigin (pitch, yaw, roll)
    end = ex['offset'] + ex['size']; out.extend(p.data[r.p:end])
    return bytes(out)


def level_stock_end(p, ex):
    """File position where the stock part of a Level export ends (after TravelInfo)."""
    r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags'])
    def string():
        n = r.ci(); r.take(n if n >= 0 else -2 * n)
    num = r.i32(); r.i32()
    for _ in range(num): r.ci()                            # Actors
    string(); string(); string()                           # URL: protocol, host, map
    for _ in range(r.ci()): string()                       #      options
    string(); r.i32(); r.i32()                             #      portal, port, valid
    r.ci()                                                 # Model
    for _ in range(r.ci()):                                # ReachSpecs
        r.i32(); r.ci(); r.ci(); r.i32(); r.i32(); r.i32(); r.take(1)
    r.take(4); r.ci()                                      # TimeSeconds, FirstDeleted
    for _ in range(16): r.ci()                             # TextBlocks
    for _ in range(r.ci()): string(); string()             # TravelInfo
    if r.p > ex['offset'] + ex['size']: raise ValueError('the stock part runs past the object')
    return r.p


def find_hasc3d(p, ex):
    """Position of the HasC3D int of a mesh export (right after the Textures array)."""
    r = c3d.Reader(p.data, ex['offset']); c3d.skip_tagged(r, p.names, ex['flags'])
    def lazy(size):
        end = r.i32(); n = r.ci(); r.take(n * size) if n else None
    r.take(25); r.take(16); lazy(4); lazy(20)
    for _ in range(r.ci()):
        r.ci(); r.ci(); r.i32(); r.i32()
        for _ in range(r.ci()): r.f32(); r.ci()
        r.f32()
    lazy(8); r.take(25); r.take(16); lazy(4)
    for _ in range(r.ci()): r.ci()
    return r.p


if __name__ == '__main__':
    if len(sys.argv) < 3: sys.exit(__doc__)
    convert(sys.argv[1], sys.argv[2], '--report' in sys.argv)
