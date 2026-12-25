#!/usr/bin/env python3
"""The C++ C3D evaluation (src/native/DS9Native/C3DEval.h) against dumps of the original engine.

  c3d_cases.py scenario                     print the scenario file for `ucc Engine.DS9C3DEval` (one case per line)
  c3d_cases.py compare <dumps> <results> [<obj dir>]
                                            compare the commandlet's results with the dumps of the same cases

The cases are those of scripts/make-animation-dumps.sh (its tags; each dump is one run of the original code in the
emulator, tools/getframe.py) plus four facial-animation runs kept as OBJ files (`getframe.py --native C3DPlaySkinAnim
--native 'C3DSetSkinAnim:n=$0,n=blink,f=<time>,f=<weight>' --obj <obj dir>/blink_<time>_<weight>.obj`).
scripts/c3d-check.sh runs both steps. Needs numpy for nothing: plain Python.
"""
import json, os, struct, sys

SISKO = 'mesh=PLYR.DS9_Sisko'
B = SISKO + ' anim=Alerted1,f,0.37'
M = 'actor=100,-50,20,1001,12003,-501,1,0,0,0'
f32 = lambda x: struct.unpack('<f', struct.pack('<f', x))[0]


def weights():
    """InheritBone: the weight is the tween progress the updates saw, in single-precision sums of the tick."""
    tt = 0.0
    for _ in range(5): tt = f32(tt + f32(0.02))
    return f32(tt / f32(0.1)), f32(f32(f32(0.04) + f32(0.04)) / f32(0.1))


def cases():
    w5, w8 = weights()
    c = {'prot_base': B, 'm_base': f'{SISKO} {M} anim=Alerted1,f,0.37', 'he_0': B, 'ik_cl': B,
         'prot_p30': B + ' rot=Bip01_Head,pitch,30', 'prot_y20': B + ' rot=Bip01_R_UpperArm,yaw,20', 'prot_r15': B + ' rot=Bip01_R_UpperArm,roll,15',
         'prot_w': B + ' wrot=Bip01_Head,0,8192,0', 'prot_w2': B + ' wrot=Bip01_R_UpperArm,1000,-3000,2000', 'prot_w3': B + ' wrot=Bip01_Spine1,-2001,5003,701',
         'prot_rm1': B + ' rm=Bip01_Head,1,0,0', 'prot_rm2': B + ' rm=Bip01_R_UpperArm,0,1,1', 'prot_rm3': B + ' rm=Bip01_Spine2,1,1,1',
         'he_1': B + ' wrot=Bip01_Head,0,8192,0', 'he_2': B + ' rot=Bip01_Head,pitch,30',
         'ik_a1': B + ' ikpos=RightArm,12,10,20,1.0,1 ik', 'ik_a2': B + ' ikpos=RightArm,12,10,20,0.6,1 ik',
         'ik_a3': B + ' ikpos=LeftArm,20,-15,35,1.0,1 ik', 'ik_l1': B + ' ikpos=RightLeg,6,5,-35,1.0,1 ik',
         'ik_l2': B + ' ikpos=LeftLeg,-4,-6,-38,0.35,1 ik', 'ik_b0': B + ' ikpos=RightArm,12,10,20,1.0,0 ik',
         'ik_o1': B + ' ikrot=RightHand,3000,-8000,5000,1.0 ik', 'ik_o2': B + ' ikrot=LeftFoot,-2000,4000,1500,0.5 ik',
         'ik_o3': B + ' ikrot=RightHand,3001,-8003,5001,1.0 ik',
         'ik_m1': f'{SISKO} {M} anim=Alerted1,f,0.37 ikpos=RightArm,108,-38,42,1.0,1 ik',
         'ik_m2': f'{SISKO} {M} anim=Alerted1,f,0.37 ikrot=RightHand,3001,-8003,5001,1.0 ik',
         'ik_c1': B + ' ikpos=RightArm,12,10,20,1.0,1 ikrot=RightHand,3000,-8000,5000,1.0 ik',
         'ik_c2': B + ' ikrot=RightHand,3000,-8000,5000,1.0 ikpos=RightArm,12,10,20,1.0,1 ik',
         'ik_c3': B + ' ikpos=RightArm,12,10,20,0.6,1 ikpos=RightLeg,6,5,-35,1.0,1 ikrot=LeftFoot,-2000,4000,1500,0.5 ik',
         'ik_t1': B + ' ikposrel=RightArm,10,8,22,2000,-6000,1000,2,3,-1,1.0 ik',
         'ik_t2': B + ' ikrotrel=RightHand,2000,-6000,1000,1000,2000,-3000,1.0 ik',
         'ik_t3': f'{SISKO} {M} anim=Alerted1,f,0.37 ikposrel=RightArm,108,-38,42,2000,-6000,1000,2,3,-1,1.0 ik',
         'ik_t4': f'{SISKO} {M} anim=Alerted1,f,0.37 ikrotrel=RightHand,2000,-6000,1000,1000,2000,-3000,1.0 ik'}
    T = SISKO + ' group=0,BaseReady,0'
    c.update({'tw03': T + ' tween=2,BaseReady,0,LedgeHang,0,0.3 groups', 'tw05': T + ' tween=2,BaseReady,0,LedgeHang,0,0.5 groups',
              'tw10': T + ' group=2,LedgeHang,0 groups', 'tw20': T + ' group=2,LedgeHang,0.2 groups'})
    G = SISKO + ' group=0,Alerted1,f0.37'
    mid = f'{G} tween=2,Alerted1,f0.37,LedgeHang,0,{w5!r} groups'; end = G + ' group=2,LedgeHang,0 groups'
    spine = ' '.join(f'query=C3DGetJointLocalPos,Bip01_{b}' for b in ('Pelvis', 'Spine', 'Spine1', 'Spine2', 'Neck', 'R_UpperArm'))
    c.update({'ibt_x': mid, 'ib_y': f'{end} {spine}', 'ibt_w8': f'{end} inherit=Bip01_Spine,1,0,1,{w8!r}'})
    for tag, bone, fl in (('ibt_0', 'Bip01_Spine', '0,0,0'), ('ibt_y', 'Bip01_Spine', '1,0,0'), ('ibt_p', 'Bip01_Spine', '0,1,0'), ('ibt_r', 'Bip01_Spine', '0,0,1'),
                          ('ibt_yp', 'Bip01_Spine', '1,1,0'), ('ibt_all', 'Bip01_Spine', '1,1,1'), ('ibt_s1', 'Bip01_Spine1', '1,0,0')):
        c[tag] = f'{mid} inherit={bone},{fl},{w5!r}'
    # which kind of animation plays: an own animation with vertex keys is a vertex animation, also on a skinned mesh;
    # the same mesh plays a borrowed animation on its skeleton
    c.update({'va_ross': 'mesh=PAWNAI.AdRoss anim=BaseReference,f,0', 'va_ross_idle': 'mesh=PAWNAI.AdRoss anim=Idle1,f,0.3',
              'va_palm': 'mesh=BAJ.Baj_PalmTree anim=Sway,f,0.37', 'va_tricorder': 'mesh=DS9.DS9_Tricorder anim=FedTricorder,f,0'})
    for tag, fr in (('vk_000', 0.0), ('vk_013', 0.13), ('vk_037', 0.37), ('vk_062', 0.62), ('vk_090', 0.9), ('vk_099', 0.999)):
        c[tag] = f'mesh=JER.DS9_JerradoLion anim=charge,f,{fr}'
    Q = ' '.join(f'query={n},{x}' for n, x in (('C3DGetAttachPtCoords', 'RightHand'), ('C3DGetJointWorldPos', 'Bip01_Head'), ('C3DGetJointLocalPos', 'Bip01_Head'),
                                               ('C3DGetAttachPtOffset', 'LeftHand'), ('C3DGetJointWorldPosRel', 'Bip01_L_Forearm')))
    AT = ' attach=DS9.DS9_Phaser,RightHand,RightHand'
    for tag, actor, more in (('ds_base', '0,0,0,0,0,0,1,0,0,0', ''), ('ds_1', '0,0,0,0,0,0,1.7,0,0,0', ''), ('ds_2', '13.5,-77,4,1001,-12345,777,0.6,0,0,0', AT),
                             ('pp_1', '0,0,0,0,0,0,1,3,-2,5', ''), ('pp_2', '13.5,-77,4,1001,-12345,777,1.7,3,-2,5', AT)):
        c[tag] = f'{SISKO} actor={actor} anim=Alerted1,f,0.37 {Q}{more}'
    for t, w in (('0.5', '1.0'), ('0.01', '1.0'), ('0.01', '0.5'), ('0.025', '0.3')):
        c[f'blink_{t}_{w}'] = f'{SISKO} anim=BaseReference,f,0 skin=blink,{t},{w}'
    return c


def result(path):
    out = {'V': [], 'Q': [], 'B': [], 'P': []}
    for l in open(path):
        p = l.split()
        if p: out[p[0]].append([float(x) for x in p[1:]])
    return out


def maxdiff(a, b):
    if len(a) != len(b): return float('inf')
    return max((abs(x - y) for r, q in zip(a, b) for x, y in zip(r, q)), default=0.0)


def compare(dumps, results, objs):
    worst = 0.0; bad = []; n = 0
    for tag in cases():
        rp = os.path.join(results, tag + '.txt')
        if not os.path.exists(rp): bad.append(f'{tag}: no result'); continue
        r = result(rp); note = ''
        if tag.startswith('blink_'):
            op = os.path.join(objs or '', tag + '.obj')
            if not os.path.exists(op): bad.append(f'{tag}: no dump'); continue
            ref = [[float(x) for x in l.split()[1:4]] for l in open(op) if l.startswith('v ')]
            d = maxdiff([[x, -z, y] for x, y, z in ref], r['V']); limit = 0.0003            # the OBJ has four decimals, Y up
        else:
            dp = os.path.join(dumps, tag + '.json')
            if not os.path.exists(dp): bad.append(f'{tag}: no dump'); continue
            g = json.load(open(dp)); d = maxdiff(g['verts'], r['V']); limit = 0.001
            if g.get('queries'):
                qp = maxdiff([o[0] for o in g['outs']], [q[:3] for q in r['Q']])
                qr = max((abs((x - y + 32768) % 65536 - 32768) for o, q in zip(g['outs'], r['Q']) for x, y in zip(o[1], q[3:])), default=0)
                note += f'; {len(r["Q"])} queries: position {qp:.5f}, rotator {qr:.0f} units'
                if qp > 0.001 or qr > 4 or len(r['Q']) != len(g['outs']): bad.append(f'{tag}: queries differ')
            if g.get('attached_verts'):
                da = maxdiff(g['attached_verts'], r['B']); note += f'; attached mesh {da:.5f}'
                if da > 0.01: bad.append(f'{tag}: attached mesh differs')          # the placement rotator is within 4 units of the original's
        n += 1; worst = max(worst, d)
        if d > limit: bad.append(f'{tag}: vertices differ by {d:.5f}')
        if '-v' in sys.argv: print(f'{tag:14} {len(r["V"])} vertices, largest difference {d:.5f}{note}')
    for b in bad: print(b)
    print(f'C3D evaluation: {n} cases against the original engine, largest vertex difference {worst:.5f} units, {len(bad)} problems')
    return 1 if bad else 0


if __name__ == '__main__':
    a = [x for x in sys.argv[1:] if not x.startswith('-')]
    if a[:1] == ['scenario']:
        for tag, ops in cases().items(): print(tag, ops)
    elif a[:1] == ['compare'] and len(a) >= 3: sys.exit(compare(a[1], a[2], a[3] if len(a) > 3 else None))
    else: sys.exit(__doc__)
