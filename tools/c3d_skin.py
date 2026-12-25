#!/usr/bin/env python3
"""Offline skinning of The Fallen's C3D meshes (bind pose), for checking the decoded skeleton and weights.

  c3d_skin.py bind <pkg> <MeshName> [--obj OUT.obj]    bind-pose vertices; report how well multi-bone vertices agree; write an OBJ
                                                       (stock LodMesh faces and UVs, which share the C3D vertex order)

Established (docs/FORMAT.md, "Skinning"):
  * C3D vertex i is stock LodMesh vertex i; C3D triangle k is stock face k (same corners).
  * Each C3DBONE lists the vertices it moves: f4 vertex indices, f2 offsets (C3DVECT3, in the bone's frame), f3 weights; the
    weights of every vertex sum to 1.
  * C3DTRMATRIX: 9 rotation values stored column-major, then a translation, then one more value (0 so far). matrix2 is the bone's
    bind transform relative to its parent; world = parent_world @ local.
  * position = sum over the vertex's bones of weight * (world_bone @ offset).
The rig pose is not matrix2 alone: each bone's local rotation is matrix2's times the transposed rotation of the animation key
(`posed`, verified against the original GetFrame: BaseReference key 0 matches to 0.0001 units). `bind` (matrix2 only) is kept for
comparison; its disagreement at shoulders and hips comes from matrix2 not being the rig pose.
"""
import argparse, collections, itertools, os, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import numpy as np
import uepkg, c3d

F = lambda h: struct.unpack('<f', bytes.fromhex(h))[0]
I = lambda h: struct.unpack('<i', bytes.fromhex(h))[0]


def matrix(rec):
    v = [F(x) for x in rec.values()]
    m = np.eye(4); m[:3, :3] = np.array(v[:9]).reshape(3, 3).T; m[:3, 3] = v[9:12]; return m


def bones(root):
    out = []
    def walk(b, parent):
        k = len(out); out.append((b, parent))
        for ch in b['children']: walk(ch, k)
    walk(root, -1)
    return out


def rotkey(packed_hex):
    """C3DCOMPQUAT (6 bytes) -> quaternion (x, y, z, w), as Engine.dll 0x104b3e70 decodes it: x = bits 0..10, y = bits 11..21
    (each n / 1023 - 1), z = bits 22..31 (n / 511 - 1), w = the following 16-bit word (n / 32767 - 1)."""
    b = bytes.fromhex(packed_hex); v = struct.unpack('<I', b[:4])[0]; w16 = struct.unpack('<H', b[4:6])[0]
    return np.array([(v & 0x7FF) / 1023.0 - 1, ((v >> 11) & 0x7FF) / 1023.0 - 1, (v >> 22) / 511.0 - 1, w16 / 32767.0 - 1])


def quat_matrix(q):
    x, y, z, w = q / np.linalg.norm(q)
    return np.array([[1 - 2 * (y * y + z * z), 2 * (x * y - z * w), 2 * (x * z + y * w)],
                     [2 * (x * y + z * w), 1 - 2 * (x * x + z * z), 2 * (y * z - x * w)],
                     [2 * (x * z - y * w), 2 * (y * z + x * w), 1 - 2 * (x * x + y * y)]])


def slerp(a, b, f):
    d = float(np.dot(a, b))
    if d < 0: b, d = -b, -d
    if d > 0.9995: q = a + f * (b - a); return q / np.linalg.norm(q)
    th = np.arccos(d); return (np.sin((1 - f) * th) * a + np.sin(f * th) * b) / np.sin(th)


def slerp_c3d(a, b, f):
    """The game's quaternion interpolation (Engine.dll FUN_104b4540 after the hemisphere flip of FUN_104b38a0), as written:
    inputs are NOT normalised and neither is the result (the matrix conversion divides by |q|²). Decoded 6-byte keys are
    off unit length by up to about 0.001, so normalising first gives a slightly different blend (0.006 units at a fingertip
    mid-tween); with the raw quaternions the tween matches to 0.00001."""
    d = float(np.dot(a, b))
    if d < 0: b, d = -b, -d
    if 1.0 - d <= 1e-6: return (1 - f) * a + f * b
    th = np.arccos(min(d, 1.0)); s = np.sin(th)
    return np.sin((1 - f) * th) / s * a + np.sin(f * th) / s * b


def sample(keys, t, value):
    """Interpolate a key list (each with 'time') at time t; value(key) gives the key's value; returns (a, b, fraction)."""
    if t is None or len(keys) == 1 or t <= F(keys[0]['time']): return value(keys[0]), value(keys[0]), 0.0
    for k0, k1 in zip(keys, keys[1:]):
        t0, t1 = F(k0['time']), F(k1['time'])
        if t < t1: return value(k0), value(k1), (t - t0) / (t1 - t0) if t1 > t0 else 0.0
    return value(keys[-1]), value(keys[-1]), 0.0


def char_scale(c):
    """C3DMESH's last field: the character scale (#exec MESH C3DIMPORT ... CHARSCALE=, e.g. 100 Male, 94 Female)."""
    return F(c['f19'])


def bone_worlds(c, anim=None, key=0, anim_source=None, time=None, pos_scale=None):
    """[(bone, parent index, world 4x4)] in tree order, C3D axes, character space. Each bone's local transform is
    matrix2 · Translate(position key) · R(rotation key)ᵀ; keys interpolated at `time` (seconds; slerp for rotations, linear for
    positions), or key index `key` if time is None; anim None gives matrix2 alone. Position keys from another mesh's animations
    are scaled by char_scale(c) / char_scale(source). `anim` is the animation's index in the mesh that holds the keys
    (anim_source: that mesh's C3DMESH; default: this mesh). Established against the original ULodMesh::GetFrame."""
    src = {b['name']: b for b, _ in bones((anim_source or c)['rootbone'])}
    if pos_scale is None:     # borrowed position keys are scaled by this character's scale over the source's (Kira 94 on Male 100)
        pos_scale = char_scale(c) / char_scale(anim_source) if anim_source is not None else 1.0
    bl = bones(c['rootbone']); world = []
    for b, parent in bl:
        local = matrix(b['matrix2'])
        s = src.get(b['name'])
        if anim is not None and s is not None and anim < len(s['anims']):
            an = s['anims'][anim]
            m2r = matrix(b['matrix2'])[:3, :3]
            if an['rotkeys']:
                if time is None: q = rotkey(an['rotkeys'][min(key, len(an['rotkeys']) - 1)]['quat']['packed'])
                else:
                    qa, qb, f = sample(an['rotkeys'], time, lambda k: rotkey(k['quat']['packed']))
                    q = slerp_c3d(qa, qb, f)
                local[:3, :3] = m2r @ quat_matrix(q).T
            if an['poskeys']:                                     # the position key is in the bone's own (matrix2) frame
                vec = lambda k: np.array([F(k['pos']['x']), F(k['pos']['y']), F(k['pos']['z'])])
                if time is None: pv = vec(an['poskeys'][min(key, len(an['poskeys']) - 1)])
                else: pa, pb, f = sample(an['poskeys'], time, vec); pv = pa + f * (pb - pa)
                local[:3, 3] += m2r @ (pv * pos_scale)
        world.append((world[parent] if parent >= 0 else np.eye(4)) @ local)
    return [(b, parent, w) for (b, parent), w in zip(bl, world)]


def skin(c, worlds):
    """{vertex: [(position, weight, bone name)]}: each bone's listed offsets (f2) transformed by its world matrix, with weights f3."""
    pts = collections.defaultdict(list)
    for b, _, w in worlds:
        for off, wt, v in zip(b['f2'], b['f3'], b['f4']):
            q = np.array([F(off['x']), F(off['y']), F(off['z']), 1.0])
            pts[I(v)].append(((w @ q)[:3], F(wt), b['name']))
    return pts


def blend(pts):
    """Skinned positions (C3D order) from skin()'s per-bone lists."""
    out = np.zeros((max(pts, default=-1) + 1, 3))
    for v, L in pts.items(): out[v] = sum(p * w for p, w, _ in L)
    return out


def posed(c, anim, key=0, anim_source=None, time=None, pos_scale=None):
    """{vertex: [(position, weight, bone)]} for an animation pose (see bone_worlds)."""
    return skin(c, bone_worlds(c, anim, key, anim_source, time, pos_scale))


def _local_parts(b, src_bone, anim, time):
    """(matrix2 rotation, quaternion, position key, matrix2 translation) of one bone for an animation at a time."""
    m2 = matrix(b['matrix2']); q = np.array([0.0, 0.0, 0.0, 1.0]); pv = np.zeros(3)
    if src_bone is not None and anim < len(src_bone['anims']):
        an = src_bone['anims'][anim]
        if an['rotkeys']:
            qa, qb, f = sample(an['rotkeys'], time, lambda k: rotkey(k['quat']['packed']))
            q = slerp_c3d(qa, qb, f)
        if an['poskeys']:
            pa, pb, f = sample(an['poskeys'], time, lambda k: np.array([F(k['pos'][x]) for x in 'xyz'])); pv = pa + f * (pb - pa)
    return m2[:3, :3], q, pv, m2[:3, 3]                    # q is left as decoded/interpolated: not unit length


def posed_groups(c, groups, anim_source=None, return_worlds=False):
    """Pose with animation groups, as a player pawn (ACTVE_PlayerPawn) is animated by C3DPlayAnim / C3DTweenAnim.

    groups: {group index: (anim, time)} or {group: ((anim, time), (anim, time), weight)} for a tween in progress (from, to,
    weight = elapsed / TweenTime, linear). Group indices are the mesh's C3DANIMGROUP order (FullBody 0, LowerTorso 1,
    UpperTorso 2 for the humans); a bone follows the highest group in its own list (C3DBONE field 1). anim indexes the
    animation source's animinfo. Rotations blend by slerp_c3d (shortest arc, raw quaternions), positions linearly; position
    keys from another mesh are scaled by the character scale ratio. Verified against the original (FORMAT.md, "Animation
    groups"), mid-tween included."""
    srcmesh = anim_source or c
    src = {b['name']: b for b, _ in bones(srcmesh['rootbone'])}
    ps = char_scale(c) / char_scale(anim_source) if anim_source is not None else 1.0
    bl = bones(c['rootbone']); world = []
    for b, parent in bl:
        g = max([I(x) for x in b['f1']] or [0]); spec = groups.get(g, groups[0])
        if len(spec) == 3:
            (a1, t1), (a2, t2), w = spec
            r, q1, p1, T = _local_parts(b, src.get(b['name']), a1, t1); _, q2, p2, _ = _local_parts(b, src.get(b['name']), a2, t2)
            q = slerp_c3d(q1, q2, w); pv = p1 + w * (p2 - p1)
        else:
            r, q, pv, T = _local_parts(b, src.get(b['name']), spec[0], spec[1])
        local = np.eye(4); local[:3, :3] = r @ quat_matrix(q).T; local[:3, 3] = T + r @ (pv * ps)
        world.append((world[parent] if parent >= 0 else np.eye(4)) @ local)
    worlds = [(b, parent, w) for (b, parent), w in zip(bl, world)]
    return (blend(skin(c, worlds)), worlds) if return_worlds else blend(skin(c, worlds))


def vertex_frame(c, anim, key=0):
    """Vertex (mesh) animation: key `key` of animation `anim`, unpacked as Engine.dll FUN_104ae360 does (x bits 0..10, y bits 11..21,
    z bits 22..31, signed; times C3DMESH field 2 (mesh scale) / 8, / 8, / 4). Verified on DS9_JerradoLion against the original GetFrame."""
    def sx(v, b): return v - (1 << b) if v & (1 << (b - 1)) else v
    s = F(c['f2']); out = []
    for h in c['meshanims'][anim]['f0'][key]['f1']:
        v = struct.unpack('<I', bytes.fromhex(h))[0]
        out.append([sx(v & 0x7FF, 11) * s / 8, sx((v >> 11) & 0x7FF, 11) * s / 8, sx((v >> 22) & 0x3FF, 10) * s / 4])
    return np.array(out)


def vertex_frame_at(c, anim, time):
    """Vertex (mesh) animation at a time in seconds (= AnimFrame x the animation's duration, C3DANIMINFO f1): linear
    interpolation between the keys around it (C3DMESHKEY f0 is the key's time), clamped at both ends. Verified on
    DS9_JerradoLion 'charge' at six times (check_more.py)."""
    keys = c['meshanims'][anim]['f0']; times = [F(k['f0']) for k in keys]
    if time <= times[0]: return vertex_frame(c, anim, 0)
    for i in range(len(keys) - 1):
        if time < times[i + 1]:
            a, b = vertex_frame(c, anim, i), vertex_frame(c, anim, i + 1)
            return a + (time - times[i]) / (times[i + 1] - times[i]) * (b - a)
    return vertex_frame(c, anim, len(keys) - 1)


def attach_frame(c, verts, k):
    """World frame (4x4) of attachment point k of a posed mesh (verts: posed vertex positions in C3D order). Kind (field 1) 2: the
    stored matrix itself. Kind 1: the point sits on a triangle (C3DATTACHPT field 2) with a local matrix: origin at the triangle's corner 0, x along corner 0 -> 2,
    n = normalised (c2 - c0) x (c1 - c0); columns x, -n, n x x; then the local matrix. Verified against the original."""
    ap = c['attachpoints'][k]
    if I(ap['f1']) == 2: return matrix(ap['matrix'])      # kind 2 (weapons, props): the stored matrix is the frame, in mesh space
    tv = c['trivertices']; tri = c['tris'][I(ap['f2'])]
    p0, p1, p2 = (verts[I(tv[I(tri[s])]['f0'])] for s in ('v0', 'v1', 'v2'))
    x = (p2 - p0) / np.linalg.norm(p2 - p0)
    nrm = np.cross(p2 - p0, p1 - p0); nrm /= np.linalg.norm(nrm)
    f = np.eye(4); f[:3, 0] = x; f[:3, 1] = -nrm; f[:3, 2] = np.cross(nrm, x); f[:3, 3] = p0
    return f @ matrix(ap['matrix'])


def skin_anim(c, verts, anim, time, weight=1.0):
    """Facial (skin) animation on top of posed vertices: for each vertex the C3DSKINANIM lists, the target is the interpolated key
    position (keys: time in seconds, one position per listed vertex) in the frame of attachment point `f0`; the vertex moves
    towards it by `weight`. `time` is the FrameTime passed to C3DSetSkinAnim (seconds, clamped to the keys). Returns new verts."""
    sa = c['skinanims'][anim]; idx = [I(x) for x in sa['f1']]
    if not idx: return verts
    keys = [(F(k['f0']), np.array([[F(v[a]) for a in 'xyz'] for v in k['f1']])) for k in sa['f2']]
    if time <= keys[0][0]: kv = keys[0][1]
    else:
        kv = keys[-1][1]
        for (t0, a), (t1, b) in zip(keys, keys[1:]):
            if time < t1: kv = a + (time - t0) / (t1 - t0) * (b - a); break
    frame = attach_frame(c, verts, I(sa['f0']))
    out = np.array(verts, dtype=float)
    for i, v in enumerate(idx):
        target = (frame @ np.append(kv[i], 1.0))[:3]
        out[v] = out[v] + weight * (target - out[v])
    return out


# C3D axes -> Unreal axes: (x, y, z) -> (-z, -x, y). The inverse of the constant in C3DGetWldToC3DTM.
P_UNREAL = np.array([[0, 0, -1], [-1, 0, 0], [0, 1, 0]], float)


def rotator_matrix(pitch, yaw, roll, table=True):
    """Unreal rotator (65536 units per turn) -> 3x3 rotation whose columns are the X, Y, Z axes (GetUnitAxes / Rotation). With
    table (the default), angles are quantised to GMath's 16384-entry sine table (multiples of 4 units), as the game does when
    it places an actor's mesh (verified: 0.00002 units instead of 0.0024 for a rotator that is not a multiple of 4)."""
    if table: pitch, yaw, roll = ((int(x) >> 2) << 2 for x in (pitch, yaw, roll))
    k = np.pi / 32768; SP, CP, SY, CY, SR, CR = (f(a * k) for a in (pitch, yaw, roll) for f in (np.sin, np.cos))
    return np.array([[CP * CY, SR * SP * CY - CR * SY, -(CR * SP * CY + SR * SY)],
                     [CP * SY, SR * SP * SY + CR * CY, CY * SR - CR * SP * SY],
                     [SP, -SR * CP, CR * CP]])


def ortho_rotation(R):
    """FCoords::OrthoRotation of the coordinate system whose X, Y, Z axes are R's columns: pitch and yaw from the X axis, roll
    against the Y axis of the (pitch, yaw, 0) rotation built with GMath's 16384-entry sine table (which is why roll can differ
    from an exact computation by a few units)."""
    X, Y, Z = R[:, 0], R[:, 1], R[:, 2]; k = 32768 / np.pi
    pitch = int(round(np.arctan2(X[2], np.hypot(X[0], X[1])) * k)); yaw = int(round(np.arctan2(X[1], X[0]) * k))
    i = (yaw >> 2) & 16383; s = np.sin(i * 2 * np.pi / 16384); c = np.sin(((i + 4096) & 16383) * 2 * np.pi / 16384)
    SY = np.array([-s, c, 0.0])
    return (pitch, yaw, int(round(np.arctan2(Z @ SY, Y @ SY) * k)))


def actor_frame(M, location=(0, 0, 0), rotation=(0, 0, 0), drawscale=1.0, prepivot=(0, 0, 0)):
    """A C3D character-space frame (4x4) -> (Unreal position, Unreal 3x3 rotation) in the world of an actor:
    position = Location + PrePivot + Ra . (DrawScale . P . t)   (PrePivot is added unrotated),
    rotation = Ra . P . R . Pt (the C3D matrix conjugated into Unreal axes; scale does not enter).
    Ra uses exact sines here (C3DGetWldToC3DTM), unlike mesh drawing. Verified for C3DGetJointWorldPos and
    C3DGetAttachPtCoords (FUN_1032d3d0), with DrawScale 0.6/1.7 and a PrePivot (check_more.py)."""
    Ra = rotator_matrix(*rotation, table=False)
    return (np.asarray(location, float) + np.asarray(prepivot, float) + Ra @ (drawscale * (P_UNREAL @ M[:3, 3])),
            Ra @ P_UNREAL @ M[:3, :3] @ P_UNREAL.T)


def world_to_c3d(point, location=(0, 0, 0), rotation=(0, 0, 0), drawscale=1.0, prepivot=(0, 0, 0)):
    """C3DGetWldToC3DTM applied to a world position: Pt . Rat . (w - Location - PrePivot) / DrawScale (exact sines).
    This is how an IK position target given in the world reaches the solver."""
    Ra = rotator_matrix(*rotation, table=False)
    return P_UNREAL.T @ Ra.T @ (np.asarray(point, float) - np.asarray(location, float) - np.asarray(prepivot, float)) / drawscale


def mesh_to_world(verts, location=(0, 0, 0), rotation=(0, 0, 0), drawscale=1.0, prepivot=(0, 0, 0)):
    """Posed vertices (C3D order and axes) as ULodMesh::GetFrame returns them for an actor: Location + PrePivot +
    Ra . DrawScale . to_unreal(v), with Ra from GMath's sine table (angles in multiples of 4 units)."""
    return (rotator_matrix(*rotation) @ (drawscale * to_unreal(verts)).T).T + np.asarray(location, float) + np.asarray(prepivot, float)


def _with_local(worlds, bone, change):
    """bone_worlds()-style list with one bone's local transform replaced by change(local, parent_world); descendants follow."""
    loc = [(np.linalg.inv(worlds[p][2]) if p >= 0 else np.eye(4)) @ w for b, p, w in worlds]
    out = []
    for (b, p, _), L in zip(worlds, loc):
        pw = out[p][2] if p >= 0 else np.eye(4)
        if b['name'].lower() == bone.lower(): L = change(L, pw)
        out.append((b, p, pw @ L))
    return out


def _axis_rotation(axis, degrees):
    a = np.radians(degrees); c, s = np.cos(a), np.sin(a); R = np.eye(4)
    i, j = {'x': (1, 2), 'y': (2, 0), 'z': (0, 1)}[axis]
    R[i, i] = c; R[i, j] = -s; R[j, i] = s; R[j, j] = c
    return R


def apply_rotation(worlds, bone, axis_name, degrees):
    """C3DApplyRotation(Bone, Axis, Angle): the bone's local transform is post-multiplied by a rotation about its own axis, Pitch
    about x, Yaw about y, Roll about z (C3D bone frame), Angle in degrees. Verified exactly (Head pitch, UpperArm yaw and roll)."""
    R = _axis_rotation({'pitch': 'x', 'yaw': 'y', 'roll': 'z'}[axis_name.lower()], degrees)
    return _with_local(worlds, bone, lambda L, pw: L @ R)


def apply_world_rotation(worlds, bone, rotator):
    """C3DApplyWorldRotation(Bone, Rotation): the bone's world rotation is pre-multiplied by the rotator taken into C3D axes
    (Pᵀ · R · P, R built from GMath's sine table as GMath.UnitCoords / Rotation is), about the bone's own pivot. Verified exactly."""
    Rc = P_UNREAL.T @ rotator_matrix(*rotator) @ P_UNREAL
    def change(L, pw):
        W = pw @ L; W[:3, :3] = Rc @ W[:3, :3]; return np.linalg.inv(pw) @ W
    return _with_local(worlds, bone, change)


def _axis_angle(axis, angle):
    x, y, z = axis; c, s = np.cos(angle), np.sin(angle); C = 1 - c
    return np.array([[c + x * x * C, x * y * C - z * s, x * z * C + y * s], [y * x * C + z * s, c + y * y * C, y * z * C - x * s],
                     [z * x * C - y * s, z * y * C + x * s, c + z * z * C]])


def clear_rotation(rel, yaw, pitch, roll):
    """Engine.dll FUN_104ad3e0 (used by InheritBone): remove components of a rotation `rel` (3x3, C3D axes; yaw is about y,
    pitch about x, roll about z) by a swing-twist split. For an axis k, Q is the shortest rotation that takes the image of k
    (rel's column k) back onto k (angle = asin of the cross product's length; nothing is done if the column points more than
    about 172 degrees away, component < -0.99); T = Q . rel is then a pure twist about k. One flag set: that twist is removed
    (result T^-1 . rel). Two flags set: only the twist about the remaining axis is kept (result T). All three: identity."""
    axis_of = {'yaw': 1, 'pitch': 0, 'roll': 2}; flags = {'yaw': bool(yaw), 'pitch': bool(pitch), 'roll': bool(roll)}
    n = sum(flags.values())
    if n == 0: return rel
    if n == 3: return np.eye(3)
    k = axis_of[next(a for a, f in flags.items() if f == (n == 1))]       # the one flag set, or the one flag not set
    col = rel[:, k]; e = np.eye(3)[k]
    if col[k] < -0.99: return rel
    ax = np.cross(col, e); sl = float(np.linalg.norm(ax))
    Q = np.eye(3) if sl < 1e-12 else _axis_angle(ax / sl, np.arcsin(min(sl, 1.0)))
    T = Q @ rel
    return T if n == 2 else T.T @ rel


def _relative_to_bind(c, worlds, bone, fn, weight=1.0):
    """Apply fn to the bone's world rotation relative to its matrix2-chain (bind) world rotation (rel = W . B^-1, C3D axes) and
    rebuild the world rotation as fn(rel) . B; with weight < 1 the animation rotation is slerped from the old to the new."""
    i = next(k for k, (b, _, _) in enumerate(worlds) if b['name'].lower() == bone.lower())
    B = next(w for b, _, w in bone_worlds(c) if b['name'].lower() == bone.lower())[:3, :3]
    M2 = matrix(worlds[i][0]['matrix2'])
    def change(L, pw):
        W = pw @ L; Wn = W.copy(); Wn[:3, :3] = fn(W[:3, :3] @ B.T) @ B
        Ln = np.linalg.inv(pw) @ Wn
        if weight >= 1.0: return Ln
        A0 = np.linalg.inv(M2) @ L; A1 = np.linalg.inv(M2) @ Ln; A = A0.copy()
        A[:3, :3] = quat_matrix(slerp_c3d(_quat(A0[:3, :3]), _quat(A1[:3, :3]), weight)); return M2 @ A
    return _with_local(worlds, bone, change)


def remove_rotation(c, worlds, bone, yaw, pitch, roll):
    """C3DRemoveRotation(Bone, bYawAxis, bPitchAxis, bRollAxis) (Engine.dll FUN_10497260): the bone's rotation relative to its
    bind pose (W . B^-1, C3D axes) is written as Euler angles Ry(a) Rx(b) Rz(c) (euler_decompose, the same routine the IK
    uses); yaw zeroes a, pitch zeroes b, roll zeroes c; the rotation is rebuilt. Verified exactly (check_bone_overrides.py)."""
    def fn(rel):
        a, b, cc = euler_decompose(rel)
        return euler_compose(0.0 if yaw else a, 0.0 if pitch else b, 0.0 if roll else cc)
    return _relative_to_bind(c, worlds, bone, fn)


def inherit_bone(c, worlds, bone, clear_yaw, clear_pitch, clear_roll, weight):
    """The InheritBone / ClearYaw / ClearPitch / ClearRoll options of C3DPlayAnim, C3DLoopAnim and C3DTweenAnim (skeleton
    update at Engine.dll 0x10481069, FUN_104974b0): on every update, the named bone's rotation relative to its bind pose goes
    through clear_rotation (a swing-twist split, NOT the Euler split of C3DRemoveRotation), blended in by `weight`.
    The weight (group record +0x74) starts at 0 and is raised to the tween progress (elapsed / TweenTime) each time an update
    sees the tween in progress; it then stays for the rest of the animation. So it depends on the frame rate: a tween that
    completes within one tick leaves the weight at 0 and the option has no effect. With no flag set it does nothing.
    Verified exactly (check_more.py)."""
    return _relative_to_bind(c, worlds, bone, lambda rel: clear_rotation(rel, clear_yaw, clear_pitch, clear_roll), weight)


def _rx(t):
    c, s = np.cos(t), np.sin(t); return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def _ry(t):
    c, s = np.cos(t), np.sin(t); return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def _rz(t):
    c, s = np.cos(t), np.sin(t); return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def euler_compose(a, b, c):
    """FUN_104ac820: rotation Ry(a) · Rx(b) · Rz(c) (C3D axes)."""
    return _ry(a) @ _rx(b) @ _rz(c)


def euler_decompose(R):
    """FUN_104ad170: (a, b, c) with R = Ry(a) Rx(b) Rz(c). b = asin(-R[1,2]); a from R[0,2], R[2,2] (0 if both are below 1e-4);
    c = acos of the x-axis agreement, and c is 0 when its cosine is 0.9999 or more (|c| < 0.81°), as in the original."""
    b = np.arcsin(np.clip(-R[1, 2], -1, 1))
    d = np.hypot(R[2, 2], R[0, 2])
    if d >= 1e-4:
        a0 = np.arcsin(np.clip(R[0, 2] / d, -1, 1))
        a = a0 if R[2, 2] >= 0 else (np.pi - a0 if R[0, 2] >= 0 else -np.pi - a0)
    else: a = 0.0
    cc = np.cos(a) * R[0, 0] - np.sin(a) * R[2, 0]
    if cc >= 0.9999: return a, b, 0.0
    c = np.arccos(np.clip(cc, -1, 1))
    if R[:, 0] @ (_ry(a) @ _rx(b) @ np.array([0.0, 1.0, 0.0])) < 0: c = -c
    return a, b, c


def _signed_angle(e, t):
    """FUN_104b8b80: angle that turns 2D direction e onto t (acos of the normalised dot product, sign of the cross product)."""
    e = e / np.linalg.norm(e); t = t / np.linalg.norm(t)
    ang = np.arccos(np.clip(e @ t, -1, 1))
    return -ang if e[0] * t[1] - e[1] * t[0] < 0 else ang


def ik_position(c, worlds, chain, target, blend=1.0, limits=None, from_base_pose=True):
    """C3DApplyIK for a position chain (C3DSetIkTargetPosition[Abs] on RightArm, LeftArm, RightLeg, LeftLeg; Engine.dll
    FUN_1048d930, type 0). Cyclic coordinate descent on each chain bone's animation rotation A (local = matrix2 · A):
      * from_base_pose (the default; C3DApplyIKOnBasePose(chain, 0) turns it off): every chain bone's A starts as identity,
        otherwise from the animated pose;
      * `passes` times (C3DIKCHAIN f5), for each (bone, axis) step in the chain's list: write A as Euler angles
        Ry(a) Rx(b) Rz(c), zero the step's angle (axis 0 a, 1 b, 2 c), take the end effector (the chain matrix's
        translation, in the end bone's frame) and the target into that angle's frame, and set the angle that turns one
        onto the other in its plane (zx, yz, xy), clamped to the joint limits (C3DBONE f10/f11, f12/f13 and ±90°, f14/f15).
        A loses its translation while solving. Stops when the effector is within C3DIKCHAIN f6 of the target;
      * then every chain bone's A is slerped from its pre-IK rotation by `blend` and gets its pre-IK translation back.
    limits: {lower-case bone name: C3DBONE} holding the joint limits: the mesh that defines the chain (shared.Male for the
    humans; a character's own bones carry ±30° placeholders, which are NOT what the game uses). target: C3D character space
    (C3DGetWldToC3DTM of the world position; for an unrotated actor at the origin, P_UNREAL.T @ unreal_vector).
    Verified exactly against the original (check_ik.py). Returns new worlds."""
    names = [b['name'] for b, _, _ in worlds]; idx = {n.lower(): i for i, n in enumerate(names)}
    par = [p for _, p, _ in worlds]
    M2 = [matrix(b['matrix2']) for b, _, _ in worlds]
    A = [np.linalg.inv(M2[i]) @ np.linalg.inv(worlds[par[i]][2] if par[i] >= 0 else np.eye(4)) @ w for i, (_, _, w) in enumerate(worlds)]
    limits = limits or {b['name'].lower(): b for b, _, _ in worlds}
    root, end = idx[chain['f1'].lower()], idx[chain['f2'].lower()]
    path = [end]
    while path[-1] != root: path.append(par[path[-1]])
    saved = {i: A[i].copy() for i in path}
    if from_base_pose:
        for i in path: A[i] = np.eye(4)
    def world(i):
        return (world(par[i]) if par[i] >= 0 else np.eye(4)) @ M2[i] @ A[i]
    eff = np.append(matrix(chain['f3'])[:3, 3], 1.0); tgt = np.append(np.asarray(target, float), 1.0)
    passes, thresh = I(chain['f5']), F(chain['f6'])
    done = False
    for _ in range(passes):
        if done: break
        for step in chain['f4']:
            if done: break
            k = idx.get(step['f0'].lower())
            if k is None: continue
            axis = I(step['f1'])
            T = np.eye(4); j = end
            while j != k: T = M2[j] @ A[j] @ T; j = par[j]
            E = (T @ eff)[:3]
            a, b, cc = euler_decompose(A[k][:3, :3])
            if axis == 0: a = 0.0
            elif axis == 1: b = 0.0
            else: cc = 0.0
            A[k] = np.eye(4); A[k][:3, :3] = euler_compose(a, b, cc)
            Tt = (np.linalg.inv(world(k)) @ tgt)[:3]
            pre = _rx(b) @ _rz(cc) if axis == 0 else (_rz(cc) if axis == 1 else np.eye(3))
            Ep, Tp = pre @ E, pre @ Tt
            plane = {0: (2, 0), 1: (1, 2), 2: (0, 1)}[axis]
            ang = _signed_angle(Ep[list(plane)], Tp[list(plane)])
            lb = limits.get(names[k].lower())
            lo, hi = (F(lb[f'f{10 + 2 * axis}']), F(lb[f'f{11 + 2 * axis}'])) if lb is not None else (-np.pi, np.pi)
            ang = min(max(ang, lo), hi)
            if axis == 1: ang = min(max(ang, -np.pi / 2), np.pi / 2)
            if axis == 0: a = ang
            elif axis == 1: b = ang
            else: cc = ang
            A[k][:3, :3] = euler_compose(a, b, cc)
            if np.linalg.norm((world(end) @ eff)[:3] - tgt[:3]) < thresh: done = True
    for i in path:                                         # blend with the pre-IK rotation, keep the pre-IK translation
        q0 = _quat(saved[i][:3, :3]); q1 = _quat(A[i][:3, :3])
        R = quat_matrix(slerp_c3d(q0, q1, blend)); A[i] = saved[i].copy(); A[i][:3, :3] = R
    out = []
    for i, (b, p, _) in enumerate(worlds):
        out.append((b, p, (out[p][2] if p >= 0 else np.eye(4)) @ M2[i] @ A[i]))
    return out


def ik_orientation(c, worlds, chain, rotator, blend=1.0, actor_rotation=(0, 0, 0), target_rotation=None):
    """C3DApplyIK for an orientation chain (RightHand, LeftHand, RightFoot, LeftFoot; type 1). The end bone's world rotation
    (character space, C3D axes) becomes
      C3DSetIkTargetOrientationAbs(chain, Rotation, blend):        Pt . Rat . R(Rotation) . P . F3t
      C3DSetIkTargetOrientation(chain, Target, RelRotation, blend): Pt . Rat . R(Target.Rotation) . P . R(RelRotation) . F3t
    with Ra the actor's own rotation (exact sines), R(...) from GMath's sine table, F3 the rotation of the chain's matrix
    (C3DIKCHAIN f3). Note that RelRotation is applied as it is, in C3D axes (it is not converted like the target's rotation).
    Then the bone's animation rotation is slerped from the pre-IK one by `blend`; children follow.
    rotator: Rotation, or RelRotation when target_rotation (the target actor's Rotation) is given. Verified exactly
    (check_ik.py, check_more.py)."""
    bone = chain['f2']; F3 = matrix(chain['f3'])[:3, :3]
    Rac = P_UNREAL.T @ rotator_matrix(*actor_rotation, table=False).T
    if target_rotation is None: Rn = Rac @ rotator_matrix(*rotator) @ P_UNREAL @ F3.T
    else: Rn = Rac @ rotator_matrix(*target_rotation) @ P_UNREAL @ rotator_matrix(*rotator) @ F3.T
    M2 = matrix(next(b for b, _, _ in worlds if b['name'].lower() == bone.lower())['matrix2'])
    def change(L, pw):
        Wn = pw @ L; Wn[:3, :3] = Rn; A0 = np.linalg.inv(M2) @ L; A1 = np.linalg.inv(M2) @ np.linalg.inv(pw) @ Wn
        A = A0.copy(); A[:3, :3] = quat_matrix(slerp_c3d(_quat(A0[:3, :3]), _quat(A1[:3, :3]), blend))
        return M2 @ A
    return _with_local(worlds, bone, change)


def ik_target_position(target_location, target_rotation, offset):
    """World position of C3DSetIkTargetPosition(chain, Target, Offset, blend): Target.Location + R(Target.Rotation) . Offset
    (GMath's sine table). Pass it through world_to_c3d for ik_position."""
    return np.asarray(target_location, float) + rotator_matrix(*target_rotation) @ np.asarray(offset, float)


def apply_ik(c, worlds, chains, targets, limits):
    """All IK targets of one update, as C3DApplyIK runs them: in the order of the chain list (C3DIKCHAIN order of the mesh
    that owns the chains: for shared.Male RightArm, LeftArm, LeftHand, RightHand, LeftLeg, RightLeg, LeftFoot, RightFoot),
    whatever order the script set them in. So an arm's position chain runs before its hand's orientation chain.
    targets: {chain name (lower case): ('position', c3d_target, blend[, from_base_pose]) or
                                       ('orientation', rotator, blend[, actor_rotation[, target_rotation]])}."""
    for ch in chains:
        tg = targets.get(ch['f0'].lower())
        if tg is None: continue
        if tg[0] == 'position': worlds = ik_position(c, worlds, ch, tg[1], tg[2], limits, *(tg[3:4] or (True,)))
        else: worlds = ik_orientation(c, worlds, ch, tg[1], tg[2], *tg[3:5])
    return worlds


def _quat(R):
    """Rotation matrix -> quaternion (x, y, z, w), the inverse of quat_matrix."""
    t = np.trace(R)
    if t > 0:
        s = np.sqrt(t + 1) * 2; return np.array([(R[2, 1] - R[1, 2]) / s, (R[0, 2] - R[2, 0]) / s, (R[1, 0] - R[0, 1]) / s, s / 4])
    i = int(np.argmax(np.diag(R))); j, k = (i + 1) % 3, (i + 2) % 3
    s = np.sqrt(1 + R[i, i] - R[j, j] - R[k, k]) * 2; q = np.zeros(4)
    q[i] = s / 4; q[j] = (R[j, i] + R[i, j]) / s; q[k] = (R[k, i] + R[i, k]) / s; q[3] = (R[k, j] - R[j, k]) / s
    return q


def query(c, native, name, worlds, verts, location=(0, 0, 0), rotation=(0, 0, 0), drawscale=1.0, prepivot=(0, 0, 0)):
    """(position, rotator) that a C3D query native returns for a posed actor. worlds: bone_worlds() (or posed_groups(...,
    return_worlds=True)[1]) of the current pose; verts: the posed vertices in C3D order (for attachment points). Verified against
    the original natives (FORMAT.md, "Joint and attachment queries"):
      C3DGetJointWorldPos / C3DGetAttachPtCoords   actor_frame(frame): world position, OrthoRotation of the conjugated rotation
      C3DGetJointLocalPos                          the same with the actor at the origin, unrotated
      C3DGetJoint{World,Local}PosRel               rotation multiplied by the bone's matrix2-chain (bind) rotation transposed
      C3DGetAttachPtOffset                         local position, but OrthoRotation of the raw C3D-axis matrix (no conversion)
    The local natives ignore DrawScale and PrePivot; the world ones apply them (actor_frame)."""
    if 'Joint' in native:
        M = next(w for b, _, w in worlds if b['name'].lower() == name.lower())
    else:
        M = attach_frame(c, verts, [a['name'].lower() for a in c['attachpoints']].index(name.lower()))
    world = 'World' in native or native == 'C3DGetAttachPtCoords'
    pos, R = actor_frame(M, location, rotation, drawscale, prepivot) if world else actor_frame(M)
    if native.endswith('Rel'):
        B = next(w for b, _, w in bone_worlds(c) if b['name'].lower() == name.lower())
        R = R @ actor_frame(B)[1].T
    if native == 'C3DGetAttachPtOffset': R = M[:3, :3]
    return pos, ortho_rotation(R)


def attach_placement(holder, holder_worlds, holder_verts, obj_pt, attached, this_pt, location, rotation, attached_verts=None,
                     drawscale=1.0, prepivot=(0, 0, 0)):
    """Where C3DGetAttachmentsState puts an actor attached with `Attached.C3DAttach(Holder, ObjPt, ThisPt)`: the attached actor's
    ThisPt frame coincides with the holder's ObjPt frame in the world. Returns (Location, Rotation rotator) for the attached
    actor; the original writes Rotation directly and moves the actor with XLevel->FarMoveActor(Location) on every holder update.
    holder_*: the holder's C3DMESH, current bone_worlds() and posed vertices; location/rotation/drawscale/prepivot: the holder
    actor's. With a scaled holder the attached point's offset is multiplied by the holder's DrawScale (verified with 0.6 and
    1.7; the attached actor's own DrawScale was 1 in those runs and is not known to enter).
    attached_verts: the attached mesh's posed vertices (only needed if its ThisPt is a kind-1, triangle point)."""
    names = lambda c: [a['name'].lower() for a in c['attachpoints']]
    hp, Rh = actor_frame(attach_frame(holder, holder_verts, names(holder).index(obj_pt.lower())), location, rotation, drawscale, prepivot)
    tp, Rt = actor_frame(attach_frame(attached, attached_verts, names(attached).index(this_pt.lower())))
    R2 = Rh @ Rt.T
    return hp - drawscale * (R2 @ tp), ortho_rotation(R2)        # the point's offset is scaled by the HOLDER's DrawScale


def to_unreal(p):
    """C3D axes to Unreal axes, as GetFrame does: (x, y, z) -> (-z, -x, y)."""
    p = np.asarray(p); return np.stack([-p[..., 2], -p[..., 0], p[..., 1]], axis=-1)


def bind_pose(c):
    """{vertex: [(position, weight, bone name), ...]} for the bind pose of one decoded C3DMESH."""
    bl = bones(c['rootbone']); world = []
    for b, parent in bl: world.append((world[parent] if parent >= 0 else np.eye(4)) @ matrix(b['matrix2']))
    pts = collections.defaultdict(list)
    for (b, _), w in zip(bl, world):
        for off, wt, v in zip(b['f2'], b['f3'], b['f4']):
            q = np.array([F(off['x']), F(off['y']), F(off['z']), 1.0])
            pts[I(v)].append(((w @ q)[:3], F(wt), b['name']))
    return pts


def main():
    ap = argparse.ArgumentParser(); sub = ap.add_subparsers(dest='cmd', required=True)
    s = sub.add_parser('bind'); s.add_argument('pkg'); s.add_argument('mesh'); s.add_argument('--obj')
    a = ap.parse_args()
    p = uepkg.Package(a.pkg)
    ex = next(x for x in c3d.meshes(p) if x['name'] == a.mesh)
    m = c3d.decode(p, ex)
    if not m.c3d: sys.exit(f'{a.mesh} has no C3D data')
    pts = bind_pose(m.c3d)
    n = max(pts) + 1 if pts else 0
    pos = np.zeros((n, 3))
    for v, L in pts.items(): pos[v] = sum(p_ * w for p_, w, _ in L)
    wsum = [sum(w for _, w, _ in L) for L in pts.values()]
    multi = {v: max(np.linalg.norm(x[0] - y[0]) for x, y in itertools.combinations(L, 2)) for v, L in pts.items() if len(L) > 1}
    print(f"{a.mesh}: {len(pts)} skinned vertices of {m.model_verts if m.cls == 'LodMesh' else '?'}; weight sums "
          f"{min(wsum):.4f}..{max(wsum):.4f}; extent {np.round(pos.min(0), 1)} .. {np.round(pos.max(0), 1)}")
    if multi:
        sp = np.array(list(multi.values()))
        print(f"  {len(multi)} multi-bone vertices: median disagreement {np.median(sp):.4f}, max {sp.max():.3f}, "
              f"{int((sp > 0.05).sum())} above 0.05")
        joints = collections.Counter(tuple(sorted(x[2] for x in pts[v])) for v, s in multi.items() if s > 0.05)
        for k, cnt in joints.most_common(6): print(f"    {cnt:3} at {' + '.join(k)}")
    if a.obj and m.cls == 'LodMesh':
        with open(a.obj, 'w') as o:
            o.write(f'# {a.mesh} bind pose (c3d_skin.py)\n')
            for x, y, z in pos: o.write(f'v {x:.4f} {z:.4f} {-y:.4f}\n')               # Unreal Z-up -> OBJ Y-up
            for vi, u, v in m.wedges: o.write(f'vt {u / 255:.4f} {1 - v / 255:.4f}\n')
            for fc in m.faces:
                w = fc[:3]; o.write('f ' + ' '.join(f'{m.wedges[k][0] + 1}/{k + 1}' for k in w) + '\n')
        print(f'  wrote {a.obj}')
    return 0


if __name__ == '__main__':
    sys.exit(main())
