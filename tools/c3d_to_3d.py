#!/usr/bin/env python3
"""Write a C3D mesh from one of The Fallen's packages as a stock Unreal `.3d` import pair for UCC (`#exec MESH IMPORT`).

  c3d_to_3d.py export <pkg> <outdir> <Mesh> [<Mesh> ...] [--lod]   -> <outdir>/<Mesh>_a.3d, <Mesh>_d.3d and the #exec lines on stdout
                                                             (--lod: import as a LodMesh that never drops vertices)
  c3d_to_3d.py list <pkg>                                    which meshes are vertex-animated (exact) or skinned (one pose)

Vertex-animated C3D meshes convert without loss: a C3D vertex key is the stock packed vertex (x 11 bits, y 11, z 10) times
the mesh scale (C3DMESH field 2), in C3D axes. So the keys are written verbatim as animation frames, the scale goes into
MESHMAP SCALE (field 2 x 1/8, 1/8, 1/4) and the C3D-to-Unreal axis change (x, y, z) -> (-z, -x, y) into the mesh's
rotation origin. Triangles, wedges (UVs) and materials are the stock ones the mesh already carries.
Skinned meshes get a single frame (the bind pose, quantised): a placeholder so that script referring to the mesh compiles;
they need the native C3D evaluation at run time.
Not checked on a renderer yet: the sign convention of the rotation origin.
"""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d

PF = {0: 0, 0x100: 1, 0x4: 2, 0x2: 3, 0x40: 4, 0x1: 8}       # PolyFlags -> .3d triangle type (as tools/uepkg_mesh.py)


def frames(m):
    """(list of frames, each a list of packed 32-bit vertices; (sx, sy, sz) MESHMAP scale; exact?)"""
    c = m.c3d; s = c3d_scale(c)
    if vertex_animated(c):
        out = []
        for a in c['meshanims']:
            for key in a['f0']: out.append([struct.unpack('<I', bytes.fromhex(h))[0] for h in key['f1']])
        return out, (s / 8, s / 8, s / 4), True
    import numpy as np, c3d_skin as S
    V = S.blend(S.skin(c, S.bone_worlds(c, 0, key=0) if c['rootbone']['anims'] else S.bone_worlds(c)))
    if len(V) == 0: return [[0] * max(3, getattr(m, 'model_verts', 0) or m.frame_verts or 0)], (1 / 8, 1 / 8, 1 / 4), False
    span = float(np.abs(V).max()) or 1.0; k = span / 120.0                       # fit +-127 units of the packed range
    q = lambda v, bits, mul: int(round(v / k * mul)) & ((1 << bits) - 1)
    return [[q(x, 11, 8) | (q(y, 11, 8) << 11) | (q(z, 10, 4) << 22) for x, y, z in V]], (k / 8, k / 8, k / 4), False


def vertex_animated(c):
    """Vertex keys and no skeleton to speak of. (Characters have vertex keys as well, for faces, on top of 30 to 40 bones.)"""
    import c3d_skin as S
    return bool(c['meshanims'] and any(a['f0'] for a in c['meshanims'])) and len(S.bones(c['rootbone'])) <= 1


def c3d_scale(c): return struct.unpack('<f', bytes.fromhex(c['f2']))[0]


def triangles(m, nv):
    """The .3d triangle records of a decoded mesh: from the LOD faces/wedges of a LodMesh, or from the plain triangle list of
    a Mesh (20 bytes each in this game: 3 vertex indices, 3 UV pairs, PolyFlags, texture index). At least one is written."""
    tris = bytearray(); n = 0
    if getattr(m, 'faces', None):
        for w0, w1, w2, mat in m.faces:
            pf, tex = m.materials[mat]
            wedges = [m.wedges[w] for w in (w0, w1, w2)]
            tris += struct.pack('<3HBB6BBB', *[w[0] for w in wedges], PF.get(pf, 0), 0, *[x for w in wedges for x in (w[1], w[2])], tex, 0); n += 1
    else:
        for k in range(m.ntris):
            v0, v1, v2, u0, w0, u1, w1, u2, w2, pf, tex = struct.unpack_from('<3H6BIi', m.tris_raw, k * 20)
            if max(v0, v1, v2) >= nv: continue
            tris += struct.pack('<3HBB6BBB', v0, v1, v2, PF.get(pf, 0), 0, u0, w0, u1, w1, u2, w2, tex & 0xff, 0); n += 1
    if not n: tris += struct.pack('<3HBB6BBB', 0, 1, 2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0); n = 1      # nothing to draw: one degenerate triangle
    return bytes(tris), n


def stock_3d(m):
    """A mesh without C3D data, as it is stored: every animation frame, verbatim."""
    tris, n = triangles(m, m.frame_verts)
    head = struct.pack('<4H4I3I12s', n, m.frame_verts, 0, 0, 0, 0, 0, 0, 0, 0, 0, b'\0' * 12)
    return head + tris, struct.pack('<2H', m.anim_frames, m.frame_verts * 4) + m.verts_raw


def to_3d(m):
    fr, scale, exact = frames(m); nv = len(fr[0])
    tris, nt = triangles(m, nv)
    head = struct.pack('<4H4I3I12s', nt, nv, 0, 0, 0, 0, 0, 0, 0, 0, 0, b'\0' * 12)
    anim = struct.pack('<2H', len(fr), nv * 4) + b''.join(struct.pack(f'<{nv}I', *f) for f in fr)
    return bytes(head) + bytes(tris), anim, scale, exact, len(fr)


def exec_lines(name, folder, scale, nframes, lod=False, seqs=None):
    # rotation origin: the rotator whose axes are the columns of the C3D -> Unreal change, (x, y, z) -> (-z, -x, y):
    # X axis (C3D x) -> Unreal -Y, Y axis -> Unreal +Z, Z axis -> Unreal -X: yaw -90, roll -90 in Unreal's convention (bytes: 256 a turn)
    def seq_line(sq):
        nm, group, start, num, _, rate = sq
        if start + num > nframes: start, num = 0, 1          # a skeletal sequence: its frames exist only in the C3D data
        return f'#exec MESH SEQUENCE MESH={name} SEQ={nm} STARTFRAME={start} NUMFRAMES={num} RATE={rate:g}' + (f' GROUP={group}' if group and group != 'None' else '')
    return [f'#exec MESH IMPORT MESH={name} ANIVFILE={folder}\\{name}_a.3d DATAFILE={folder}\\{name}_d.3d X=0 Y=0 Z=0 MLOD={int(lod)}',
            f'#exec MESH ORIGIN MESH={name} X=0 Y=0 Z=0 YAW=-64 PITCH=0 ROLL=-64',
            f'#exec MESH SEQUENCE MESH={name} SEQ=All STARTFRAME=0 NUMFRAMES={nframes}'] + [seq_line(q) for q in (seqs or []) if q[0].lower() != 'all'] + [
            f'#exec MESHMAP SCALE MESHMAP={name} X={scale[0]:.6f} Y={scale[1]:.6f} Z={scale[2]:.6f}'] + (
            [f'#exec MESH LODPARAMS MESH={name} STRENGTH=0.0'] if lod else [])


def main():
    if len(sys.argv) < 3: sys.exit(__doc__)
    p = uepkg.Package(sys.argv[2]); by = {x['name'].lower(): x for x in c3d.meshes(p)}
    if sys.argv[1] == 'list':
        for x in c3d.meshes(p):
            m = c3d.decode(p, x)
            if m.c3d and m.cls == 'LodMesh':
                va = vertex_animated(m.c3d)
                print(f"{x['name']:40} {'vertex-animated (exact)' if va else 'skinned (placeholder pose)'}")
        return 0
    out = sys.argv[3]; os.makedirs(out, exist_ok=True); lod = '--lod' in sys.argv
    for name in [a for a in sys.argv[4:] if a != '--lod']:
        m = c3d.decode(p, by[name.lower()])
        if not m.c3d or m.cls != 'LodMesh': print(f'// {name}: not a C3D LodMesh'); continue
        d, a, scale, exact, n = to_3d(m)
        open(os.path.join(out, f'{m.name}_d.3d'), 'wb').write(d); open(os.path.join(out, f'{m.name}_a.3d'), 'wb').write(a)
        print('\n'.join(exec_lines(m.name, os.path.basename(out), scale, n, lod)) + ('' if exact else f'\n// {m.name}: skinned mesh, one placeholder frame'))
    return 0


if __name__ == '__main__':
    sys.exit(main())
