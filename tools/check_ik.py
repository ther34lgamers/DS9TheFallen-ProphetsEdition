#!/usr/bin/env python3
"""Check c3d_skin's IK (ik_position, ik_orientation) against dumps of the original's C3DApplyIK (FUN_1048d930).

  check_ik.py <system dir> <dump dir>

Dumps (DS9_Sisko as a player pawn, the game's order; see check_bone_overrides.py), each `getframe.py "$DS9" $B <natives> --dump DIR/<tag>.json`:
  B="--player --anim Alerted1 --frame 0.37 --native C3DIsBoned --dt 0.3 --late-native C3DUpdateAnimationState:o=self"
  prot_base  (no natives)
  ik_a1  --late-native 'C3DSetIkTargetPositionAbs:n=RightArm,v=12/10/20,f=1.0'      ik_a2  the same with f=0.6
  ik_a3  --late-native 'C3DSetIkTargetPositionAbs:n=LeftArm,v=20/-15/35,f=1.0'
  ik_l1  --late-native 'C3DSetIkTargetPositionAbs:n=RightLeg,v=6/5/-35,f=1.0'
  ik_l2  --late-native 'C3DSetIkTargetPositionAbs:n=LeftLeg,v=-4/-6/-38,f=0.35'
  ik_b0  --late-native 'C3DApplyIKOnBasePose:n=RightArm,i=0' --late-native 'C3DSetIkTargetPositionAbs:n=RightArm,v=12/10/20,f=1.0'
  ik_o1  --late-native 'C3DSetIkTargetOrientationAbs:n=RightHand,r=3000/-8000/5000,f=1.0'
  ik_o2  --late-native 'C3DSetIkTargetOrientationAbs:n=LeftFoot,r=-2000/4000/1500,f=0.5'
Result on 2026-11-26: every case within 0.0001 units (the IK moves vertices by 3.5 to 44 units).
"""
import sys, os, json
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import numpy as np, uepkg, c3d, c3d_skin as S
DS9, Q = sys.argv[1], sys.argv[2]


def load(pkg, name):
    p = uepkg.Package(os.path.join(DS9, pkg)); return c3d.decode(p, next(x for x in c3d.meshes(p) if x['name'] == name)).c3d


m = load('PLYR.u', 'DS9_Sisko'); male = load('Shared.u', 'Male')
ai = [x['name'].lower() for x in male['animinfo']].index('alerted1'); t = 0.37 * S.F(male['animinfo'][ai]['f1'])
W = S.bone_worlds(m, ai, anim_source=male, time=t)
chains = {k['f0'].lower(): k for k in male['ikchains']}
limits = {b['name'].lower(): b for b, _ in S.bones(male['rootbone'])}          # the joint limits come from the mesh that owns the chain
G0 = np.array(json.load(open(f'{Q}/prot_base.json'))['verts'])
tc = lambda u: S.P_UNREAL.T @ np.array(u, float)                                # Unreal -> C3D character space (actor at the origin)
cases = [('ik_a1', lambda: S.ik_position(m, W, chains['rightarm'], tc((12, 10, 20)), 1.0, limits)),
         ('ik_a2', lambda: S.ik_position(m, W, chains['rightarm'], tc((12, 10, 20)), 0.6, limits)),
         ('ik_a3', lambda: S.ik_position(m, W, chains['leftarm'], tc((20, -15, 35)), 1.0, limits)),
         ('ik_l1', lambda: S.ik_position(m, W, chains['rightleg'], tc((6, 5, -35)), 1.0, limits)),
         ('ik_l2', lambda: S.ik_position(m, W, chains['leftleg'], tc((-4, -6, -38)), 0.35, limits)),
         ('ik_b0', lambda: S.ik_position(m, W, chains['rightarm'], tc((12, 10, 20)), 1.0, limits, from_base_pose=False)),
         ('ik_o1', lambda: S.ik_orientation(m, W, chains['righthand'], (3000, -8000, 5000), 1.0)),
         ('ik_o2', lambda: S.ik_orientation(m, W, chains['leftfoot'], (-2000, 4000, 1500), 0.5))]
worst = 0.0
for tag, fn in cases:
    path = f'{Q}/{tag}.json'
    if not os.path.exists(path): print(f'{tag}: no dump'); continue
    G = np.array(json.load(open(path))['verts']); d = float(np.abs(S.to_unreal(S.blend(S.skin(m, fn()))) - G).max()); worst = max(worst, d)
    print(f'{tag}: the original moved vertices by up to {np.abs(G - G0).max():.3f}; offline differs by {d:.5f}')
sys.exit(0 if worst < 0.001 else 1)
