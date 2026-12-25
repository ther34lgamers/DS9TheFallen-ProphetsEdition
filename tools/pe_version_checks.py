#!/usr/bin/env python3
"""Find archive-version comparisons in a 32-bit UE1 PE module: the places where Serialize code branches on the package file version.

In UE1 builds of this era FArchive::Ver() is inline (`ArVer` is the int at offset 4 of the archive), so a version check compiles to
    cmp dword ptr [reg+4], N                      or      mov r, [reg+4] ... cmp r, N
Each hit is attributed to the nearest preceding exported symbol (the containing function, or one shortly before it when the
function is not exported), which is enough to list which classes' serialization changed at which version.

  pe_version_checks.py <module.dll> <lo> <hi>        e.g. pe_version_checks.py Engine.dll 69 73

The printed number is the immediate operand; whether the test is ">= N" or "> N" depends on the jump that follows, so read the
site before naming the version. False positives are possible (any struct with an int at offset 4 compared with a small constant); confirm each site in a
disassembler before relying on it. Needs `capstone`.
"""
import bisect, struct, sys
import capstone


def load(path):
    d = open(path, "rb").read(); pe = struct.unpack_from("<I", d, 0x3C)[0]
    nsec = struct.unpack_from("<H", d, pe + 6)[0]; opt = pe + 24; base = struct.unpack_from("<I", d, opt + 28)[0]
    so = opt + struct.unpack_from("<H", d, pe + 20)[0]; secs = []
    for i in range(nsec):
        n, vs, va, rs, ro = struct.unpack_from("<8sIIII", d, so + 40 * i); secs.append((n.strip(b"\0").decode(), va, ro, rs, vs))
    def off(rva):
        for n, va, ro, rs, vs in secs:
            if va <= rva < va + max(rs, vs): return ro + rva - va
        raise ValueError(hex(rva))
    exp_rva = struct.unpack_from("<I", d, opt + 96)[0]; syms = []
    if exp_rva:
        e = off(exp_rva); nfun, nname, afun, aname, aord = struct.unpack_from("<IIIII", d, e + 20)
        for i in range(nname):
            nm = off(struct.unpack_from("<I", d, off(aname) + 4 * i)[0]); name = d[nm:d.index(b"\0", nm)].decode("latin-1")
            o = struct.unpack_from("<H", d, off(aord) + 2 * i)[0]; syms.append((struct.unpack_from("<I", d, off(afun) + 4 * o)[0], name))
    syms.sort()
    return d, base, secs, syms


def main():
    path, lo, hi = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
    d, base, secs, syms = load(path)
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32)
    keys = [s[0] for s in syms]; hits = []
    for n, va, ro, rs, vs in secs:
        if n != ".text": continue
        text = d[ro:ro + rs]
        for i in range(len(text) - 4):
            b = text[i]
            # cmp dword ptr [reg+4], imm8
            if b == 0x83 and text[i + 1] in (0x78, 0x79, 0x7A, 0x7B, 0x7D, 0x7E, 0x7F) and text[i + 2] == 4 and lo <= text[i + 3] <= hi:
                hits.append((va + i, text[i + 3], "cmp [r+4]"))
            # mov r32, [reg+4]  followed within 16 bytes by  cmp r32, imm8  on the same register
            elif b == 0x8B and (text[i + 1] & 0xC7) in (0x40, 0x41, 0x42, 0x43, 0x45, 0x46, 0x47) and text[i + 2] == 4:
                reg = (text[i + 1] >> 3) & 7
                ins = list(md.disasm(text[i:i + 24], base + va + i))
                for x in ins[1:5]:
                    bs = bytes(x.bytes)
                    if len(bs) == 3 and bs[0] == 0x83 and bs[1] == 0xF8 + reg and lo <= bs[2] <= hi:
                        hits.append((x.address - base, bs[2], "mov;cmp")); break
                    if x.mnemonic in ("call", "ret", "jmp"): break
    seen = set()
    for rva, ver, kind in sorted(hits):
        if rva in seen: continue
        seen.add(rva)
        j = bisect.bisect_right(keys, rva) - 1
        sym, dist = (syms[j][1], rva - syms[j][0]) if j >= 0 else ("?", 0)
        print(f"{base + rva:#010x}  ver {ver}  {kind:9}  {sym}+{dist:#x}")
    print(f"{len(seen)} sites", file=sys.stderr)


if __name__ == "__main__":
    main()
