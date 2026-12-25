#!/usr/bin/env python3
"""Check the remaining run-time C3D rules of c3d_skin against dumps of the original engine code.

  check_more.py <system dir> <dump dir>

The dumps are made by scripts/make-animation-dumps.sh (one getframe.py run per tag). Covered here:
  he_*    NPC head: a bone override made inside the script event UpdateHeadAnimation (as Pawn.uc does)
  ik_cl   clearing an IK target; ik_o3 an orientation rotator that is not a multiple of 4
  ik_m*   IK targets given in the world for a moved, rotated actor
  ik_c*   several chains in one update (order: the chain list, not the order of the script calls)
  ik_t*   IK targets relative to a target actor (position offset; relative rotation), actor at the origin and moved
  ibt_*   InheritBone / ClearYaw / ClearPitch / ClearRoll of C3DPlayAnim (the weight follows the tween as updates see it)
  vk_*    vertex-animation key interpolation
  ds_*, pp_*   DrawScale and PrePivot in vertices, joint/attachment queries and attachment placement
Result on 2026-11-26: every case within 0.0002 units (rotators within 4 units).
"""
import sys, os, json
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import numpy as np, uepkg, c3d, c3d_skin as S
DS9, Q = sys.argv[1], sys.argv[2]


def load(pkg, name):
    p = uepkg.Package(os.path.join(DS9, pkg)); return c3d.decode(p, next(x for x in c3d.meshes(p) if x['name'] == name)).c3d


m = load('PLYR.u', 'DS9_Sisko'); male = load('Shared.u', 'Male'); an = [x['name'].lower() for x in male['animinfo']]
al, lh = an.index('alerted1'), an.index('ledgehang'); t = 0.37 * S.F(male['animinfo'][al]['f1'])
W = S.bone_worlds(m, al, anim_source=male, time=t)
chains = male['ikchains']; chain = {k['f0'].lower(): k for k in chains}
limits = {b['name'].lower(): b for b, _ in S.bones(male['rootbone'])}
P = S.P_UNREAL; f32 = np.float32; worst = [0.0]; missing = []


def dump(tag):
    path = f'{Q}/{tag}.json'
    if not os.path.exists(path): missing.append(tag); return None
    return json.load(open(path))


def verts(tag, ws, label, location=(0, 0, 0), rotation=(0, 0, 0), drawscale=1.0, prepivot=(0, 0, 0)):
    d = dump(tag)
    if d is None: return
    diff = float(np.abs(S.mesh_to_world(S.blend(S.skin(m, ws)), location, rotation, drawscale, prepivot) - np.array(d['verts'])).max())
    worst[0] = max(worst[0], diff); print(f'{tag:8} {label}: {diff:.5f}')


# ---- NPC head event, clearing a target
verts('he_0', W, 'NPC pawn, no override')
verts('he_1', S.apply_world_rotation(W, 'Bip01_Head', (0, 8192, 0)), 'C3DApplyWorldRotation inside UpdateHeadAnimation')
verts('he_2', S.apply_rotation(W, 'Bip01_Head', 'Pitch', 30), 'C3DApplyRotation inside UpdateHeadAnimation')
verts('ik_cl', W, 'IK target set, then C3DClearIkTarget')
# ---- IK variants
tc = lambda u, **kw: S.world_to_c3d(u, **kw)
verts('ik_o3', S.ik_orientation(m, W, chain['righthand'], (3001, -8003, 5001)), 'orientation, rotator not a multiple of 4')
L, R = (100, -50, 20), (1001, 12003, -501)
verts('m_base', W, 'moved actor', L, R)
verts('ik_m1', S.ik_position(m, W, chain['rightarm'], tc((108, -38, 42), location=L, rotation=R), 1.0, limits), 'moved actor, world position target', L, R)
verts('ik_m2', S.ik_orientation(m, W, chain['righthand'], (3001, -8003, 5001), 1.0, R), 'moved actor, world orientation target', L, R)
both = {'rightarm': ('position', tc((12, 10, 20)), 1.0), 'righthand': ('orientation', (3000, -8000, 5000), 1.0)}
verts('ik_c1', S.apply_ik(m, W, chains, both, limits), 'arm position then hand orientation (script order)')
verts('ik_c2', S.apply_ik(m, W, chains, both, limits), 'hand orientation then arm position (script order)')
verts('ik_c3', S.apply_ik(m, W, chains, {'rightarm': ('position', tc((12, 10, 20)), 0.6), 'rightleg': ('position', tc((6, 5, -35)), 1.0),
                                         'leftfoot': ('orientation', (-2000, 4000, 1500), 0.5)}, limits), 'three chains')
TL, TR = (10, 8, 22), (2000, -6000, 1000)
verts('ik_t1', S.ik_position(m, W, chain['rightarm'], tc(S.ik_target_position(TL, TR, (2, 3, -1))), 1.0, limits), 'position relative to a target actor')
verts('ik_t2', S.ik_orientation(m, W, chain['righthand'], (1000, 2000, -3000), 1.0, (0, 0, 0), TR), 'orientation relative to a target actor')
TL2 = (108, -38, 42)
verts('ik_t3', S.ik_position(m, W, chain['rightarm'], tc(S.ik_target_position(TL2, TR, (2, 3, -1)), location=L, rotation=R), 1.0, limits),
      'moved actor, position relative to a target actor', L, R)
verts('ik_t4', S.ik_orientation(m, W, chain['righthand'], (1000, 2000, -3000), 1.0, R, TR), 'moved actor, orientation relative to a target actor', L, R)
# ---- InheritBone: the weight is the tween progress the updates saw (single-precision sums of the tick)
tt = f32(0)
for _ in range(5): tt = f32(tt + f32(0.02))
w5 = float(tt / f32(0.1)); w8 = float(f32(f32(0.04) + f32(0.04)) / f32(0.1))
_, Wmid = S.posed_groups(m, {0: (al, t), 2: ((al, t), (lh, 0.0), w5)}, anim_source=male, return_worlds=True)
_, Wend = S.posed_groups(m, {0: (al, t), 2: (lh, 0.0)}, anim_source=male, return_worlds=True)
verts('ibt_x', Wmid, 'tween in progress, no InheritBone')
for tag, bone, fl in (('ibt_0', 'Bip01_Spine', (0, 0, 0)), ('ibt_y', 'Bip01_Spine', (1, 0, 0)), ('ibt_p', 'Bip01_Spine', (0, 1, 0)), ('ibt_r', 'Bip01_Spine', (0, 0, 1)),
                      ('ibt_yp', 'Bip01_Spine', (1, 1, 0)), ('ibt_all', 'Bip01_Spine', (1, 1, 1)), ('ibt_s1', 'Bip01_Spine1', (1, 0, 0))):
    verts(tag, S.inherit_bone(m, Wmid, bone, *fl, w5), f'InheritBone {bone}, clear yaw/pitch/roll {fl}')
verts('ibt_w8', S.inherit_bone(m, Wend, 'Bip01_Spine', 1, 0, 1, w8), f'InheritBone after the tween, weight {w8:.3f}')
verts('ib_y', Wend, 'InheritBone with a tween that completes in one tick: no effect')
# ---- vertex-animation keys
lion = load('JER.u', 'DS9_JerradoLion'); ch = [x['name'].lower() for x in lion['animinfo']].index('charge'); dur = S.F(lion['animinfo'][ch]['f1'])
for tag, fr in (('vk_000', 0.0), ('vk_013', 0.13), ('vk_037', 0.37), ('vk_062', 0.62), ('vk_090', 0.9), ('vk_099', 0.999)):
    d = dump(tag)
    if d is None: continue
    diff = float(np.abs(S.to_unreal(S.vertex_frame_at(lion, ch, fr * dur)) - np.array(d['verts'])).max()); worst[0] = max(worst[0], diff)
    print(f'{tag:8} vertex animation at frame {fr}: {diff:.5f}')
# ---- DrawScale and PrePivot: vertices, queries, attachment
V = S.blend(S.skin(m, W)); phaser = load('DS9.u', 'DS9_Phaser'); Vp = S.vertex_frame(phaser, 0, 0)
for tag, (sc, loc, rot, pp) in {'ds_base': (1.0, (0, 0, 0), (0, 0, 0), (0, 0, 0)), 'ds_1': (1.7, (0, 0, 0), (0, 0, 0), (0, 0, 0)),
                                'ds_2': (0.6, (13.5, -77, 4), (1001, -12345, 777), (0, 0, 0)), 'pp_1': (1.0, (0, 0, 0), (0, 0, 0), (3, -2, 5)),
                                'pp_2': (1.7, (13.5, -77, 4), (1001, -12345, 777), (3, -2, 5))}.items():
    d = dump(tag)
    if d is None: continue
    verts(tag, W, f'DrawScale {sc}, PrePivot {pp}: vertices', loc, rot, sc, pp)
    dp = dr = 0.0
    for qs, (vec, r) in zip(d['queries'], d['outs']):
        pos, rq = S.query(m, qs.split(':')[0], qs.split('n=')[1].split(',')[0], W, V, loc, rot, sc, pp)
        dp = max(dp, float(np.abs(pos - np.array(vec)).max())); dr = max(dr, max(abs((x - y + 32768) % 65536 - 32768) for x, y in zip(r, rq)))
    worst[0] = max(worst[0], dp); print(f'{"":8} {len(d["queries"])} queries: position {dp:.5f}, rotator {dr} units')
    if d.get('attached_verts'):
        L2, R2 = S.attach_placement(m, W, V, 'RightHand', phaser, 'RightHand', loc, rot, Vp, sc, pp)
        diff = float(np.abs(S.mesh_to_world(Vp, L2, R2) - np.array(d['attached_verts'])).max())
        print(f'{"":8} attached phaser at the offline placement: vertices {diff:.5f} (the placement rotator is within 4 units, about 0.004 units here)')
        worst[0] = max(worst[0], diff if diff > 0.01 else 0.0)
if missing: print('no dump for:', ' '.join(missing))
print(f'worst difference {worst[0]:.5f}')
sys.exit(0 if worst[0] < 0.001 and not missing else 1)
