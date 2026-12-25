#!/usr/bin/env python3
"""Digest of every C3D block of a game package as the Python decoder (c3d.py) reads it, in the form the C++ reader of
src/native/DS9Native prints (`ucc Engine.DS9C3DCheck <Package>`): the two readers must agree on every mesh.

  c3d_digest.py <game package> ...      one line per mesh: C3D <name> <bytes> <digest> <records> ok

Digest: FNV-1a (64 bit) over scalars, strings with their 2-byte length, and array counts, in schema order.
"""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg, c3d

MASK = (1 << 64) - 1


class Digest:
    def __init__(self, schema): self.s = schema; self.h = 0xcbf29ce484222325; self.records = 0
    def mix(self, b):
        h = self.h
        for x in b: h = ((h ^ x) * 0x100000001b3) & MASK
        self.h = h
    def record(self, tree, typ):
        self.records += 1
        for f, v in zip(self.s[typ], tree.values()):
            k = f[0]
            if k == 'scalar': self.mix(bytes.fromhex(v))
            elif k == 'string': b = v.encode('latin-1'); self.mix(struct.pack('<H', len(b)) + b)
            elif k == 'struct': self.record(v, f[1])
            else:
                self.mix(struct.pack('<i', len(v)))
                if f[1] in c3d.BUILTIN: self.mix(b''.join(bytes.fromhex(x) for x in v))
                else:
                    for e in v: self.record(e, f[1])


def main():
    schema = c3d.load_schema()
    for path in sys.argv[1:]:
        p = uepkg.Package(path)
        for x in c3d.meshes(p):
            m = c3d.decode(p, x, schema)
            if not m.c3d: continue
            d = Digest(schema); d.record(m.c3d, 'C3DMESH')
            print(f"C3D {m.name} {m.c3d_span[1] - m.c3d_span[0]} {d.h:016x} {d.records} ok")


if __name__ == '__main__':
    main()
