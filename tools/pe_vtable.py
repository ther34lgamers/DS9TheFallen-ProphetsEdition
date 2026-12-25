#!/usr/bin/env python3
"""Print an exported C++ vtable of a 32-bit PE module, slot by slot, with the exported name of each target.

  pe_vtable.py <module.dll> <ClassName> [count]      e.g. pe_vtable.py Core.dll FArchive 40

Reads the `??_7<ClassName>@@6B@` export (MSVC's vftable symbol). Slots whose target is not exported print the address only;
an import thunk or jump stub is followed one `jmp` so that thunked exports still resolve. Stops early at the first value that
does not point into an executable section.
"""
import struct, sys


def load(path):
    d = open(path, "rb").read(); pe = struct.unpack_from("<I", d, 0x3C)[0]
    nsec = struct.unpack_from("<H", d, pe + 6)[0]; opt = pe + 24; base = struct.unpack_from("<I", d, opt + 28)[0]
    so = opt + struct.unpack_from("<H", d, pe + 20)[0]; secs = []
    for i in range(nsec):
        n, vs, va, rs, ro, _, _, _, _, ch = struct.unpack_from("<8sIIIIIIHHI", d, so + 40 * i)
        secs.append((n.strip(b"\0").decode(), va, ro, rs, vs, ch))
    def off(rva):
        for n, va, ro, rs, vs, ch in secs:
            if va <= rva < va + max(rs, vs): return ro + rva - va
        return None
    def is_code(rva): return any(va <= rva < va + max(rs, vs) and ch & 0x20000000 for n, va, ro, rs, vs, ch in secs)
    exp = struct.unpack_from("<I", d, opt + 96)[0]; e = off(exp)
    nfun, nname, afun, aname, aord = struct.unpack_from("<IIIII", d, e + 20)
    names = {}; by_name = {}
    for i in range(nname):
        nm = off(struct.unpack_from("<I", d, off(aname) + 4 * i)[0]); name = d[nm:d.index(b"\0", nm)].decode("latin-1")
        o = struct.unpack_from("<H", d, off(aord) + 2 * i)[0]; rva = struct.unpack_from("<I", d, off(afun) + 4 * o)[0]
        names.setdefault(rva, name); by_name[name] = rva
    return d, base, off, is_code, names, by_name


def main():
    path, cls = sys.argv[1], sys.argv[2]; count = int(sys.argv[3]) if len(sys.argv) > 3 else 64
    d, base, off, is_code, names, by_name = load(path)
    sym = f"??_7{cls}@@6B@"
    if sym not in by_name: sys.exit(f"no {sym} in {path}")
    vt = off(by_name[sym])
    for i in range(count):
        tgt = struct.unpack_from("<I", d, vt + 4 * i)[0] - base
        if not is_code(tgt): break
        name = names.get(tgt)
        if name is None:
            o = off(tgt)
            if o is not None and d[o] == 0xE9:                     # jmp rel32 (incremental-link stub)
                t2 = tgt + 5 + struct.unpack_from("<i", d, o + 1)[0]; name = names.get(t2)
        print(f"+{4 * i:#05x}  {base + tgt:#010x}  {name or '-'}")


if __name__ == "__main__":
    main()
