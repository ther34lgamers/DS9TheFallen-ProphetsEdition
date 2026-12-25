# The Fallen: package and object format notes

What differs between The Fallen's packages (file versions 71 to 73, engine 338) and stock UT 436 (version 68), as far as established on 2026-11-26. Addresses are in the game's `Engine.dll` (image base `0x10300000`) or `Core.dll` (`0x10100000`).

## How these facts were established

`tools/ue_emu.py` maps the game's real `Core.dll` and `Engine.dll` into the Unicorn emulator and links them to each other; only the C runtime and Windows calls get Python stand-ins. `tools/serialize_check.py` builds each object with its own default constructor and runs the original `Serialize` on its export bytes through a fake loading archive, replacing only `UObject::Serialize` (state frame and tagged properties, done in Python). An export passes when the original code consumes it to exactly its recorded size. `--trace` records every read (position, size, kind, call site, C3D tag stack).

Nothing of the game runs on the host: the code executes only inside the emulator, on data read from the install.

**Static initialisers.** The emulator never runs the DLL entry points, so C++ statics with dynamic initialisers stay zero unless something sets them. That bit once: the C3D library's identity quaternion (`0x10671760`, set by the initialiser at `0x104b3630`) is what every matrix flagged "no rotation" converts to, and as a zero quaternion it made blends silently keep their other operand. `tools/ue_emu.py` `run_plain_static_initialisers()` now runs every initialiser in the C runtime's table (start of `.data`; Engine 676 entries, Core 341) that only stores constants (Engine 306, Core 40); `getframe.py` calls it. The rest construct `UClass` objects or register natives and are not run; `serialize_check.py` does not run any (its results do not depend on them: it checks how many bytes are consumed).

Results: see "Coverage" at the end.

## FArchive (Core.dll)

The game's `FArchive` is UT's with five virtuals and two fields appended.

| Vtable | Method | Notes |
|---|---|---|
| `+0x00` to `+0x4c` | as UT 436 | `Serialize`, `SerializeBits`, `SerializeInt`, `Preload`, `CountBytes`, `<<UObject*`, `<<FName`, `MapName`, `MapObject`, `Tell`, `TotalSize`, `AtEnd`, `Seek`, `AttachLazyLoader`, `DetachLazyLoader`, `Precache`, `Flush`, `Close`, `GetError` |
| `+0x50` | `TagStart(C3DSTRING&)` | no-op in the base class |
| `+0x54` | `TagEnd()` | no-op |
| `+0x58` | `Tag(C3DSTRING&)` | |
| `+0x5c` | `GetLibVersion()` | returns field `+0x30` |
| `+0x60` | `SetLibVersion(int)` | sets field `+0x30` |

Fields: `+4` ArVer (constructor default 73), `+8` ArNetVer (338), `+0xc` IsLoading, `+0x10` IsSaving, `+0x14` IsTrans, `+0x18` IsPersistent, `+0x1c` ForEdit, `+0x20` ForClient, `+0x24` ForServer, `+0x28` IsError, **`+0x2c` mode (default 2)**, **`+0x30` LibVersion (default `0x7fffffff`)**.

The tags name the C3D type being written (`type_info::name`, for example `.?AVC3DMESH@@`) and cost nothing in package files. LibVersion is the C3D library's own format version. Package archives keep the defaults, so the version-dependent upgrade paths in the C3D code (taken when mode is 1, apparently the `.c3d` file importer) are not used for package data.

`tools/pe_vtable.py <module> <Class>` prints the vtable of any class whose vftable is exported.

## UObject::Serialize (Core.dll `0x101017b7`)

Stock. With `RF_HasStack` (`0x02000000`) in the export flags, a state frame comes first: `Node` and `StateNode` object references, an 8-byte probe mask, a 4-byte latent action, and, when `Node` is set, the code offset as a compact index. Then the tagged property list.

## UMesh::Serialize (`0x10304af7`): the C3D block

Stock order, with one insertion and **no version check** (which is why `tools/pe_version_checks.py` cannot see it):

```
UPrimitive (BoundingBox, BoundingSphere)
Verts, Tris (lazy arrays; FMeshTri is 20 bytes here, UT 16), AnimSeqs, Connects (lazy), BoundingBox, BoundingSphere,
VertLinks (lazy), Textures
INT HasC3D                                  <- new
if HasC3D: C3DMESH (FUN_1049aad0; 0x268-byte object created on load by FUN_1049a230,
           pointer kept at this+0xf4)       <- new
BoundingBoxes, BoundingSpheres, FrameVerts, AnimFrames, AndFlags, OrFlags, Scale, Origin,
RotOrigin, CurPoly, CurVertex, [TextureLOD]
```

`ULodMesh::Serialize` (`0x10303f99`) calls `UMesh::Serialize` and then serializes the stock `ULodMesh` fields as in UT (still to be compared line by line).

Consequence for a converter: a stock (UT/469e) mesh is obtained by dropping `HasC3D` and the C3D block. The C3D block is what the game's characters actually animate with, so a port needs it decoded and reimplemented, not dropped.

## C3DMESH layout (from the read trace)

All 464 meshes in the script packages; 426 carry a C3D block. 18.4 of their 22.0 MB is C3D data.

Conventions seen everywhere in the block: an array is written as three `int`s, then its elements. The first two are the element count (twice, probably count and capacity); the third varies (64, 10, 256) and is probably the allocation granule. A `C3DSTRING` is a 16-bit length followed by that many bytes, without terminator. Practically every scalar is 4 bytes (float or int). Arrays of plain scalars are tagged with MSVC type codes: `.H` int, `.M` float, `.J` long.

Worked example, `JER.u` `DS9_JerradoLion` (offsets inside the export): the C3D block starts at 648 with the name `lioncreature`, then two `int`s (235 and a float 1.776). Textures at 670 (2 entries: name `DS9_JerradoLion_…`, group `NOGROUP`, an `int`); materials at 756 (2 entries: three `int`s/floats, an empty string, an `int`). Triangles at 804: 466 entries of four `int`s, three triangle-vertex indices (in reverse order: 2 1 0, 5 4 3, ...) and a material index. 466 is exactly this mesh's number of stock `LodMesh` faces, so the C3D topology lines up with the stock one. Triangle vertices (8 bytes each) and texture coordinates (two floats) follow, one per triangle corner (1,398 each).

| Part | Share | Contents (element fields) |
|---|---|---|
| name | | `C3DSTRING` |
| textures | small | array of `C3DTEXTURE` (name, int) |
| materials | small | array of `C3DMATERIAL` (3 ints, name) |
| triangles | 1.3 MB | array of `C3DTRI` |
| triangle vertices | 1.95 MB | array of `C3DTRIVERTEX` |
| texture coordinates | 1.94 MB | array of `C3DVECT2` |
| animation info | small | array of `C3DANIMINFO` (name, 2 ints) |
| mesh animation | 5.54 MB | array of `C3DMESHANIM`, each with `C3DMESHKEY`s: a long array (`.J`), `C3DVECT3`s, a `C3DBOX3` |
| skin animation | 0.23 MB | array of `C3DSKINANIM` (int, int array, `C3DUNCOMPMESHKEY`): facial / blend animation |
| an int array | | 7 ints |
| bones | 6.77 MB | `C3DBONE` tree: name, int array, `C3DVECT3`, float array, `C3DTRMATRIX` (bind transform, 26 fields), `C3DBONEANIM` (position keys `C3DPOSKEY`, rotation keys `C3DROTKEY`), `C3DCYLINDER` (`C3DTRMATRIX` + `C3DZCYLINDER`: collision volume), child bones |
| animation groups | small | array of `C3DANIMGROUP` (name, ...) |
| events | small | array of `C3DEVENT` (animation notifies) |
| IK chains | small | array of `C3DIKCHAIN` |
| attach points | 0.03 MB in 135 meshes | array of `C3DATTACHPT` (name, 2 ints, `C3DTRMATRIX`) |
| alternate meshes | | array of `C3DALTMESH` (shared animation sets, `#exec MESH C3DALTMESH`) |
| pre-attachments | 15 meshes | array of `C3DATTACHPRE` (`#exec MESH PREATTACH`) |

So C3D is a skeletal format (bone hierarchy with keyed position and rotation tracks, bind matrices, collision cylinders, IK chains, attach points) combined with vertex animation (mesh keys) and skin animation for faces (`C3DSpeechEvent` mouth shapes in script). The per-element field lists are in the trace; regenerate it with

    build/venv-re/bin/python -I tools/serialize_check.py <system> <system>/*.u --quiet --trace build/ds9/u-trace.tsv

(about 10 minutes, about 1 GB).

## C3DMESH schema (verified)

`tools/c3d_schema.py` derives the record layout from the original's serializer: the archive records `TagStart`/`TagEnd`, so each run yields a tree of typed records, and every instance of a type must have the same field list. Over all 426 C3D blocks there were 28 types and no disagreement. The result is `tools/c3d_schema.json`; the standalone decoder `tools/c3d.py` reads it.

Field kinds: `scalar` (4 bytes; 6 for `C3DCOMPQUAT`), `string` (16-bit length, bytes), `struct T`, `array T` (count, count, grain, then elements; plain 4-byte values for `int`, `float`, `long`), `tarray T` (`C3DTARRAY<T>`: one `int`, always 1, then an array).

| Type | Fields |
|---|---|
| C3DMESH | name, int (vertex count), float, textures, materials, tris, trivertices, uvs, animinfo, meshanims, skinanims, tarray int, root bone, animgroups, events, ikchains, attachpoints, altmeshes, preattach, int |
| C3DTEXTURE | name, group, int |
| C3DMATERIAL | 3 scalars, string, scalar |
| C3DTRI | three trivertex indices, material |
| C3DTRIVERTEX | vertex index, uv index |
| C3DVECT2, C3DVECT3 | 2 or 3 floats |
| C3DBOX3 | 2 × C3DVECT3 |
| C3DANIMINFO | name, 2 scalars, source name |
| C3DMESHANIM | array of C3DMESHKEY (scalar, long array, C3DVECT3 array, C3DBOX3): vertex animation |
| C3DSKINANIM | scalar, int array, array of C3DUNCOMPMESHKEY (scalar, C3DVECT3 array): facial animation |
| C3DBONE | name, int array, offsets (C3DVECT3 array), weights (float array), vertex indices (int array), matrix1, matrix2 (C3DTRMATRIX), anims (C3DBONEANIM array), children (C3DBONE array), cylinder, 6 floats (±0.524 rad: joint limits), 2 int arrays |
| C3DBONEANIM | position keys (time, C3DVECT3), rotation keys (time, C3DCOMPQUAT: 6 bytes), 2 scalars |
| C3DTRMATRIX | 13 scalars: rotation (9, column-major), translation (3), one more (0 so far) |
| C3DCYLINDER | C3DTRMATRIX, C3DZCYLINDER (4 scalars) |
| C3DATTACHPT | name, 2 scalars, C3DTRMATRIX |
| C3DATTACHPRE | name, C3DTRMATRIX |
| C3DALTMESH, C3DANIMGROUP | name |
| C3DIKCHAIN | 3 names, C3DTRMATRIX, array of C3DIKITER (name, scalar), 2 scalars |
| C3DEVENT | never non-empty in the game; layout unknown (the decoder refuses a non-empty one) |

Verification (`c3d.py check`): for every mesh in the 20 script packages, the decoder's reads in the C3D block equal the original's (position and size, in order); in the stock part it reads every byte the original reads, and nothing else except what the original skips by seeking (lazy arrays it does not load) and the property block; and it ends at the export's last byte. Result: all 464 meshes identical to the original (after one correction found by the check: the stock `FMeshTri` is 20 bytes in this build, not UT's 16; it only shows in the six plain `Mesh` objects with stock triangles).

## Skinning

* **Vertex order is shared with the stock mesh.** C3D vertex *i* is stock `LodMesh` vertex *i*, and C3D triangle *k* is stock face *k* with the same corners (all faces, in DS9_Sisko, DS9_JerradoLion, GrigariMarauder). `C3DMESH` field 1 is the vertex count (the stock `ModelVerts`). So a replacement `GetFrame` only has to produce positions in stock order; stock faces, wedges and UVs can be drawn as they are.
* **Characters are skinned, many creatures and props vertex-animated.** `shared.Male` has no geometry: it is a 3ds Max Biped skeleton (`Bip01_*`, 38 bones) with 274 animations, borrowed by the human characters through `C3DALTMESH`. A character mesh (for example `DS9_Sisko`) holds its geometry, the same skeleton with bind transforms and skin weights, and a few facial animations. `DS9_JerradoLion` instead has one bone and 29 mesh (vertex) animations.
* **Skin data**: each `C3DBONE` lists the vertices it moves (vertex indices, offsets in the bone's frame, weights); every vertex's weights sum to exactly 1.
* **Bind pose**: with `matrix2` as the bone's transform relative to its parent (rotation stored column-major) and world = parent × local, `position = Σ weight × (world × offset)`. For multi-bone vertices the bones agree to a median of 0.002 units (Sisko, Grigari), and the result is a recognisable figure. A minority at some joints (clavicle/upper arm, pelvis/thigh; for Kira also the spine) disagrees by up to 9 units: those offsets were not all captured in the `matrix2` pose. Not resolved; the original `ULodMesh::GetFrame`, run in the emulator, is the reference to settle it (and the animation evaluation).
* `tools/c3d_skin.py bind <pkg> <mesh> --obj out.obj` computes and reports this.

## Animation and skinning, verified against the original GetFrame

`tools/getframe.py` runs the original's `ULodMesh::GetFrame` in the emulator. It can also call C3D natives with constant arguments (`--native`, `--late-native`: it builds the bytecode and gives the constant opcodes Python handlers in `GNatives`), make the actor a player pawn (`--player`), advance the animation groups (`--tick`, `--ticks`) and dump the group records (`--dump-groups`). For the rest: it deserializes the character mesh and its alternate mesh (`shared.Male`) into live objects, gives the code a minimal object system (`StaticFindObject`, `StaticLoadObject`, `StaticConstructObject` answered from the loaded objects; a global `FName` table; `FGlobalMath` constructed), a fake level and actor, and calls `C3DReinitialiseIfNecessary` and `GetFrame`. `--trace` logs every `C3DTRMATRIX` point transform; `--watch <hex>` logs which instructions read given bytes (that is how the key decoder was found).

Established, for DS9_Sisko:

* **Skinning**: the original transforms exactly the decoded per-bone offsets (all 563 influences, in decode order) by each bone's world matrix and sums them by weight. In the rig pose the per-bone results agree to 0.0003 units.
* **Bone local transform** = `matrix2` · Translate(position key) · R(rotation key)ᵀ. The position key is in the bone's own (`matrix2`) frame; it matters for the pelvis, the root-motion bone, whose keys move; other bones' position keys are about zero. `matrix2` alone is *not* the rig pose (arms down instead of the T-pose), which is why the bind-pose test disagreed at shoulders and hips.
* **Rotation keys (`C3DCOMPQUAT`, 6 bytes)**, decoded by `Engine.dll` `0x104b3e70`: all four quaternion components, unsigned, mapped linearly to [−1, 1]: x = bits 0–10 / 1023 − 1, y = bits 11–21 / 1023 − 1, z = bits 22–31 / 511 − 1, w = the next 16-bit word / 32767 − 1. The identity is `ff fb df 7f fe ff`. **The decoded quaternion is not normalised** (it is off unit length by up to about 0.001), nor is any interpolation result: `0x104b4540` computes sin((1−t)θ)/sin θ · a + sin(tθ)/sin θ · b with θ = acos(a·b) on the raw values (plain lerp when a·b is within 10⁻⁶ of 1; `0x104b38a0` flips b to a's hemisphere first), and only the matrix conversion (`0x104b3670`) divides by |q|². A reimplementation that normalises first is slightly off wherever two different quaternions are blended (`c3d_skin.slerp_c3d`).
* **Time and interpolation**: `C3DANIMINFO` field 1 is the duration in seconds; animation time = `AnimFrame` × duration; key times are seconds. Rotations are slerped between the surrounding keys (`0x104b4540`), positions interpolated linearly.
* **Borrowed animations** (from an alternate mesh such as `shared.Male`, searched in the order the mesh lists them): position keys are scaled by the character's scale over the source's. The scale is `C3DMESH`'s last field (`CHARSCALE` in `#exec MESH C3DIMPORT`: Male 100, Female 94), so Kira (94) playing a Male animation moves 0.94 as far.
* **Vertex (mesh) animation**: packed keys as described under "Call chain"; verified on DS9_JerradoLion.
* **Output**: GetFrame maps C3D (x, y, z) to Unreal (−z, −x, y) and applies the actor's frame.

### Verification

`tools/c3d_skin.py` (`posed`, `vertex_frame`, `to_unreal`) against the original `GetFrame`, per vertex, no fitting:

| Mesh | Animation (source) | Frame | Max difference (units) |
|---|---|---|---|
| DS9_Sisko | BaseReference (own) | 0 | 0.0000 |
| DS9_Sisko | BaseReady, Alerted1, ActivateWall (Male) | 0 | 0.0000 |
| DS9_Sisko | Alerted1 (Male) | 0.25, 0.5, 0.8 | 0.0001 |
| DS9_Kira | Alerted1 (Male, scaled 0.94) | 0.5 | 0.0000 |
| DS9_Kira | BaseReady (Male) | 0 | 0.0000 |
| DS9_Kira | RunF (Female) | 0.5 | 0.0000 |
| GrigariMarauder | BaseReference, BlownB (own) | 0, 0.4 | 0.0004 |
| DS9_JerradoLion | charge (vertex animation) | 0 | 0.0001 |

### Facial (skin) animation

Driven by `C3DPlaySkinAnim()` (opens a channel, returns its tag) and `C3DSetSkinAnim(Tag, Sequence, FrameTime, Weight)` / `C3DTweenSkinAnim`; the scripts use the sequences `blink`, `eyebrows`, `phonemes` and `mouth`.

* A `C3DSKINANIM` lists the vertices it moves (field 1), keys of one position per listed vertex with a time in seconds (field 2), and an **attachment point** (field 0) whose frame the positions are in. Every vertex not listed is untouched.
* `FrameTime` is in seconds, interpolated linearly between keys and clamped to the last.
* Each listed vertex moves from its skinned position towards the key position (in the attachment frame) by `Weight`.
* **Attachment points sit on triangles**: `C3DATTACHPT` field 2 is a triangle index, field 3 a local matrix. Frame: origin at the triangle's corner 0, x along corner 0 → corner 2, n = normalised (c2 − c0) × (c1 − c0), columns (x, −n, n × x), then the local matrix. The facial animations of the officers use attachment point 7, `FaceAttach` (triangle 338, identity).
* Verified (`tools/c3d_skin.py` `skin_anim`, `attach_frame`), DS9_Sisko `blink`, FrameTime 0.5/0.01/0.025 s, weight 1/0.5/0.3: maximum difference 0.00009 units.

### Animation groups (C3DPlayAnim, C3DTweenAnim)

* A mesh has animation groups (`C3DANIMGROUP`; the humans: 0 FullBody, 1 LowerTorso, 2 UpperTorso). Each bone lists its groups (`C3DBONE` field 1, e.g. pelvis [0, 1], spine and arms [0, 2]) and follows the highest one. The mesh state holds one 0x78-byte record per group (`state+0x160`, count at `+0x154`): animation index `+0x10`, mode `+0x1c`, kind `+0x20` (1 playing, 2 tweening), times `+0x30..0x3c` (the tween time at `+0x3c`).
* **Only player pawns (`ACTVE_PlayerPawn`) are animated by the groups.** For every other actor, `AActor::C3DGetActorAnimState` re-derives the animation from `AnimSequence`/`AnimFrame` on each update, so group animations have no effect.
* **Time** advances in `AActor::Tick`, which calls `FUN_10495b70(group, DeltaSeconds)` on `state+0x28` for groups 1 and up; `C3DUpdateAnimationState(actor)` then rebuilds the skeleton, and the renderer's `C3DGetActorAnimState` and `GetFrame` follow.
* **Tween**: from the pose at the moment of the call to the new animation at its time 0, weight = elapsed / TweenTime (linear), rotations slerped by the shortest arc. The animation's own clock starts after the tween; the rest of the tick that completes it is dropped. A TweenTime of 0 produces NaNs in the original (division by zero), so scripts must not use it.
* Verified (`tools/c3d_skin.py` `posed_groups`, `tools/check_tween.py`), DS9_Sisko with BaseReady on FullBody and LedgeHang played on UpperTorso with a 0.1 s tween: mid-tween (0.03 s, 0.05 s), tween finished and the animation at 0.2 s all match to 0.00002 units. (The earlier 0.006-unit mid-tween difference came from normalising the key quaternions before blending; see "Rotation keys".)

### Joint and attachment queries

The most used C3D natives in the scripts (`C3DGetAttachPtCoords` 170 calls, `C3DGetJointWorldPos` 27) read the current pose; they do not update it (the caller runs `C3DUpdateAnimationState` or the renderer has). `getframe.py --query` calls them after `GetFrame` with out parameters (`vec`, `rot`) and compares with `tools/c3d_skin.py` `query()`:

* **Frames**: a joint's frame is its bone world matrix; an attachment point's frame is `attach_frame` (kind 1: on a triangle, see above; **kind 2**, used by weapons and props: the stored `C3DATTACHPT` matrix itself, in mesh space).
* **World** (`C3DGetJointWorldPos`, `C3DGetAttachPtCoords`; `FUN_1032d3d0`): the C3D frame goes through the inverse of `C3DGetWldToC3DTM`, so position = Location + Ra · P · t and rotation = Ra · P · R · Pᵀ, with P the axis change (x, y, z) → (−z, −x, y) and Ra the actor's rotation. The rotation is *conjugated*: its input axes are Unreal's too. Then `FCoords::OrthoRotation` (X/Y/Z axes = the matrix columns, `FUN_1032db10`). `C3DGetWldToC3DTM` takes sines of the exact angles; mesh drawing (`GetFrame`) uses GMath's sine table instead (angles quantised to multiples of 4 units), so the two differ slightly for rotators that are not multiples of 4. It also handles DrawScale, the 3D scale and PrePivot (not checked yet) and an extra rotator at actor `+0x21c`.
* **Local** (`C3DGetJointLocalPos`): the same with the actor at the origin, unrotated.
* **Rel** (`C3DGetJoint{World,Local}PosRel`): rotation × (the bone's `matrix2`-chain rotation, converted the same way)ᵀ; the reference is the `matrix2` pose, not BaseReference (they differ by 72° at the upper arm).
* **`C3DGetAttachPtOffset`** is not converted consistently: the position is mapped to Unreal axes, but the rotator is `OrthoRotation` of the raw C3D-axis matrix. Scripts use it on weapons (`IK_RightHandWeaponRot`), so a port must keep this.
* Verified (DS9_Sisko Alerted1, DS9_Kira RunF/Alerted1; actor at the origin and moved/rotated, rotators that are not multiples of 4): positions to 0.0001 units, rotators to 1–4 units (single-precision rounding in the original's matrix chain; 4 units = 0.02°).

### Attaching actors (C3DAttach)

`Attached.C3DAttach(Holder, ObjPt, ThisPt)` (`0x1030442b`) adds a 0x50-byte record to the *holder's* mesh state (count `+0x174`, capacity `+0x178`, array `+0x180`): the attached actor's state (`+8`), the two point names, and a matrix. On each holder update (`C3DGetActorAnimState` → `C3DGetAttachmentsState`, `0x10303774`; `FUN_10495900` refreshes the matrix) the attached actor gets **`Rotation` written directly and is moved with `XLevel->FarMoveActor(Location)`** (vtable `+0x9c`), so attachment changes gameplay state, not only drawing. The state's owning actor is at `UC3DMESHSTATE +0x1d0`.

Placement (`c3d_skin.attach_placement`): the attached actor's ThisPt frame coincides with the holder's ObjPt frame in the world: R2 = Rh · Rtᵀ, Location = ph − R2 · tp (holder frame (ph, Rh) as for `C3DGetAttachPtCoords`; attached point (tp, Rt) in its own actor space). Verified with `getframe.py --attach` (a second actor) for DS9_Phaser on Sisko's RightHand, DS9_ArmorBelt_Kira on Kira's Waist, DS9_FederationBreather on Kira's Face: Location to 0.0001 units, Rotation to 1–4 units, and the attached mesh's vertices at that place to 0.00001. An unanimated attached prop is drawn at its first vertex key.

### The per-frame update and bone overrides

`C3DGetActorAnimState` (the renderer calls it for every C3D actor; the body is `FUN_10326b70`) does, in order:

1. return if the state was already updated at this `Level.TimeSeconds` (`state+0x1bc`);
2. for actors that are not `ACTVE_PlayerPawn`: `C3DGetAnimState` re-derives the pose from `AnimSequence`/`AnimFrame` and skins it;
3. for pawns (when the string at LevelInfo `+0x634` is empty): raise the script event `UpdateHeadAnimation` (NPC head turning, `Pawn.uc`);
4. `C3DApplyIK`;
5. if a bone was overridden (`state+0x194`, set by the natives below) or the actor is a player pawn: skin again (`FUN_10481940`);
6. `C3DGetAttachmentsState` (attached actors, above); clear `state+0x194`.

After it, `Render.dll` raises `C3DPreRender` for actors with bit 0 of `+0x270` set. The player does its overrides in `UpdatePlayerIK()` (`CTV_Player.uc`): `C3DUpdateAnimationState(self)` rebuilds the skeleton from the groups, then `ApplyBackBend`, `ApplyBackTwist`, `ApplyFeetAlignment`, `ApplyHeadRotation`, `ApplyWeaponIK`, `BlendIK`. An override made at any other time is lost at the next rebuild (step 2) or never skinned. `getframe.py` reproduces the player order with `--player --native C3DIsBoned --dt 0.3 --late-native C3DUpdateAnimationState:o=self --late-native <override>` (the `--native` is only there so that the level time advances; `--in-event` hooks the two events).

Overrides (`tools/c3d_skin.py`, checked by `tools/check_bone_overrides.py` against dumps of the original):

| Native | Effect | Verified |
|---|---|---|
| `C3DApplyRotation(Bone, Axis, Angle)` | local transform post-multiplied by a rotation about the bone's own axis: Pitch x, Yaw y, Roll z (C3D bone frame), degrees | exact (3 cases) |
| `C3DApplyWorldRotation(Bone, Rotation)` | world rotation pre-multiplied by Pᵀ·R·P, R from GMath's sine table (`GMath.UnitCoords / Rotation`), pivot at the bone | exact (3 cases) |
| `C3DRemoveRotation(Bone, bYaw, bPitch, bRoll)` | rotation relative to the bind pose (W·B⁻¹, C3D axes) written as Euler angles Ry(a)·Rx(b)·Rz(c) (`FUN_104ad170`, the IK's routine); yaw zeroes a, pitch b, roll c (`FUN_10497260`) | 0.00006 units (3 cases) |

All three modify the runtime bone in place and set `state+0x194`; children follow.

### IK (C3DApplyIK)

The humans' chains are in `shared.Male` (8: RightArm, LeftArm, RightHand, LeftHand, RightLeg, LeftLeg, RightFoot, LeftFoot); the characters themselves have none. `C3DIKCHAIN`: name, root bone, end bone, a matrix (f3), a list of (bone, axis) steps (RightArm: Forearm 0, UpperArm 2, UpperArm 1, Forearm 0, Clavicle 1; legs: Calf 0, Thigh 0, Thigh 1; hand and foot chains: the bone itself), the number of passes (f5: 4) and a distance threshold (f6: 0). Script targets them by name: position chains (`*Arm`, `*Leg`) with `C3DSetIkTargetPosition[Abs]`, orientation chains (`*Hand`, `*Foot`) with `C3DSetIkTargetOrientation[Abs]`, each with a blend factor; `C3DClearIkTarget` removes a target. The player's feet (ground alignment) and arms (two-handed weapons) use this every frame (`CTV_Player.uc`, `BlendIKChain`).

State: target records at `state+0x1b4` (0x38 bytes, count `+0x1a8`: chain index `+0xc`, kind `+0x10` 1 actor-relative (actor `+0x1c`, offset `+0x20`) or 0 absolute (position `+0x20`, rotation `+0x2c`)); chain records at `state+0x170` (0x5c bytes, count `+0x164`: active `+0x10`, solve-from-base-pose `+0x14` (default 1, `C3DApplyIKOnBasePose`), type `+0x18` 0 position / 1 orientation, target matrix `+0x1c`, blend `+0x50`, root and end runtime bones `+0x54`, `+0x58`). A runtime bone holds its animation transform A at `+0` (local = `matrix2` · A), a saved copy at `+0x34`, its `C3DBONE` at `+0x98` and its parent at `+0x9c`.

`C3DApplyIK` (`0x1030253b`) converts each target (a world position through `C3DGetWldToC3DTM`; a rotator into a matrix) and `FUN_1048d930` solves each active chain:

* **Position chain**: cyclic coordinate descent. Every chain bone's A is saved; with solve-from-base-pose it is reset to identity (so the solve starts from the `matrix2` pose, not the animation). Then, for each pass and each (bone, axis) step: A is read as Euler angles Ry(a)·Rx(b)·Rz(c) (`FUN_104ad170`; c is taken as 0 when its cosine is ≥ 0.9999), the step's angle is zeroed (axis 0 a, 1 b, 2 c), the end effector (f3's translation in the end bone's frame) and the target are taken into that angle's frame, and the angle becomes the signed angle between them in its plane (zx, yz, xy; `FUN_104b8b80`), clamped to the joint limits (`C3DBONE` f10/f11 for a, f12/f13 and ±90° for b, f14/f15 for c). A loses its translation during the solve. The loop ends early when the effector is within f6 of the target. Finally every chain bone's rotation is slerped from the saved one by the blend factor and gets its saved translation back (`FUN_104977b0`).
* **The joint limits are those of the mesh that owns the chain** (`shared.Male`: elbow 4°..147°, knee 0°..148° and so on). The character meshes carry ±30° placeholders on every bone, which are not used.
* **Orientation chain**: the end bone's world rotation becomes Pᵀ·R·P·F3ᵀ (the rotator in C3D axes times the transposed rotation of the chain matrix), then its A is slerped from the saved one by the blend factor.
* Verified (`tools/c3d_skin.py` `ik_position`, `ik_orientation`; `tools/check_ik.py`), DS9_Sisko, 8 cases: both arms and both legs to position targets (blend 1, 0.6, 0.35; from the base pose and from the animated pose), right hand and left foot to orientation targets (blend 1, 0.5). The original moves vertices by 3.5 to 44 units; the offline result differs by at most 0.0001.
* **Targets in the world**: a position goes through `C3DGetWldToC3DTM` (`c3d_skin.world_to_c3d`: Pᵀ·Raᵀ·(w − Location − PrePivot)/DrawScale, exact sines). An orientation target for a rotated actor is a world rotation: the end bone's rotation is Pᵀ·Raᵀ·R(Rotation)·P·F3ᵀ, with R from GMath's sine table (rotators that are not multiples of 4 differ).
* **Targets relative to an actor** (`C3DSetIkTargetPosition(chain, Target, Offset)`, `C3DSetIkTargetOrientation(chain, Target, RelRotation)`; the player's weapon hand uses the second): position = Target.Location + R(Target.Rotation)·Offset; orientation = Pᵀ·Raᵀ·R(Target.Rotation)·P·**R(RelRotation)**·F3ᵀ. The relative rotation is applied as it is, in C3D axes, without the conversion the target's own rotation gets; a port has to keep that.
* **Several chains** run in the order of the chain list (RightArm, LeftArm, LeftHand, RightHand, LeftLeg, RightLeg, LeftFoot, RightFoot), whatever order the script set the targets in: an arm's position chain before its hand's orientation chain (`c3d_skin.apply_ik`). `C3DClearIkTarget` restores the animation.
* Verified (`tools/check_more.py`): moved and rotated actor, position and orientation; target actor, position and orientation, actor at the origin and moved; arm + hand in both script orders; three chains; cleared target. All within 0.0002 units.

### InheritBone, ClearYaw, ClearPitch, ClearRoll (C3DPlayAnim, C3DLoopAnim, C3DTweenAnim)

Used by nearly every upper-body animation call in the scripts (`'Bip01_Spine'` with lock flags). The arguments are stored in the group record: the bone at `+0x64`, the three flags at `+0x68..0x70`, a weight at `+0x74`.

* On every skeleton update, when the bone being built is a group's InheritBone (`0x10481069`): if the group is tweening (kinds 2, 4, 5) the weight is raised to elapsed/TweenTime; when tweening out (kind 6) it is lowered to 1 − that. Then, if the weight is not 0, the bone's rotation relative to its bind pose goes through `FUN_104ad3e0` and the result is slerped in by the weight (`FUN_104974b0`).
* `FUN_104ad3e0` is a **swing-twist split in C3D axes** (yaw about y, pitch about x, roll about z), not the Euler split of `C3DRemoveRotation`: for an axis k, Q is the shortest rotation taking the image of k back onto k (nothing happens if it points more than about 172° away), T = Q·rel is the twist about k. One flag: that twist is removed (T⁻¹·rel). Two flags: only the twist about the third axis is kept (T). Three: identity. No flag: nothing at all, so `InheritBone` without a clear flag has no effect.
* **The weight depends on the frame rate.** It only grows when an update sees the tween in progress. A tween that completes within one tick leaves it at 0 and the option then does nothing for the whole animation; with small ticks it ends just under 1. A port must reproduce "weight = largest tween progress seen so far", not assume 1.
* Verified (`c3d_skin.inherit_bone`, `tools/check_more.py`): each single flag, two flags, all three, none, another bone, weight 0.8 after the tween, and the one-tick tween with no effect: all 0.00001 units.

Group record kinds (`+0x20`, from the tick routine `FUN_10495b70`): 0 idle, 1 playing once (clock `+0x18` advances by DeltaSeconds × rate `+0x24`; at the animation's duration it stops and calls the end callback, which raises `C3DAnimEnd`), 2 tween then play, 3 looping (clock wraps with fmod), 4 tween then loop, 5 tween only, 6 tween out (then the group is reset to "NONACTIVE"). A queued next animation sits at `+0x4c..0x58`.

### Vertex animation between keys, DrawScale, PrePivot, NPC heads

* **Vertex (mesh) animation**: linear interpolation between the two keys around time = AnimFrame × duration (`C3DMESHKEY` field 0 is the key's time in seconds), clamped at the ends (`c3d_skin.vertex_frame_at`; DS9_JerradoLion `charge` at six times, 0.00002 units).
* **DrawScale and PrePivot**: a mesh vertex or world query position is Location + PrePivot + Ra·(DrawScale·P·t); PrePivot is added unrotated. Rotations are unaffected. The local queries (`C3DGetJointLocalPos`, `C3DGetAttachPtOffset`) ignore both. An actor attached to a scaled holder is placed with its own point's offset multiplied by the *holder's* DrawScale. Verified with DrawScale 0.6 and 1.7 and PrePivot (3, −2, 5), actor at the origin and moved.
* **NPC head turning**: for a pawn that is not a player, the update raises the script event `UpdateHeadAnimation` (through `FindFunctionChecked` and `ProcessEvent`) after rebuilding the pose and before IK; a bone override made inside it (`Pawn.uc` calls `C3DApplyWorldRotation('Bip01_Head', ...)`) is skinned in the same update. Verified with both override natives (`getframe.py --pawn --in-event`).

Not examined: `C3DTweenOutAnim`, the `MinRate` of `C3DLoopAnim`, `C3DSetFullBodyAnimType`, `C3DBonedTrace` (bone collision cylinders), `C3DCopySkinAnimState`, `C3DTweenSkinAnimDelay`, the speech-driven mouth shapes, and the attached actor's own DrawScale. Everything else the scripts call on a C3D mesh is reproduced above.

### Which animation kind plays; the group natives (session 11)

* **Vertex or skeleton**: for an actor with AnimType 0 (every actor), `C3DGetAnimState` counts the vertex keys of the animation in the mesh that holds it (`FUN_104a0980`): with vertex keys it is a vertex animation (mode 2), otherwise skeletal (mode 1). Skinned meshes with their own keyed animations (PAWNAI.AdRoss BaseReference, BAJ palm trees, the tricorder) therefore play them as vertex animations, and the same mesh plays shared.Male's animations on its skeleton. Verified in the emulator (`va_*` dumps). `getframe.py --init-anim` is needed for such a mesh with a borrowed animation: creating the state with it reads past the key list in the emulator.
* **Group record writes**: `C3DPlayAnim` (rate default 1, tween time default 0.2): animation, clock 0, tween elapsed 0, mode 1 if Boned else 2, kind 2, InheritBone and its flags (the weight is not reset). `C3DTweenOutAnim`: kind 6, elapsed 0, tween time. `C3DIsAnimating`: kind != 0. `C3DFinishAnim`: kind 3 -> 1, 4 -> 2; when the kind is not 0 the group index goes to state +0x1a4 and the latent action is 400. `C3DUpdateAnimationState(A)`: only if A's state is older than the level time; player pawns through `C3DGetAnimState`, others `C3DGetActorAnimState`.
* **Tick** (`FUN_10495b70`): see "Group record kinds" above; a queued animation (+0x4c) replaces the current one with a tween (kind 5 of mode 4) first.
* **Group 0 from the actor**: time = AnimFrame x length; with AnimFrame < 0 (stock TweenAnim) the target is `TweenAnimFrame` (a game variable) x length, tweened over 1 / (frames x TweenRate), elapsed (frames x AnimFrame + 1) / (frames x TweenRate), frames = (int)(length x 30 + 0.5), but only once the state has been drawn (state +0x1cd, set by GetFrame); before that the target pose is shown directly.

### Call chain (for further work)

* `ULodMesh::GetFrame` (`0x10304863`): if `HasC3D` (`this+0xf0`), calls `FUN_1032b5a0(mesh, actor, &coords, verts, stride, actor+0x26c, 1, &lod)`.
* Actor fields used (32-bit layout): flags `+0x28`, `XLevel` `+0x60` (level times `+0xdc`, `+0xf8`), `AnimSequence` `+0x48`, `AnimFrame` `+0x4c`, rates `+0x54`, `+0x58`, rotation `+0xd4`, `Mesh` `+0x128`, `DrawScale` `+0x130`, scale factors `+0x134..0x13c`, prepivot `+0x140..0x148`, an extra rotation `+0x21c`, animation mode `+0x268`, mesh state `+0x26c`.
* Mesh state: `+0x28` the `C3DMESH`, `+0x2c` mode, `+0x160` animation state (`+0x10` animation index, `+0x1c` mode, `+0x20` blend kind, `+0x34..0x3c` times), `+0xe4..0xf0` vertex buffer, `+0x10c` bounding box, `+0x1bc`/`+0x1c4` last update times.
* `FUN_104ae360`: vertex (mesh) animation; packed vertices are x bits 0–10, y bits 11–21, z bits 22–31 (signed), scaled by `C3DMESH` field 2 × ⅛, ⅛, ¼. `FUN_1048ffb0`: facial (skin) animation.
* `FUN_104accb0`: `C3DTRMATRIX` point transform, x′ = x·m0 + y·m3 + z·m6 + m9 (column-major); the 13th value is a flags byte (low three bits set = identity, bits 1–2 = translation only).
* The skinning loop calls the point transform from `0x10481bd5`.

## Other classes

* `UFliTexture::Serialize` (`0x10303819`): `UTexture::Serialize`, two `int`s, then the FLIC frame data into the native part (`+0x28`) of the object referenced by the `Flic` property (held at `this+0xe0`).
* `UC3DFLIC::Serialize` (`0x103027ca`): `UObject::Serialize` only (tagged properties).
* `UC3DMESHSTATE::Serialize` (`0x1030179e`): its own header (magic `0xFFFFDE80`, a version, 2 = current) followed by per-actor animation state; old data without the magic is upgraded with `SetLibVersion(11)`.
* `ULevel::Serialize` (`0x10405640`): the version 69 to 73 tail described in [PHASE0_RESULTS.md](PHASE0_RESULTS.md).

## Coverage

Whole install, 2026-11-26: 164,818 exports of the classes above (Model, Polys, C3DMESHSTATE, Texture, Palette, Sound, LodMesh, C3DFLIC, FliTexture, Level, Font, Mesh) in all 74 maps, 20 script packages, 41 texture and 41 sound packages: every one consumed exactly by the original's own code. Details in [PHASE0_RESULTS.md](PHASE0_RESULTS.md), "Second session".
