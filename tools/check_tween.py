#!/usr/bin/env python3
"""Check c3d_skin.posed_groups (animation groups and tweens) against dumps of the original.

  check_tween.py <system dir> <dump dir>

Dumps (DS9_Sisko as a player pawn: BaseReady on FullBody, LedgeHang played on UpperTorso with a 0.1 s tween):
  T="--player --anim BaseReady --native C3DPlayAnim:n=UpperTorso,n=LedgeHang,true,f=1.0,f=0.1,x,x,x,x --dt 0.1 --late-native C3DUpdateAnimationState:o=self"
  getframe.py "$DS9" $T --tick 0.03 --dump DIR/tw03.json      (mid-tween, weight 0.3)
  getframe.py "$DS9" $T --tick 0.05 --dump DIR/tw05.json      (weight 0.5)
  getframe.py "$DS9" $T --tick 0.1 --dump DIR/tw10.json       (tween finished: LedgeHang at 0)
  getframe.py "$DS9" $T --tick 0.1 --ticks 3 --dump DIR/tw20.json   (LedgeHang at 0.2 s)
Result on 2026-11-26: all within 0.00002 units (mid-tween was 0.006 before the quaternions were left un-normalised).
"""
import sys, os, json
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import numpy as np, uepkg, c3d, c3d_skin as S
DS9, Q = sys.argv[1], sys.argv[2]


def load(pkg, name):
    p = uepkg.Package(os.path.join(DS9, pkg)); return c3d.decode(p, next(x for x in c3d.meshes(p) if x['name'] == name)).c3d


m = load('PLYR.u', 'DS9_Sisko'); male = load('Shared.u', 'Male'); an = [x['name'].lower() for x in male['animinfo']]
br, lh = an.index('baseready'), an.index('ledgehang'); worst = 0.0
for tag, spec in (('tw03', {0: (br, 0.0), 2: ((br, 0.0), (lh, 0.0), 0.3)}), ('tw05', {0: (br, 0.0), 2: ((br, 0.0), (lh, 0.0), 0.5)}),
                  ('tw10', {0: (br, 0.0), 2: (lh, 0.0)}), ('tw20', {0: (br, 0.0), 2: (lh, 0.2)})):
    G = np.array(json.load(open(f'{Q}/{tag}.json'))['verts'])
    d = float(np.abs(S.to_unreal(S.posed_groups(m, spec, anim_source=male)) - G).max()); worst = max(worst, d)
    print(f'{tag}: max difference {d:.5f}')
sys.exit(0 if worst < 0.001 else 1)
