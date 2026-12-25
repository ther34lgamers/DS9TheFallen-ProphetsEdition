#!/usr/bin/env python3
"""Run The Fallen's own ULodMesh::GetFrame for a C3D character in the emulator and compare it with the offline skinning.

  getframe.py <system dir> [--mesh PLYR.u:DS9_Sisko] [--alt Shared.u:Male] [--anim BaseReference] [--frame 0.0] [--obj OUT.obj]
              [--trace]

What it sets up (docs/FORMAT.md, "GetFrame path"):
  * the mesh and its alternate mesh (the shared animation set) deserialized into emulator objects that stay alive, names interned
    into one global FName table (FName::Names);
  * FGlobalMath constructed (sine/cosine tables for rotation math);
  * stand-ins for UObject::StaticFindObject (the C3DMESHSTATE class; meshes by name) and StaticConstructObject (allocates and
    constructs a UC3DMESHSTATE);
  * a fake level (times) and actor (Mesh, AnimSequence, AnimFrame, unit draw scale, no rotation);
then calls C3DReinitialiseIfNecessary(actor) and ULodMesh::GetFrame(verts, 12, identity coords, actor, lod).

Prints how far the vertices are from tools c3d_skin.py's bind pose (after the C3D to Unreal axis change), and writes an OBJ.
Optionally (FORMAT.md, "Joint and attachment queries", "Attaching actors"):
  --location/--rotation   place the actor (GetFrame output is in the world)
  --query SPEC            call a query native after GetFrame with out parameters (vec, rot) and compare with c3d_skin.query
  --attach PKG:MESH:ObjPt:ThisPt   a second actor attaches itself with C3DAttach; both are updated, the attached actor's
                          Location/Rotation and vertices are compared with c3d_skin.attach_placement
Needs unicorn and pefile.
"""
import argparse, os, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg
from serialize_check import Runner
from ue_emu import EmuError, TailCall

# 32-bit layout of the game's AActor (from the decompiled C3D code)
A_FLAGS, A_NAME, A_CLASS, A_XLEVEL, A_ANIMSEQ, A_ANIMFRAME = 0x28, 0x20, 0x24, 0x60, 0x48, 0x4c
A_ANIMRATE54, A_ANIMRATE58, A_MESH, A_ANIMMODE, A_MESHSTATE = 0x54, 0x58, 0x128, 0x268, 0x26c
A_DRAWSCALE, A_SCALE3D, A_PREPIVOT = 0x130, 0x134, 0x140
A_LOCATION, A_ROTATION = 0xc8, 0xd4                          # as in UT 436 (Rotation confirmed by the C3D code; Location assumed)


class World:
    def __init__(self, system):
        self.run = Runner(system); self.emu = e = self.run.emu
        # C++ statics with constant initialisers (e.g. the C3D library's identity quaternion at 0x10671760, which a slerp
        # reads for every matrix flagged "no rotation"): the DLL entry point would set them; without them such a quaternion
        # is zero and blends silently keep the other operand. Class and native registrations are not run (see ue_emu).
        self.static_init = e.run_plain_static_initialisers()
        self.names = ['None']; self.index = {'none': 0}
        self.objects = {}                                       # lower-case name -> emulator object
        self.packages = {}                                      # lower-case package name -> placeholder UPackage
        # the global name table: TArray<FNameEntry*> at FName::Names
        self.names_arr = e.sym('?Names@FName@@0V?$TArray@PAUFNameEntry@@@@A')
        self.entries = e.alloc(4 * 65536); e.w32(self.names_arr, self.entries); self._sync()
        gm = e.sym('?GMath@@3VFGlobalMath@@A')
        try: e.call(e.sym('??0FGlobalMath@@QAE@XZ'), this=gm)
        except KeyError: print('note: no exported FGlobalMath constructor; rotation tables stay empty')
        # fake classes: one for C3DMESHSTATE (StaticFindObject), one for everything else we create
        self.vt_class = e.make_vtable([(lambda e_, ecx, a: 0, 0)] * 64)      # slot 0x74: GetPropertiesSize -> 0
        self.ms_class = e.alloc(0x600); e.w32(self.ms_class, self.vt_class); e.w32(self.ms_class + 0x4d8, 0)
        self.any_class = e.alloc(0x600); e.w32(self.any_class, self.vt_class)
        e.hook_addr(e.sym('?StaticFindObject@UObject@@SAPAV1@PAVUClass@@PAV1@PBDH@Z'), self.find_object)
        # FName(const TCHAR*, EFindName): Core's name tables were never initialised; intern into the global table instead
        def fname_ctor(e_, ecx, a):
            s = e_.cstr(a[0]) if a[0] else 'None'
            if a[1] == 0 and s.lower() not in self.index: e_.w32(ecx, 0)       # FNAME_Find of an unknown name -> None
            else: e_.w32(ecx, self.name(s))
            return ecx
        for n, addr in e.module('core.dll').exports.items():
            if n.startswith('??0FName@@QAE@PBDW4EFindName@@@Z'): e.hook_addr(addr, fname_ctor, pops=8)
        e.hook_addr(e.sym('?StaticConstructObject@UObject@@SAPAV1@PAVUClass@@PAV1@VFName@@K1PAVFOutputDevice@@@Z'), self.construct)
        for sym, fn in (('?StaticLoadObject@UObject@@', self.load_object), ('?LoadPackage@UObject@@', self.load_package)):
            for m in e.modules:
                for n, addr in m.exports.items():
                    if n.startswith(sym): e.hook_addr(addr, fn)
        self.log = []; self.results = []; self.outvars = {}; self.outs = []; self.query_outs = []; self.target = 0

    def name(self, s):
        k = s.lower()
        if k not in self.index:
            self.index[k] = len(self.names); self.names.append(s); self._entry(len(self.names) - 1, s)
            self._sync()
        return self.index[k]

    def _entry(self, i, s):
        e = self.emu; ent = e.alloc(0x10 + len(s) + 1)
        e.w32(ent, i); e.write(ent + 0xc, s.encode('latin-1') + b'\0'); e.w32(self.entries + 4 * i, ent)

    def _sync(self):
        if len(self.names) == 1: self._entry(0, 'None')
        self.emu.w32(self.names_arr + 4, len(self.names)); self.emu.w32(self.names_arr + 8, 65536)

    def find_object(self, e, ecx, a):
        name = e.cstr(a[2]) if a[2] else ''
        self.log.append(f'StaticFindObject({name!r})')
        if name.upper() == 'C3DMESHSTATE': return self.ms_class
        key = name.lower().split('.')[-1]
        if key in self.objects: return self.objects[key]
        if key in self.packages: return self.packages[key]
        return 0

    # ---- calling script natives with constant arguments ------------------------------------------------------------
    # An exec native reads each parameter by taking one opcode from the frame's code pointer (FFrame +0xc; +0x8 is the object)
    # and calling GNatives[opcode](Stack, Result) on the object; after the last one it skips the end-of-parameters byte.
    # GNatives is filled by start-up code that never ran, so the constant opcodes get Python handlers here.
    OPS = {'n': 0x21, 'f': 0x1E, 'i': 0x1D, 'b': 0x24, 'true': 0x27, 'false': 0x28, 'x': 0x0B}

    def install_constants(self):
        e = self.emu; gn = e.sym('?GNatives@@3PAP8UObject@@AEXAAUFFrame@@QAX@ZA')
        def handler(size, fmt=None, const=None):
            def h(e_, ecx, a):
                frame, result = a[0], a[1]; code = e_.r32(frame + 0xC)
                if const is not None: e_.w32(result, const)
                elif size: e_.write(result, e_.read(code, size)) if result else None
                e_.w32(frame + 0xC, code + size); return 0
            return (h, 8)
        table = {0x21: handler(4), 0x1E: handler(4), 0x1D: handler(4), 0x20: handler(4), 0x22: handler(12), 0x23: handler(12), 0x24: handler(1), 0x27: handler(0, const=1),
                 0x28: handler(0, const=0), 0x0B: handler(0)}
        gpa = e.sym('?GPropAddr@@3PAEA')
        def variable(e_, ecx, a):              # 0x01 here: an out variable; 4-byte address follows (our own encoding, not EX_InstanceVariable's)
            frame, result = a[0], a[1]; code = e_.r32(frame + 0xC); addr = e_.r32(code)
            size = self.outvars.get(addr, 4)
            if result: e_.write(result, e_.read(addr, size))
            e_.w32(gpa, addr); e_.w32(frame + 0xC, code + 4); return 0
        table[0x01] = (variable, 8)
        for op, h in table.items():
            slot = e.make_vtable([h]); e.w32(gn + 4 * op, e.r32(slot))

    def call_native(self, actor, spec, prepare_only=False):
        """spec 'C3DSetSkinAnim:n=Face,n=blink,f=0.5,f=1' (n name, f float, i int, b byte, r=p/y/r rotator, v=x/y/z vector, o object: self or an
        address or `target` (--target-actor), true/false, x omitted optional, vec/rot out variables)."""
        e = self.emu; name, _, args = spec.partition(':'); code = b''; outs = []
        for tok in [x for x in args.split(',') if x]:
            kind, _, val = tok.partition('=')
            if kind == 'n' and val.startswith('$'): code += bytes([0x21]) + struct.pack('<i', self.results[int(val[1:])])
            elif kind == 'n': code += bytes([0x21]) + struct.pack('<i', self.name(val))
            elif kind == 'f': code += bytes([0x1E]) + struct.pack('<f', float(val))
            elif kind == 'i': code += bytes([0x1D]) + struct.pack('<i', int(val))
            elif kind == 'b': code += bytes([0x24, int(val)])
            elif kind == 'r': code += bytes([0x22]) + struct.pack('<3i', *map(int, val.split('/')))      # rotator pitch/yaw/roll
            elif kind == 'v': code += bytes([0x23]) + struct.pack('<3f', *map(float, val.split('/')))    # vector x/y/z
            elif kind == 'o': code += bytes([0x20]) + struct.pack('<I', actor if val == 'self' else self.target if val == 'target' else int(val, 0))
            elif kind in ('true', 'false', 'x'): code += bytes([self.OPS[kind]])
            elif kind in ('vec', 'rot'):                     # out vector (3 floats) / out rotator (3 ints)
                buf = e.alloc(16); e.write(buf, bytes(12)); self.outvars[buf] = 12; outs.append((kind, buf))
                code += bytes([0x01]) + struct.pack('<I', buf)
            else: raise SystemExit(f'bad native argument {tok!r}')
        code += bytes([0x16, 0x16])                               # end of parameters (+1 spare)
        buf = e.alloc(len(code) + 16); e.write(buf, code)
        frame = e.alloc(0x40); e.w32(frame + 0x8, actor); e.w32(frame + 0xC, buf)
        result = e.alloc(64)
        addr = e.sym(f'?exec{name}@AActor@@QAEXAAUFFrame@@QAX@Z')
        def finish():
            return self._finish_native(name, code, buf, frame, result, outs)
        if prepare_only: return addr, frame, result, finish     # for a hook, which must tail-call instead of nesting Emu.call
        e.call(addr, this=actor, args=[frame, result])
        finish()

    def _finish_native(self, name, code, buf, frame, result, outs):
        e = self.emu
        used = e.r32(frame + 0xC) - buf
        r = e.r32(result); self.results.append(r)
        label = self.names[r] if 0 <= r < len(self.names) else ''
        vals = [struct.unpack('<3f' if k == 'vec' else '<3i', e.read(b, 12)) for k, b in outs]
        self.outs.append(vals)
        self.log.append(f'{name}: consumed {used} of {len(code)} bytecode bytes; result {r:#x} {label}'
                        + ''.join(f'; {k} {tuple(round(x, 4) for x in v)}' for (k, _), v in zip(outs, vals)))

    def load_object(self, e, ecx, a):
        """StaticLoadObject(Class, InOuter, Name, Filename, LoadFlags, Sandbox): answer from the objects already loaded."""
        name = e.cstr(a[2]) if a[2] else ''
        self.log.append(f'StaticLoadObject({name!r})')
        key = name.lower().split('.')[-1]
        return self.objects.get(key, 0)

    def load_package(self, e, ecx, a):
        name = e.cstr(a[1]) if a[1] else ''
        self.log.append(f'LoadPackage({name!r})')
        return self.packages.get(name.lower().split('.')[0], 0)

    def construct(self, e, ecx, a):
        cls, outer = a[0], a[1]
        self.log.append(f'StaticConstructObject(class={cls:#x})')
        if cls != self.ms_class: raise EmuError(f'StaticConstructObject of an unexpected class {cls:#x}')
        obj = e.alloc(0x400)
        e.w32(obj + A_CLASS, self.ms_class); e.w32(obj + 0x18, outer)
        return TailCall(e.sym('??0UC3DMESHSTATE@@QAE@XZ'), ecx=obj)      # the constructor returns `this` to our caller

    def load(self, pkg_path, export_name):
        p = uepkg.Package(pkg_path)
        ex = next(x for x in p.exports if x['name'] == export_name and p.class_name_of(x['cls']) in ('Mesh', 'LodMesh'))
        status, used, trace, obj = self.run.export(p, ex, keep=True, names=lambda i: self.name(p.names[i]))
        if status != 'OK': raise SystemExit(f'loading {export_name}: {status}')
        e = self.emu
        e.w32(obj + A_NAME, self.name(export_name)); e.w32(obj + A_CLASS, self.any_class)
        self.objects[export_name.lower()] = obj
        pk = os.path.splitext(os.path.basename(pkg_path))[0].lower()
        if pk not in self.packages:
            po = e.alloc(0x40); e.w32(po + A_NAME, self.name(pk)); e.w32(po + A_CLASS, self.any_class); self.packages[pk] = po
        e.w32(obj + 0x18, self.packages[pk])                     # Outer: the package
        return p, ex, obj


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('system'); ap.add_argument('--mesh', default='PLYR.u:DS9_Sisko'); ap.add_argument('--alt', default='Shared.u:Male', help='alternate meshes in lookup order, comma-separated pkg:name, or none')
    ap.add_argument('--anim', default='BaseReference'); ap.add_argument('--frame', type=float, default=0.0)
    ap.add_argument('--init-anim', help='AnimSequence while the mesh state is created; --anim is set afterwards (a mesh whose own first '
                    'animation has vertex keys starts in mesh mode, and creating its state with a borrowed animation reads past its key list)')
    ap.add_argument('--obj'); ap.add_argument('--trace', action='store_true', help='log the C3DTRMATRIX point transforms')
    ap.add_argument('--trace-out', default='build/ds9/getframe-transforms.json')
    ap.add_argument('--watch', help='hex bytes: log the instructions that read them during GetFrame')
    ap.add_argument('--native', action='append', help="call a C3D native after initialisation, e.g. 'C3DSetSkinAnim:n=$0,n=blink,f=0.5,f=1' ($k: result of the k-th call)")
    ap.add_argument('--dt', type=float, default=0.0, help='advance level time by this much after the natives')
    ap.add_argument('--late-native', action='append', help='like --native, but called after the time step (e.g. C3DUpdateAnimationState:o=self)')
    ap.add_argument('--tick', type=float, default=0.0, help="advance the animation groups 1.. by this DeltaSeconds, as AActor::Tick does")
    ap.add_argument('--ticks', type=int, default=1, help='number of --tick steps')
    ap.add_argument('--tick-update', action='store_true', help='call C3DUpdateAnimationState(self) after every --tick step, as a running game does '
                    '(the InheritBone weight only grows while a tween is seen in progress)')
    ap.add_argument('--dump-groups', action='store_true', help='print the mesh state\'s animation group records after the natives')
    ap.add_argument('--query', action='append', help="call a native after GetFrame (out parameters: vec, rot), e.g. 'C3DGetAttachPtCoords:n=RightHand,vec,rot'")
    ap.add_argument('--attach', help="PKG:MESH:ObjPt:ThisPt: a second actor with that mesh calls C3DAttach(this actor, ObjPt, ThisPt) after GetFrame; then both are updated and the second one's frame is fetched")
    ap.add_argument('--in-event', help="NATIVE-SPEC: with --pawn, run this native inside the script event the update raises "
                    "(UpdateHeadAnimation), e.g. 'C3DApplyWorldRotation:n=Bip01_Head,r=0/8192/0'")
    ap.add_argument('--target-actor', help="x,y,z:pitch,yaw,roll: a bare second actor; pass it to natives as o=target (IK target actors)")
    ap.add_argument('--drawscale', type=float, default=1.0); ap.add_argument('--prepivot', help='actor PrePivot x,y,z')
    ap.add_argument('--pawn', action='store_true', help='make the actor an APawn in a level with a LevelInfo, so the update raises the script event '
                    'UpdateHeadAnimation; the native given with --in-event runs inside it (as Pawn.uc turns NPC heads)')
    ap.add_argument('--watch-group', help="G:OFFSET:LENGTH (hex offsets): after the --native calls, log which instructions read these bytes of animation group G's record")
    ap.add_argument('--dump-ik', action='store_true', help="print the mesh state's IK chain records (state+0x170) after GetFrame")
    ap.add_argument('--dump', help='write the original vertices and the --query out values as JSON')
    ap.add_argument('--location', help='actor Location x,y,z'); ap.add_argument('--rotation', help='actor Rotation pitch,yaw,roll')
    ap.add_argument('--player', action='store_true', help='make the actor an ACTVE_PlayerPawn (group animation, not AnimSequence)')
    a = ap.parse_args()
    w = World(a.system); e = w.emu
    mpkg, mname = a.mesh.split(':')
    alts = [] if a.alt.lower() == 'none' else [tuple(x.split(':')) for x in a.alt.split(',')]
    for apkg, aname in alts: w.load(os.path.join(a.system, apkg), aname)
    p, ex, mesh = w.load(os.path.join(a.system, mpkg), mname)
    nverts = e.r32(mesh + 0xf8)                                # FrameVerts
    print(f'{mname}: {nverts} frame vertices; objects loaded: {", ".join(w.objects)}; static initialisers run/skipped: {w.static_init}')
    # level and actor
    level = e.alloc(0x400)
    def far_move(e_, ecx, a_):                    # ULevel vtable +0x9c: FarMoveActor(Actor, DestLocation, Test, NoCheck)
        e_.write(a_[0] + A_LOCATION, struct.pack('<3I', a_[1], a_[2], a_[3])); w.log.append(f'FarMoveActor({a_[0]:#x})'); return 1
    e.w32(level, e.make_vtable([(lambda e_, ecx, a_: 0, 0)] * 39 + [(far_move, 24)] + [(lambda e_, ecx, a_: 0, 0)] * 24))
    e.write(level + 0xdc, struct.pack('<d', 1.0)); e.write(level + 0xf8, struct.pack('<d', 1.0))
    actor = e.alloc(0x1000)
    e.w32(actor + A_NAME, w.name('TestActor')); e.w32(actor + A_XLEVEL, level)
    if a.player:                                 # a player pawn: animation comes from the group states (C3DPlayAnim ...)
        pc = e.alloc(0x600); e.w32(pc, w.vt_class); e.w32(pc + 0x28, e.sym('?PrivateStaticClass@ACTVE_PlayerPawn@@0VUClass@@A'))
        e.w32(actor + A_CLASS, pc)
    elif a.pawn:                                 # an NPC pawn: C3DGetActorAnimState raises UpdateHeadAnimation (FUN_10326b70)
        pc = e.alloc(0x600); e.w32(pc, w.vt_class); e.w32(pc + 0x28, e.sym('?PrivateStaticClass@APawn@@0VUClass@@A')); e.w32(actor + A_CLASS, pc)
        lic = e.alloc(0x600); e.w32(lic, w.vt_class); e.w32(lic + 0x28, e.sym('?PrivateStaticClass@ALevelInfo@@0VUClass@@A'))
        li = e.alloc(0x1000); e.w32(li + A_CLASS, lic); arr = e.alloc(16); e.w32(arr, li); e.w32(level + 0x2c, arr)   # Level->Actors(0)
    else: e.w32(actor + A_CLASS, w.any_class)
    e.w32(actor + A_MESH, mesh); e.w32(actor + A_ANIMSEQ, w.name(a.init_anim or a.anim))
    e.write(actor + A_ANIMFRAME, struct.pack('<f', a.frame))
    e.write(actor + A_ANIMRATE54, struct.pack('<f', 1.0)); e.write(actor + A_ANIMRATE58, struct.pack('<f', 1.0))
    e.write(actor + A_DRAWSCALE, struct.pack('<4f', a.drawscale, 1.0, 1.0, 1.0))
    if a.prepivot: e.write(actor + A_PREPIVOT, struct.pack('<3f', *map(float, a.prepivot.split(','))))
    if a.target_actor:
        tl, tr = a.target_actor.split(':'); w.target = e.alloc(0x1000)
        e.w32(w.target + A_NAME, w.name('Target')); e.w32(w.target + A_XLEVEL, level); e.w32(w.target + A_CLASS, w.any_class)
        e.write(w.target + A_LOCATION, struct.pack('<3f', *map(float, tl.split(',')))); e.write(w.target + A_ROTATION, struct.pack('<3i', *map(int, tr.split(','))))
    if a.location: e.write(actor + A_LOCATION, struct.pack('<3f', *map(float, a.location.split(','))))
    if a.rotation: e.write(actor + A_ROTATION, struct.pack('<3i', *map(int, a.rotation.split(','))))
    actor2 = None
    if a.attach:
        apkg2, amesh2, w.att_objpt, w.att_thispt = a.attach.split(':')
        _, _, mesh2 = w.load(os.path.join(a.system, apkg2), amesh2)
        actor2 = e.alloc(0x1000); e.w32(actor2 + A_NAME, w.name('Attached')); e.w32(actor2 + A_XLEVEL, level)
        e.w32(actor2 + A_CLASS, w.any_class); e.w32(actor2 + A_MESH, mesh2); e.w32(actor2 + A_ANIMSEQ, w.name('None'))
        e.write(actor2 + A_ANIMRATE54, struct.pack('<f', 1.0)); e.write(actor2 + A_ANIMRATE58, struct.pack('<f', 1.0))
        e.write(actor2 + A_DRAWSCALE, struct.pack('<4f', 1.0, 1.0, 1.0, 1.0))
        e.write(actor2 + A_LOCATION, struct.pack('<3f', 1000.0, 2000.0, 3000.0))
    if a.watch:                                              # log the instructions that read given bytes (hex patterns, comma-separated)
        from unicorn import UC_HOOK_MEM_READ
        from unicorn.x86_const import UC_X86_REG_EIP
        heap = e.read(0x30000000, e._heap_top - 0x30000000); readers = []
        for patx in a.watch.split(','):
            pat = bytes.fromhex(patx); k = heap.find(pat)
            while k >= 0:
                at = 0x30000000 + k
                e.uc.hook_add(UC_HOOK_MEM_READ, lambda uc, acc, addr, size, val, u: readers.append((uc.reg_read(UC_X86_REG_EIP), u, size)),
                              user_data=f'{patx}@{at:#x}', begin=at, end=at + len(pat) - 1)
                print(f'watching {patx} at {at:#x}'); k = heap.find(pat, k + 1)
        w.watch = (0, readers)
    import collections
    e.history = collections.deque(maxlen=400)
    # Script events: the engine looks the function up (UObject::FindFunctionChecked) and calls the actor's ProcessEvent
    # (vtable +0x10). The event name globals (ENGINE_*) are never registered here, so events are only counted, not named.
    w.events = 0; w.pending = []
    e.hook_addr(e.sym('?FindFunctionChecked@UObject@@QAEPAVUFunction@@VFName@@H@Z'), lambda e_, ecx, a_: 0x7E57F00D, pops=8)
    def process_event(e_, ecx, a_):
        from unicorn.x86_const import UC_X86_REG_ESP
        w.events += 1
        if not a.in_event: return 0
        if not getattr(w, 'consts', False): w.install_constants(); w.consts = True
        addr, frame, result, finish = w.call_native(ecx, a.in_event, prepare_only=True); w.pending.append(finish)
        sp = e_.uc.reg_read(UC_X86_REG_ESP); ret = e_.r32(sp)      # ProcessEvent(fn, parms, result) pops 12; exec(frame, result) pops 8
        e_.w32(sp + 4, ret); e_.w32(sp + 8, frame); e_.w32(sp + 12, result); e_.uc.reg_write(UC_X86_REG_ESP, sp + 4)
        return TailCall(addr, ecx=ecx)
    e.w32(actor, e.make_vtable([None] * 4 + [(process_event, 12)] + [None] * 27))
    try:
        e.call(e.sym('?C3DReinitialiseIfNecessary@@YAXPAVAActor@@@Z'), args=[actor])
        if actor2: e.call(e.sym('?C3DReinitialiseIfNecessary@@YAXPAVAActor@@@Z'), args=[actor2])
        for act in (actor, actor2):                   # UC3DMESHSTATE +0x1d0: its ActorOwner (C3DGetAttachmentsState requires it)
            if act and e.r32(act + A_MESHSTATE): e.w32(e.r32(act + A_MESHSTATE) + 0x1d0, act)
        print('C3DReinitialiseIfNecessary: done; mesh state at', hex(e.r32(actor + A_MESHSTATE)))
        if a.init_anim: e.w32(actor + A_ANIMSEQ, w.name(a.anim))      # the animation changes after the state exists, as in a running game
        if a.native:
            w.install_constants()
            for spec in a.native:
                w.call_native(actor, spec); print('native', spec, '->', w.log[-1])
            # time must advance for the animation state to update once more before GetFrame
            e.write(level + 0xdc, struct.pack('<d', 1.0 + a.dt)); e.write(level + 0xf8, struct.pack('<d', 1.0 + a.dt))
        if a.watch_group:
            from unicorn import UC_HOOK_MEM_READ
            from unicorn.x86_const import UC_X86_REG_EIP
            g_, off_, len_ = a.watch_group.split(':'); st = e.r32(actor + A_MESHSTATE); at = e.r32(st + 0x160) + 0x78 * int(g_) + int(off_, 16)
            w.group_reads = []
            e.uc.hook_add(UC_HOOK_MEM_READ, lambda uc, acc, addr, size, val, u: w.group_reads.append((uc.reg_read(UC_X86_REG_EIP), addr - at + int(off_, 16))),
                          begin=at, end=at + int(len_, 16) - 1)
            print(f'watching group {g_} record bytes {off_}+{len_}: now', e.read(at, int(len_, 16)).hex())
        if a.dump_groups:
            st = e.r32(actor + A_MESHSTATE); n = e.r32(st + 0x154); arr = e.r32(st + 0x160)
            for g in range(n):
                rec = e.read(arr + 0x78 * g, 0x78); ints = struct.unpack('<30i', rec); fl = struct.unpack('<30f', rec)
                print(f'  group {g}: anim {ints[4]} src {ints[5]:#x} f18 {fl[6]:.3f} mode {ints[7]} kind {ints[8]} '
                      f'w {fl[9]:.3f} {fl[10]:.3f} {fl[11]:.3f} t {fl[12]:.3f} {fl[13]:.3f} {fl[14]:.3f} {fl[15]:.3f} rest {[hex(x) for x in ints[16:24]]}')
        if a.tick:                               # AActor::Tick's group update: FUN_10495b70(group, DeltaSeconds) on state+0x28, groups 1..n-1
            st = e.r32(actor + A_MESHSTATE)
            for _ in range(a.ticks):
                for g in range(1, e.r32(st + 0x154)):
                    e.call(0x10495b70, this=st + 0x28, args=[g, struct.unpack('<I', struct.pack('<f', a.tick))[0]])
                if a.tick_update: w.call_native(actor, 'C3DUpdateAnimationState:o=self')
        for spec in (a.late_native or []):
            if not a.native: w.install_constants()
            w.call_native(actor, spec); print('native (after the time step)', spec, '->', w.log[-1])
        if a.dump_groups and (a.late_native or a.tick):
            st = e.r32(actor + A_MESHSTATE); n = e.r32(st + 0x154); arr = e.r32(st + 0x160)
            for g in range(n):
                rec = e.read(arr + 0x78 * g, 0x78); ints = struct.unpack('<30i', rec); fl = struct.unpack('<30f', rec)
                print(f'  after: group {g}: anim {ints[4]} mode {ints[7]} kind {ints[8]} w {fl[9]:.3f} {fl[10]:.3f} {fl[11]:.3f} t {fl[12]:.3f} {fl[13]:.3f} {fl[14]:.3f} {fl[15]:.3f}')
        # the renderer updates the animation state (once per level time) before it asks for the frame
        e.call(e.sym('?C3DGetActorAnimState@AActor@@QAEXXZ'), this=actor)
        calls = []
        def transform(e_, ecx, a):                               # FUN_104accb0: C3DTRMATRIX point transform (out, point, matrix)
            out, pt, m = a[0], a[1], a[2]
            M = struct.unpack('<12f', e_.read(m, 48)); flags = e_.read(m + 48, 1)[0]; P = struct.unpack('<3f', e_.read(pt, 12))
            if flags & 7 == 7: R = P
            elif flags & 6 == 6: R = (P[0] + M[9], P[1] + M[10], P[2] + M[11])
            else: R = (P[0] * M[0] + P[1] * M[3] + P[2] * M[6] + M[9], P[0] * M[1] + P[1] * M[4] + P[2] * M[7] + M[10],
                       P[0] * M[2] + P[1] * M[5] + P[2] * M[8] + M[11])
            e_.write(out, struct.pack('<3f', *R)); calls.append((m, M, flags, P, R, e_.caller())); return out
        if a.trace: e.hook_addr(0x104accb0, transform)
        verts = e.alloc(12 * max(nverts, 1)); lod = e.alloc(4); e.w32(lod, nverts)
        coords = struct.unpack('<12I', struct.pack('<12f', 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1))
        e.call(e.sym('?GetFrame@ULodMesh@@QAEXPAVFVector@@HVFCoords@@PAVAActor@@AAH@Z'), this=mesh,
               args=[verts, 12, *coords, actor, lod])
        for spec in (a.query or []):
            if not (a.native or a.late_native): w.install_constants()
            w.call_native(actor, spec); print('query', spec, '->', w.log[-1]); w.query_outs.append(w.outs[-1])
        if actor2:
            if not (a.native or a.late_native or a.query): w.install_constants()
            st = e.r32(actor + A_MESHSTATE)
            w.call_native(actor2, f'C3DAttach:o={actor:#x},n={w.att_objpt},n={w.att_thispt}'); print('attach ->', w.log[-1])
            n_att = e.r32(st + 0x174); arr = e.r32(st + 0x180)
            print(f'  holder state: {n_att} attachment record(s); record 0: {[hex(x) for x in struct.unpack("<20I", e.read(arr, 0x50))]}')
            from unicorn import UC_HOOK_MEM_READ
            from unicorn.x86_const import UC_X86_REG_EIP
            readers = []; phase = ['']
            e.uc.hook_add(UC_HOOK_MEM_READ, lambda uc, acc, addr, size, val, u: readers.append((phase[0], uc.reg_read(UC_X86_REG_EIP), addr - st)),
                          begin=st + 0x174, end=st + 0x183)
            e.write(level + 0xdc, struct.pack('<d', 2.0)); e.write(level + 0xf8, struct.pack('<d', 2.0))
            loc0 = struct.unpack('<3f', e.read(actor2 + A_LOCATION, 12)), struct.unpack('<3i', e.read(actor2 + A_ROTATION, 12))
            phase[0] = 'holder C3DGetActorAnimState'; e.call(e.sym('?C3DGetActorAnimState@AActor@@QAEXXZ'), this=actor)
            phase[0] = 'attached C3DGetActorAnimState'; e.call(e.sym('?C3DGetActorAnimState@AActor@@QAEXXZ'), this=actor2)
            n2 = e.r32(mesh2 + 0xf8); verts2 = e.alloc(12 * max(n2, 1)); lod2 = e.alloc(4); e.w32(lod2, n2)
            phase[0] = 'attached GetFrame'
            e.call(e.sym('?GetFrame@ULodMesh@@QAEXPAVFVector@@HVFCoords@@PAVAActor@@AAH@Z'), this=mesh2, args=[verts2, 12, *coords, actor2, lod2])
            import collections
            print('  readers of the holder attachment list:', collections.Counter((p_, hex(x)) for p_, x, _ in readers).most_common(12))
            print('  attached actor Location/Rotation before', loc0, 'after',
                  struct.unpack('<3f', e.read(actor2 + A_LOCATION, 12)), struct.unpack('<3i', e.read(actor2 + A_ROTATION, 12)))
            w.attached_after = (struct.unpack('<3f', e.read(actor2 + A_LOCATION, 12)), struct.unpack('<3i', e.read(actor2 + A_ROTATION, 12)))
            w.attached_verts = [struct.unpack('<3f', e.read(verts2 + 12 * i, 12)) for i in range(n2)]
            print(f'  attached GetFrame: {n2} vertices, extent', [round(min(v[k] for v in w.attached_verts), 2) for k in range(3)],
                  [round(max(v[k] for v in w.attached_verts), 2) for k in range(3)])
    except EmuError as err:
        print('stopped:', err); print('\n'.join(w.log[-8:]))
        if e.history:
            hist = [x for x in e.history]
            last = [x for x in hist if any(m.base <= x < m.base + m.size for m in e.modules)][-6:]
            print('    last instructions in modules:', ' '.join(hex(x) for x in last))
        bt = e.backtrace()
        print('    at', hex(bt[0]))
        for addr in bt[1:]: print('    called', e.call_target(addr), 'from', hex(addr - 5))
        if getattr(e, 'last_printf', None): print('last formatted message:', e.last_printf)
        return 1
    n = e.r32(lod)
    if a.dump_ik:
        st = e.r32(actor + A_MESHSTATE); cnt = e.r32(st + 0x164); arr = e.r32(st + 0x170)
        for k in range(cnt):
            rec = e.read(arr + 0x5c * k, 0x5c); ii = struct.unpack('<23i', rec); ff = struct.unpack('<23f', rec)
            print(f'  IK chain {k}: idx {ii[3]} active {ii[4]} basepose {ii[5]} type {ii[6]} matrix {[round(x, 3) for x in ff[7:19]]} flags {ii[19]:#x} '
                  f'target {[round(x, 3) for x in ff[16:19]]} +0x4c {ii[19]:#x} blend@0x50 {ff[20]:.3f} root {ii[21]:#x} end {ii[22]:#x}')
    for fin in w.pending: fin(); print('native inside the script event ->', w.log[-1])
    print('script events raised:', w.events)
    if a.watch_group:
        import collections
        print('readers of the watched group bytes (eip, record offset): count', [((hex(x), hex(o)), n_) for (x, o), n_ in collections.Counter(w.group_reads).most_common(16)])
    if a.watch and getattr(w, 'watch', None):
        import collections
        print('reads of the watched bytes (eip, offset, size):', collections.Counter(w.watch[1]).most_common(12))
    if a.trace:
        import collections
        print(f'point transform calls during GetFrame: {len(calls)}; distinct matrices {len(set(c[0] for c in calls))}; '
              f'call sites {collections.Counter(hex(c[5]) for c in calls).most_common(6)}')
        w.calls = calls
        import json
        json.dump([{'m': c[0], 'M': c[1], 'flags': c[2], 'in': c[3], 'out': c[4], 'site': c[5]} for c in calls],
                  open(a.trace_out, 'w'))
        print('wrote', a.trace_out)
    out = [struct.unpack('<3f', e.read(verts + 12 * i, 12)) for i in range(nverts)]
    print(f'GetFrame: {n} vertices written (LOD request)')
    import numpy as np, c3d, c3d_skin
    m = c3d.decode(p, ex)
    G = np.array(out)
    if a.dump:
        import json
        json.dump({'verts': out, 'queries': a.query or [], 'outs': w.query_outs,
                   'attached_verts': getattr(w, 'attached_verts', None), 'attached_actor': getattr(w, 'attached_after', None)}, open(a.dump, 'w'))
        print('wrote', a.dump)
    if a.obj:
        with open(a.obj, 'w') as o:
            for x, y, z in G: o.write(f'v {x:.4f} {z:.4f} {-y:.4f}\n')
            for fc in m.faces: o.write('f ' + ' '.join(str(m.wedges[k][0] + 1) for k in fc[:3]) + '\n')
        print('wrote', a.obj)
    pts = c3d_skin.bind_pose(m.c3d)
    if len(pts) < nverts:
        print(f'{len(pts)} of {nverts} vertices have skin weights: no skeletal comparison (vertex-animated mesh)'); return 0
    W = np.array([sum(q * wt for q, wt, _ in pts[v]) for v in range(nverts)])
    G = np.array(out)
    Wu = np.stack([-W[:, 2], -W[:, 0], W[:, 1]], axis=1)       # C3D -> Unreal axes, as FUN_1032b5a0 does
    d = np.linalg.norm(G - Wu, axis=1)
    print(f'original extent {np.round(G.min(0), 1)} .. {np.round(G.max(0), 1)}')
    print(f'|original - bind-pose skin| median {np.median(d):.4f}, max {d.max():.3f}')
    names = [x['name'].lower() for x in m.c3d['animinfo']]; source = None; idx = None
    if a.anim.lower() in names: idx = names.index(a.anim.lower())
    else:                                                        # borrowed from an alternate mesh (e.g. shared.Male), in order
        for apkg, aname in alts:
            ap_ = uepkg.Package(os.path.join(a.system, apkg)); aex = next(x for x in c3d.meshes(ap_) if x['name'] == aname)
            cand = c3d.decode(ap_, aex).c3d; anames = [x['name'].lower() for x in cand['animinfo']]
            if a.anim.lower() in anames: source, idx = cand, anames.index(a.anim.lower()); break
    if idx is not None:
        info = (source or m.c3d)['animinfo'][idx]; duration = struct.unpack('<f', bytes.fromhex(info['f1']))[0]
        pts = c3d_skin.posed(m.c3d, idx, anim_source=source, time=a.frame * duration)
        P = np.array([sum(q * wt for q, wt, _ in pts[v]) for v in range(nverts)])
        Pu = np.stack([-P[:, 2], -P[:, 0], P[:, 1]], axis=1)
        pp = tuple(map(float, a.prepivot.split(','))) if a.prepivot else (0, 0, 0)
        if a.location or a.rotation or a.prepivot or a.drawscale != 1.0:      # GetFrame's output is in the world: apply the actor's frame
            Pu = c3d_skin.mesh_to_world(P, tuple(map(float, a.location.split(','))) if a.location else (0, 0, 0),
                                        tuple(map(int, a.rotation.split(','))) if a.rotation else (0, 0, 0), a.drawscale, pp)
        # the remaining global transform (GetFrame's frame and mesh scale): best rigid fit with scale, then residual
        A0, B0 = Pu - Pu.mean(0), G - G.mean(0)
        U, S, Vt = np.linalg.svd(B0.T @ A0); D = np.eye(3); D[2, 2] = np.sign(np.linalg.det(U @ Vt)); R = U @ D @ Vt
        s = (S * np.diag(D)).sum() / (A0 ** 2).sum()
        r = np.linalg.norm((s * (R @ A0.T)).T + G.mean(0) - G, axis=1)
        dd = np.linalg.norm(G - Pu, axis=1)
        worlds = c3d_skin.bone_worlds(m.c3d, idx, anim_source=source, time=a.frame * duration)
        loc = tuple(map(float, a.location.split(','))) if a.location else (0, 0, 0)
        rot = tuple(map(int, a.rotation.split(','))) if a.rotation else (0, 0, 0)
        if a.attach:                                         # C3DGetAttachmentsState against c3d_skin.attach_placement
            apkg2, amesh2 = a.attach.split(':')[:2]
            p2 = uepkg.Package(os.path.join(a.system, apkg2)); m2 = c3d.decode(p2, next(x for x in c3d.meshes(p2) if x['name'] == amesh2)).c3d
            V2 = c3d_skin.vertex_frame(m2, 0, 0) if m2['meshanims'] else c3d_skin.blend(c3d_skin.skin(m2, c3d_skin.bone_worlds(m2)))
            L2, R2 = c3d_skin.attach_placement(m.c3d, worlds, P, w.att_objpt, m2, w.att_thispt, loc, rot, V2, a.drawscale, pp)
            oL, oR = w.attached_after
            print(f'  attached actor: original {tuple(round(x, 4) for x in oL)} {oR}; offline {tuple(np.round(L2, 4))} {R2}; '
                  f'position diff {np.abs(np.array(oL) - L2).max():.4f}, rotator diff {max(abs((x - y + 32768) % 65536 - 32768) for x, y in zip(oR, R2))}')
            W2 = (c3d_skin.rotator_matrix(*oR) @ c3d_skin.to_unreal(V2).T).T + np.array(oL)
            print(f'  attached mesh vertices (its first vertex key, or rig pose) at that place: max diff {np.abs(W2 - np.array(w.attached_verts)).max():.5f}')
        if a.query:                                          # the query natives against c3d_skin.query
            for spec, vals in zip(a.query, w.query_outs):
                nat, qname = spec.split(':')[0], spec.split('n=')[1].split(',')[0]
                try: pos, rq = c3d_skin.query(m.c3d, nat, qname, worlds, P, loc, rot, a.drawscale, pp)
                except (ValueError, StopIteration): print(f'  {nat} {qname}: no offline answer'); continue
                dp = np.abs(np.array(vals[0]) - pos).max(); dr = max(abs((x - y + 32768) % 65536 - 32768) for x, y in zip(vals[1], rq))
                print(f'  {nat} {qname}: original {tuple(round(x, 3) for x in vals[0])} {tuple(vals[1])}; offline position diff {dp:.4f}, rotator diff {dr}')
        print(f"|original - offline '{a.anim}' frame {a.frame} (t={a.frame * duration:.3f}s) skin|: direct median {np.median(dd):.4f} max {dd.max():.4f}; "
              f"after a similarity fit median {np.median(r):.5f} max {r.max():.5f} (scale {s:.4f}, rotation {np.round(R, 3).tolist()})")

    return 0


if __name__ == '__main__':
    sys.exit(main())
