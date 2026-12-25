#!/usr/bin/env python3
"""Write poses of a skinned C3D mesh for the native C3DMesh class to play back (experiment E3 of docs/GATE3_DESIGN.md).

  c3d_pose.py <system dir> <Pkg.u:Mesh> <Anim> <frames> <out.txt> [--alt Shared.u:Male]

Output (text): "<vertices> <frames>", then the bind pose (the frame c3d_to_3d.py writes for a skinned mesh, unquantised),
then <frames> poses of <Anim> evenly spaced over its length; one "x y z" per vertex, in the mesh's Unreal axes
(C3D (x, y, z) -> (-z, -x, y), the change the original engine applies to GetFrame's output). Vertex order is the C3D one.
The poses come from c3d_skin.py, which reproduces the original engine (docs/FORMAT.md).
"""
import os, struct, sys
import numpy as np
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d, c3d_skin as S


def load(system, spec):
    pkg, name = spec.split(':'); p = uepkg.Package(os.path.join(system, pkg))
    return c3d.decode(p, next(x for x in c3d.meshes(p) if x['name'] == name))


def unreal(pts, n):
    P = np.array([sum(q * wt for q, wt, _ in pts[v]) for v in range(n)])
    return np.stack([-P[:, 2], -P[:, 0], P[:, 1]], axis=1)


def main():
    a = [x for x in sys.argv[1:] if not x.startswith('--')]
    if len(a) < 5: sys.exit(__doc__)
    system, spec, anim, nframes, out = a[0], a[1], a[2], int(a[3]), a[4]
    alt = sys.argv[sys.argv.index('--alt') + 1] if '--alt' in sys.argv else 'Shared.u:Male'
    m = load(system, spec); c = m.c3d; n = m.model_verts
    # the pose without an animation: the mesh's own first animation at its first key; a vertex animation where it has vertex
    # keys (as the original plays it), the skeleton otherwise
    if c['meshanims'] and c['meshanims'][0]['f0']: V = S.vertex_frame(c, 0, 0)
    else: V = S.blend(S.skin(c, S.bone_worlds(c, 0, key=0) if c['rootbone']['anims'] else S.bone_worlds(c)))
    bind = np.stack([-V[:, 2], -V[:, 0], V[:, 1]], axis=1)
    names = [x['name'].lower() for x in c['animinfo']]; source = None
    if anim.lower() in names: idx = names.index(anim.lower())
    else:
        source = load(system, alt).c3d; idx = [x['name'].lower() for x in source['animinfo']].index(anim.lower())
    duration = struct.unpack('<f', bytes.fromhex((source or c)['animinfo'][idx]['f1']))[0]
    with open(out, 'w') as f:
        f.write(f'{n} {nframes}\n')
        for x, y, z in bind: f.write(f'{x:.5f} {y:.5f} {z:.5f}\n')
        for k in range(nframes):
            for x, y, z in unreal(S.posed(c, idx, anim_source=source, time=k / nframes * duration), n): f.write(f'{x:.5f} {y:.5f} {z:.5f}\n')
    print(f'{spec}: {n} vertices, {nframes} poses of {anim} ({duration:.2f} s) -> {out}')


if __name__ == '__main__':
    main()
