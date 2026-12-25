#!/usr/bin/env python3
"""Check c3d_skin's bone overrides (apply_rotation, apply_world_rotation, remove_rotation) against dumps of the original.

  check_bone_overrides.py <system dir> <dump dir>

The dumps come from getframe.py runs of DS9_Sisko as a player pawn, in the order the game uses (the player's
UpdatePlayerIK: C3DUpdateAnimationState, then the overrides; the renderer's update then re-skins a player):

  B="--player --anim Alerted1 --frame 0.37 --native C3DIsBoned --dt 0.3 --late-native C3DUpdateAnimationState:o=self"
  getframe.py "$DS9" $B --dump DIR/prot_base.json
  getframe.py "$DS9" $B --late-native 'C3DApplyRotation:n=Bip01_Head,n=Pitch,f=30' --dump DIR/prot_p30.json
  ... y20: Bip01_R_UpperArm Yaw 20; r15: Bip01_R_UpperArm Roll 15;
  w:  C3DApplyWorldRotation:n=Bip01_Head,r=0/8192/0;  w2: Bip01_R_UpperArm r=1000/-3000/2000;  w3: Bip01_Spine1 r=-2001/5003/701
  rm1: C3DRemoveRotation:n=Bip01_Head,true,false,false;  rm2: Bip01_R_UpperArm,false,true,true;  rm3: Bip01_Spine2,true,true,true
Result on 2026-11-26: all within 0.00004 units except rm1 (0.0006).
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
cases = {'base': W, 'p30': S.apply_rotation(W, 'Bip01_Head', 'Pitch', 30), 'y20': S.apply_rotation(W, 'Bip01_R_UpperArm', 'Yaw', 20),
         'r15': S.apply_rotation(W, 'Bip01_R_UpperArm', 'Roll', 15), 'w': S.apply_world_rotation(W, 'Bip01_Head', (0, 8192, 0)),
         'w2': S.apply_world_rotation(W, 'Bip01_R_UpperArm', (1000, -3000, 2000)), 'w3': S.apply_world_rotation(W, 'Bip01_Spine1', (-2001, 5003, 701)),
         'rm1': S.remove_rotation(m, W, 'Bip01_Head', 1, 0, 0), 'rm2': S.remove_rotation(m, W, 'Bip01_R_UpperArm', 0, 1, 1),
         'rm3': S.remove_rotation(m, W, 'Bip01_Spine2', 1, 1, 1)}
for tag, ws in cases.items():
    G = np.array(json.load(open(f'{Q}/prot_{tag}.json'))['verts'])
    print(f'{tag:5} max {np.abs(S.to_unreal(S.blend(S.skin(m, ws))) - G).max():.5f}')
