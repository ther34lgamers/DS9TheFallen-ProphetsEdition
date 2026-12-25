#!/usr/bin/env python3
"""Decode The Fallen's meshes (Mesh and LodMesh exports, package versions 71 to 73) including their C3D skeletal data, without
running any game code.

  c3d.py info  <pkg> <MeshName>                     counts, bone tree, animations
  c3d.py dump  <pkg> <MeshName> [--json OUT]        the decoded C3D record tree (scalars as hex)
  c3d.py check <system dir> <pkg>... [--limit N]    decode every mesh and compare with the game's own serializer run in the
                                                    emulator (needs unicorn and pefile; see serialize_check.py)

Layout (docs/FORMAT.md):
  tagged properties (normally just None), UPrimitive (FBox, FSphere),
  UMesh: Verts (lazy, 4), Tris (lazy, 20: UT's 16 plus 4), AnimSeqs (with notifies), Connects (lazy, 8), FBox, FSphere, VertLinks (lazy, 4),
         Textures, INT HasC3D, [C3DMESH], BoundingBoxes, BoundingSpheres, FrameVerts, AnimFrames, AndFlags, OrFlags, Scale,
         Origin, RotOrigin, CurPoly, CurVertex, TextureLOD
  ULodMesh: as UT (see tools/uepkg_mesh.py)
The C3DMESH record layout is c3d_schema.json, inferred from the game's serializer by c3d_schema.py and verified by `check`.
"""
import argparse, json, os, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg

SCHEMA_FILE = os.path.join(here, 'c3d_schema.json')
BUILTIN = {'int', 'float', 'long', 'uint'}
# Names for the fields the format notes identify; other fields are f<index>.
NAMES = {
    'C3DMESH': ['name', 'f1', 'f2', 'textures', 'materials', 'tris', 'trivertices', 'uvs', 'animinfo', 'meshanims', 'skinanims',
                'intlist', 'rootbone', 'animgroups', 'events', 'ikchains', 'attachpoints', 'altmeshes', 'preattach', 'f19'],
    'C3DTEXTURE': ['name', 'group', 'f2'],
    'C3DTRI': ['v0', 'v1', 'v2', 'material'],
    'C3DVECT2': ['u', 'v'], 'C3DVECT3': ['x', 'y', 'z'], 'C3DBOX3': ['min', 'max'],
    'C3DANIMINFO': ['name', 'f1', 'f2', 'source'],
    'C3DPOSKEY': ['time', 'pos'], 'C3DROTKEY': ['time', 'quat'], 'C3DCOMPQUAT': ['packed'],
    'C3DBONEANIM': ['poskeys', 'rotkeys', 'f2', 'f3'],
    'C3DBONE': ['name', 'f1', 'f2', 'f3', 'f4', 'matrix1', 'matrix2', 'anims', 'children', 'cylinder', 'f10', 'f11', 'f12', 'f13',
                'f14', 'f15', 'f16', 'f17'],
    'C3DCYLINDER': ['matrix', 'zcyl'],
    'C3DATTACHPT': ['name', 'f1', 'f2', 'matrix'], 'C3DATTACHPRE': ['name', 'matrix'], 'C3DALTMESH': ['name'],
    'C3DANIMGROUP': ['name'],
}


def load_schema():
    return json.load(open(SCHEMA_FILE))['types']


class Reader:
    """Byte reader that records every read as (position, size) and the C3D tag events, comparable with the emulator trace."""
    def __init__(self, data, pos):
        self.d, self.p, self.log = data, pos, []
    def take(self, n):
        if self.p + n > len(self.d): raise ValueError(f'read past end at {self.p}+{n}')
        b = self.d[self.p:self.p + n]
        if n: self.log.append((self.p, n))
        self.p += n; return b
    def i32(self): return struct.unpack('<i', self.take(4))[0]
    def u32(self): return struct.unpack('<I', self.take(4))[0]
    def f32(self): return struct.unpack('<f', self.take(4))[0]
    def ci(self):
        start = self.p; d = self.d; b = d[self.p]; self.p += 1; neg = b & 0x80; v = b & 0x3F
        if b & 0x40:
            sh = 6
            while True:
                b = d[self.p]; self.p += 1; v |= (b & 0x7F) << sh; sh += 7
                if not b & 0x80: break
        self.log.append((start, self.p - start)); return -v if neg else v


class C3DDecoder:
    def __init__(self, schema): self.schema = schema
    def record(self, r, typ):
        if typ not in self.schema: raise ValueError(f'record type {typ} has no known layout')
        names = NAMES.get(typ, [])
        out = {}
        for i, f in enumerate(self.schema[typ]):
            key = names[i] if i < len(names) else f'f{i}'
            out[key] = self.field(r, f)
        return out
    def field(self, r, f):
        kind = f[0]
        if kind == 'scalar': return r.take(f[1]).hex()
        if kind == 'string':
            n = struct.unpack('<H', r.take(2))[0]; return r.take(n).decode('latin-1')
        if kind == 'struct': return self.record(r, f[1])
        if kind in ('array', 'array?'): return self.array(r, f[1], kind == 'array?')
        if kind == 'tarray':
            r.i32(); return self.array(r, f[1], False)
        raise ValueError(f'unknown field kind {kind}')
    def array(self, r, elem, unknown_layout):
        count = r.i32(); r.i32(); r.i32()
        if count < 0 or count > 10_000_000: raise ValueError(f'implausible array count {count} at {r.p - 12}')
        if elem in BUILTIN: return [r.take(4).hex() for _ in range(count)]
        if count and unknown_layout and elem not in self.schema:
            raise ValueError(f'non-empty {elem} array: its element layout was never observed')
        return [self.record(r, elem) for _ in range(count)]


def skip_tagged(r, names, flags):
    """State frame (RF_HasStack) and tagged properties up to None (as serialize_check.skip_tagged)."""
    if flags & 0x02000000:
        node = r.ci(); r.ci(); r.take(12)
        if node: r.ci()
    while True:
        name = names[r.ci()]
        if name == 'None': return
        info = r.take(1)[0]; typ = info & 0x0F; code = (info >> 4) & 7; arr = info & 0x80
        if typ == 10: r.ci()
        size = {0: 1, 1: 2, 2: 4, 3: 12, 4: 16}.get(code)
        if size is None: size = int.from_bytes(r.take({5: 1, 6: 2, 7: 4}[code]), 'little')
        if arr and typ != 3:
            b = r.take(1)[0]
            if b & 0xC0 == 0x80: r.take(1)
            elif b & 0xC0 == 0xC0: r.take(3)
        if typ == 3: size = 0
        r.take(size)


class Mesh:
    pass


def decode(p, ex, schema=None):
    """Decode one Mesh or LodMesh export. Returns a Mesh with the stock fields used here and .c3d (record tree or None);
    .c3d_span is the (start, end) file range of the C3D block."""
    schema = schema or load_schema()
    cls = p.class_name_of(ex['cls'])
    r = Reader(p.data, ex['offset']); m = Mesh(); m.name = ex['name']; m.cls = cls
    skip_tagged(r, p.names, ex['flags'])
    box = lambda: r.take(25)
    sphere = lambda: r.take(16)
    def lazy(size):
        end = r.i32(); n = r.ci(); s = r.p
        if end != s + n * size: raise ValueError(f'lazy array size mismatch at {s}')
        raw = r.take(n * size) if n else b''; return n, raw
    def words():
        n = r.ci(); return list(struct.unpack('<%dH' % n, r.take(2 * n))) if n else []
    box(); sphere()
    m.nverts, m.verts_raw = lazy(4)
    m.ntris, m.tris_raw = lazy(20)                         # FMeshTri is 20 bytes in this build (UT: 16)
    m.seqs = []
    for _ in range(r.ci()):
        name, group = r.ci(), r.ci(); start, frames = r.i32(), r.i32()
        notifies = [(r.f32(), p.names[r.ci()]) for _ in range(r.ci())]
        m.seqs.append((p.names[name], p.names[group] if group else None, start, frames, notifies, r.f32()))
    lazy(8); box(); sphere(); lazy(4)
    m.textures = [r.ci() for _ in range(r.ci())]
    m.has_c3d = r.i32(); m.c3d = None; m.c3d_span = None
    if m.has_c3d:
        start = r.p; m.c3d = C3DDecoder(schema).record(r, 'C3DMESH'); m.c3d_span = (start, r.p)
    for _ in range(r.ci()): box()
    for _ in range(r.ci()): sphere()
    m.frame_verts, m.anim_frames = r.i32(), r.i32()
    r.u32(); r.u32()
    for _ in range(9): r.take(4)
    r.i32(); r.i32()
    if p.version == 65: r.take(4)
    if p.version > 65: m.texture_lod = [r.f32() for _ in range(r.ci())]
    if cls == 'LodMesh':
        m.collapse_points = words(); m.face_level = words()
        nf = r.ci(); m.faces = [struct.unpack('<4H', r.take(8)) for _ in range(nf)]
        m.collapse_wedges = words()
        nw = r.ci(); m.wedges = [struct.unpack('<HBB', r.take(4)) for _ in range(nw)]
        nm = r.ci(); m.materials = [struct.unpack('<Ii', r.take(8)) for _ in range(nm)]
        nsf = r.ci(); r.take(8 * nsf) if nsf else None
        m.model_verts, m.special_verts = r.i32(), r.i32()
        for _ in range(6): r.take(4)
        m.remap = words(); m.old_frame_verts = r.i32()
    m.end = r.p; m.log = r.log
    if r.p - ex['offset'] != ex['size']:
        raise ValueError(f"decoder consumed {r.p - ex['offset']} of {ex['size']} bytes")
    return m


def meshes(p):
    return [ex for ex in p.exports if p.class_name_of(ex['cls']) in ('Mesh', 'LodMesh') and ex['size'] > 0]


def check(system, pkgs, limit=0):
    from serialize_check import Runner
    run = Runner(system); schema = load_schema(); ok = bad = 0
    for pkg in pkgs:
        p = uepkg.Package(pkg)
        for ex in meshes(p):
            label = f"{os.path.basename(pkg)}:{ex['name']}"
            try:
                m = decode(p, ex, schema)
            except Exception as e:
                print(f'DECODE {label}: {e}'); bad += 1; continue
            status, used, trace = run.export(p, ex)
            if status != 'OK': print(f'EMU {label}: {status}'); bad += 1; continue
            emu_reads = [(pos, n) for pos, n, kind, caller, tags in trace if n and not kind.startswith(('seek', 'tag'))]
            problems = []
            if m.c3d_span:
                s, e = m.c3d_span
                mine = [x for x in m.log if s <= x[0] < e]; theirs = [x for x in emu_reads if s <= x[0] < e]
                if mine != theirs:
                    i = next((k for k, (a, b) in enumerate(zip(mine, theirs)) if a != b), min(len(mine), len(theirs)))
                    problems.append(f'C3D reads differ at #{i} of {len(theirs)}: {mine[i:i + 2]} vs {theirs[i:i + 2]}')
            if not problems:
                # Stock part: the original skips what it does not need (lazy arrays it seeks past; the tagged properties are read
                # by the Python stand-in, not traced). So every byte it reads must be read here too, and every byte read only
                # here must lie in a range the original skipped by seeking, or before its first traced read.
                cover = lambda reads: {b for pos, n in reads for b in range(pos, pos + n)}
                mine, theirs = cover(m.log), cover(emu_reads)
                skipped = [(pos, int(kind[5:])) for pos, n, kind, caller, tags in trace if kind.startswith('seek:') and int(kind[5:]) > pos]
                first = min(theirs) if theirs else ex['offset'] + ex['size']
                if theirs - mine: problems.append(f'{len(theirs - mine)} bytes the original reads are not read here')
                extra = [b for b in mine - theirs if b >= first and not any(s <= b < e for s, e in skipped)]
                if extra: problems.append(f'{len(extra)} bytes read here that the original neither reads nor skips (first at +{min(extra) - ex["offset"]})')
            if problems: print(f'DIFF {label}: ' + '; '.join(problems)); bad += 1
            else: ok += 1
            if limit and ok + bad >= limit: break
        if limit and ok + bad >= limit: break
    print(f'{ok} meshes identical to the original, {bad} not')
    return 0 if bad == 0 else 1


def bone_tree(b, depth=0, out=None):
    out = [] if out is None else out
    out.append(f"{'  ' * depth}{b['name']}  (anims {len(b['anims'])}, poskeys {sum(len(a['poskeys']) for a in b['anims'])}, "
               f"rotkeys {sum(len(a['rotkeys']) for a in b['anims'])})")
    for c in b['children']: bone_tree(c, depth + 1, out)
    return out


def main():
    ap = argparse.ArgumentParser(); sub = ap.add_subparsers(dest='cmd', required=True)
    s = sub.add_parser('info'); s.add_argument('pkg'); s.add_argument('mesh')
    s = sub.add_parser('dump'); s.add_argument('pkg'); s.add_argument('mesh'); s.add_argument('--json')
    s = sub.add_parser('check'); s.add_argument('system'); s.add_argument('pkgs', nargs='+'); s.add_argument('--limit', type=int, default=0)
    a = ap.parse_args()
    if a.cmd == 'check': return check(a.system, a.pkgs, a.limit)
    p = uepkg.Package(a.pkg)
    ex = next(x for x in meshes(p) if x['name'] == a.mesh)
    m = decode(p, ex)
    if a.cmd == 'dump':
        text = json.dumps(m.c3d, indent=1)
        if a.json: open(a.json, 'w').write(text)
        else: print(text)
        return 0
    print(f"{m.cls} {m.name}: stock verts {m.nverts} (FrameVerts {m.frame_verts} x AnimFrames {m.anim_frames}), "
          f"{len(m.seqs)} sequences, C3D {'yes' if m.c3d else 'no'}")
    if m.cls == 'LodMesh': print(f"  stock LOD: {len(m.faces)} faces, {len(m.wedges)} wedges, {m.model_verts} model verts")
    if m.c3d:
        c = m.c3d
        print(f"  C3D '{c['name']}': {len(c['tris'])} tris, {len(c['trivertices'])} tri vertices, {len(c['uvs'])} uvs, "
              f"{len(c['textures'])} textures, {len(c['materials'])} materials")
        print(f"  {len(c['animinfo'])} animations: " + ', '.join(x['name'] for x in c['animinfo'][:12]) + (' ...' if len(c['animinfo']) > 12 else ''))
        print(f"  {len(c['meshanims'])} mesh animations, {len(c['skinanims'])} skin animations, {len(c['attachpoints'])} attach points, "
              f"{len(c['altmeshes'])} alternate meshes, {len(c['ikchains'])} IK chains")
        print('  bones:'); print('\n'.join('    ' + x for x in bone_tree(c['rootbone'])))
    return 0


if __name__ == '__main__':
    sys.exit(main())
