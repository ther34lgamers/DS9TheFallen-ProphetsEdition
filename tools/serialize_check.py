#!/usr/bin/env python3
"""Run The Fallen's own Serialize routines (in the emulator, tools/ue_emu.py) over package exports and check that each export is
consumed exactly to its recorded size. This is the ground truth for the format work: a decoder written from it can be checked
against the same exports.

  tools/serialize_check.py <system dir> <package>... [--class LodMesh] [--only NAME] [--trace OUT.tsv] [--limit N]

Classes: any stored class U<Name> with its own Serialize in Engine.dll (default: Mesh, LodMesh, C3DMESHSTATE, C3DFLIC,
FliTexture; --class all for every one). The object is built with its default constructor if exported (else zeroed), then
Serialize runs on it. UObject::Serialize is intercepted and done here: it reads the tagged property list, which needs the
package's name table. For each export prints OK or the error, and the bytes consumed against the recorded size.

--trace writes every archive read as a row: export, file position, offset in the export, size, kind, caller, tag stack.
"""
import argparse, os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__))); sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'tools'))   # the shared tools/ (both layouts)
import uepkg
from ue_emu import Emu, EmuError, FakeArchive

DEFAULT_CLASSES = ['Mesh', 'LodMesh', 'C3DMESHSTATE', 'C3DFLIC', 'FliTexture']


def entry_points(emu, cname):
    """(constructor or None, Serialize) for an Engine class stored as U<cname>, or None if it has no Serialize of its own."""
    eng = emu.module('engine.dll').exports
    ser = eng.get(f'?Serialize@U{cname}@@UAEXAAVFArchive@@@Z')
    if ser is None: return None                                # Core's classes (Class, Package, ...) need a real linker
    try: ctor = emu.sym(f'??0U{cname}@@QAE@XZ')
    except KeyError: ctor = None                               # e.g. ULevel: serialized into a zeroed object
    return ctor, ser


RF_HasStack = 0x02000000

# Object-reference properties that a native Serialize dereferences, by (class, property): the field offset in the C++ object
# (from the decompiled Serialize). The checker stores a pointer to a zeroed placeholder object there when the property is set.
# UFliTexture::Serialize (0x10303819) reads the FLIC frames into *(this+0xe0)+0x28, the native part of the Flic object.
OBJECT_FIELDS = {('FliTexture', 'Flic'): 0xE0}
PLACEHOLDER_SIZE = 0x400


def skip_tagged(ar, names, flags=0):
    """UObject::Serialize when loading a plain object (Core.dll 0x101017b7, same as stock UE1): with RF_HasStack a state frame
    (Node and StateNode object references, 8-byte ProbeMask, 4-byte LatentAction, and the code offset as a compact index when
    Node is set), then the tagged property list up to `None` (format as tools/uepkg_defaults.py)."""
    props = []
    if flags & RF_HasStack:
        node = ar._ci(); ar._ci(); ar.pos += 12
        if node: ar._ci()
    while True:
        ni = ar._ci(); name = names[ni]
        if name == 'None': return props
        info = ar.data[ar.pos]; ar.pos += 1
        typ = info & 0x0F; code = (info >> 4) & 7; arr = info & 0x80
        if typ == 10: ar._ci()                                       # struct name
        size = {0: 1, 1: 2, 2: 4, 3: 12, 4: 16}.get(code)
        if size is None:
            n = {5: 1, 6: 2, 7: 4}[code]; size = int.from_bytes(ar.data[ar.pos:ar.pos + n], 'little'); ar.pos += n
        if arr and typ != 3:
            b = ar.data[ar.pos]; ar.pos += 1
            if b & 0xC0 == 0x80: ar.pos += 1
            elif b & 0xC0 == 0xC0: ar.pos += 3
        if typ == 3: size = 0
        props.append((name, typ, ar.data[ar.pos:ar.pos + size])); ar.pos += size


class Runner:
    """The game's Core.dll and Engine.dll in the emulator, ready to run the original Serialize of single exports.

        run = Runner(system_dir)
        status, used, trace = run.export(package, export)      # status 'OK', 'SIZE', 'SKIP' or 'ERROR <message>'
    """
    def __init__(self, system):
        self.emu = emu = Emu([os.path.join(system, 'Core.dll'), os.path.join(system, 'Engine.dll')])
        self.state = state = {}
        def uobject_serialize(e, ecx, args):
            state['props'] = skip_tagged(state['ar'], state['names'], state['flags'])
            for name, typ, raw in state['props']:
                off = OBJECT_FIELDS.get((state['cls'], name))
                if off is not None and typ == 5 and any(raw):
                    e.w32(ecx + off, e.alloc(PLACEHOLDER_SIZE))
            return 0
        emu.hook_addr(emu.sym('?Serialize@UObject@@UAEXAAVFArchive@@@Z'), uobject_serialize, pops=4)
        self.ar = FakeArchive(emu, b'')                            # one archive for the whole run, allocated before any heap mark
        self.eps = {}

    def handles(self, cname):
        if cname not in self.eps: self.eps[cname] = entry_points(self.emu, cname)
        return self.eps[cname] is not None

    def export(self, p, ex, keep=False, names=None):
        """keep=True: leave the deserialized object in emulator memory (no heap reset) and return (status, used, trace, obj).
        names: a function mapping a package name index to the FName index to store (default: the package index itself)."""
        emu, ar = self.emu, self.ar
        cname = p.class_name_of(ex['cls'])
        if ex['size'] == 0 or not self.handles(cname): return 'SKIP', 0, []
        ctor, ser = self.eps[cname]
        mark = emu.heap_mark()
        ar.reset(p.data, ex['offset'], version=p.version, names=p.names); ar.name_map = names
        self.state.update(ar=ar, names=p.names, flags=ex['flags'], cls=cname)
        obj = emu.alloc(0x2000)
        try:
            if ctor: emu.call(ctor, this=obj)
            emu.call(ser, this=obj, args=[ar.addr])
            used = ar.pos - ex['offset']; status = 'OK' if used == ex['size'] else 'SIZE'
        except EmuError as err:
            used = ar.pos - ex['offset']; status = f'ERROR {err}'
        trace = ar.trace
        if keep: return status, used, trace, obj
        emu.reset_heap(mark)
        return status, used, trace


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('system'); ap.add_argument('packages', nargs='+')
    ap.add_argument('--class', dest='cls', action='append'); ap.add_argument('--only'); ap.add_argument('--trace')
    ap.add_argument('--limit', type=int, default=0); ap.add_argument('--quiet', action='store_true')
    a = ap.parse_args()
    run = Runner(a.system)
    want = set(a.cls or DEFAULT_CLASSES); every = 'all' in want
    tr = open(a.trace, 'w') if a.trace else None
    if tr: tr.write('export\tpos\toffset\tsize\tkind\tcaller\ttags\n')
    ok = bad = 0
    for pkg in a.packages:
        p = uepkg.Package(pkg)
        for ex in p.exports:
            cname = p.class_name_of(ex['cls'])
            if (not every and cname not in want) or (a.only and ex['name'] != a.only): continue
            status, used, trace = run.export(p, ex)
            if status == 'SKIP': continue
            label = f"{os.path.basename(pkg)}:{cname}:{ex['name']}"
            if status == 'OK': ok += 1
            else: bad += 1
            if not a.quiet or status != 'OK':
                print(f"{status:5} {label}  {used}/{ex['size']}" if not status.startswith('ERROR') else f"{label}  {used}/{ex['size']}  {status}")
            if tr:
                for pos, n, kind, caller, tags in trace:
                    tr.write(f"{label}\t{pos}\t{pos - ex['offset']}\t{n}\t{kind}\t{caller:#x}\t{'/'.join(tags)}\n")
            if a.limit and ok + bad >= a.limit: break
        if a.limit and ok + bad >= a.limit: break
    print(f'{ok} ok, {bad} not ok')
    return 0 if bad == 0 else 1


if __name__ == '__main__':
    sys.exit(main())
