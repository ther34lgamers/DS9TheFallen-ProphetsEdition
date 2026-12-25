#!/usr/bin/env python3
"""DS9 The Fallen: float-to-int conversions in 469e's Engine truncate again, as the original's do (MSVCRT's _ftol).

  patch_truncation.py <Engine.so|Engine.dll|macOS executable> [--check]

The game's Engine.dll converts with `(INT)x` in the functions below (calls to MSVCRT's _ftol, which truncates; none of them
rounds). OldUnreal 469e's build of the same functions rounds to nearest (saturating): x86-64 `cvtss2si`, AArch64 `fcvtas`,
Windows x86 a call to a helper doing `cvtss2si`. Where it matters for the game: the turn step of every NPC and of every
rotating actor (RotationRate x dt), the timer's count of passed periods ((INT)(TimerCounter / TimerRate): rounded up, the
counter went negative and the next Timer came late), movers' and interpolating actors' rotations, the path search's
distances (which route an NPC picks in a tie) and the stair view pitch. Audit: docs/AUDIT.md, "float-to-int conversions".

Patched, in the functions listed only (others keep 469e's rounding: where the original rounds too, or 469e's own code):
  * x86-64: cvtss2si / cvtsd2si -> cvttss2si / cvttsd2si (one opcode byte, 0x2d -> 0x2c);
  * AArch64: fcvtas / fcvtns -> fcvtzs (the unsigned forms -> fcvtzu), and frinta / frintn -> frintz (vector and scalar:
    469e rounds vectors of two, then converts with fcvtzs);
  * PE x86: inline cvtss2si as on x86-64; `call <rounding helper>` -> `call <truncating twin>`, the twin (cvttss2si eax,[esp+4]; ret) written into the
    int3 padding after the helper. Overflow gives 0x80000000 as the original's _ftol does.
  * Mach-O (OldUnreal's statically linked macOS executable, every slice: x86_64 and arm64): as x86-64 and AArch64, in the
    same functions, found by their demangled names in the symbol table; plus FRotator::operator*(FLOAT) and operator*=(FLOAT)
    where the executable has them out of line (as Windows' Core.dll: every caller then truncates).
Windows' Engine.dll calls Core.dll's FRotator::operator*(FLOAT) and operator*=(FLOAT) for RotationRate x dt (469e's UnMath.h
rounds there with appRound; UT's truncates through FRotator's INT constructor): run this on Core.dll too, which patches those.
In place and idempotent (sites already patched count again; tools/patch_engine.py and patch_size_asserts.py patch the same
file); the first run keeps a copy as <file>.orig. --check counts without writing.
"""
import os, re, shutil, struct, subprocess, sys

FUNCS = ['AActor::Tick', 'AActor::physicsRotation', 'APawn::physicsRotation', 'AActor::physMovingBrush', 'AActor::physPathing',
         'APawn::TraverseFrom', 'APawn::breadthPathFrom', 'APawn::breadthPathToInventory', 'APawn::findPathTo',
         'APawn::findPathToward', 'APawn::findRandomDest', 'FReachSpec::findBestReachable', 'APawn::CanMoveTo',
         'APawn::execFindStairRotation']


CORE = {'??DFRotator@@QBE?AV0@M@Z': 'FRotator::operator*', '??XFRotator@@QAE?AV0@M@Z': 'FRotator::operator*='}   # Windows Core.dll


def elf_funcs(path):
    out = subprocess.run(['nm', '-D', '-S', '-C', '--defined-only', path], capture_output=True, text=True).stdout
    res = []
    for l in out.splitlines():
        p = l.split(' ', 3)
        if len(p) == 4 and p[2] in 'tT':
            m = re.match(r'(\w+::~?\w+)\(', p[3])
            if m and m.group(1) in FUNCS: res.append((m.group(1), int(p[0], 16), int(p[1], 16)))
    return res


def elf_offset(path, va):
    for l in subprocess.run(['readelf', '-l', '-W', path], capture_output=True, text=True).stdout.splitlines():
        p = l.split()
        if p and p[0] == 'LOAD':
            off, vaddr, fsz = int(p[1], 16), int(p[2], 16), int(p[4], 16)
            if vaddr <= va < vaddr + fsz: return off + va - vaddr
    raise SystemExit(f'{va:#x} not in a LOAD segment')


def x86_64(path, d):
    n = {}
    for name, va, size in elf_funcs(path):
        dis = subprocess.run(['objdump', '-d', '-w', f'--start-address={va:#x}', f'--stop-address={va + size:#x}', path],
                             capture_output=True, text=True).stdout
        for l in dis.splitlines():
            m = re.match(r'\s*([0-9a-f]+):\s+((?:[0-9a-f]{2} )+)\s*(cvts[sd]2si)\b', l)
            if not m: continue
            b = bytes.fromhex(m.group(2).replace(' ', ''))
            k = b.index(b'\x0f\x2d')
            o = elf_offset(path, int(m.group(1), 16)) + k + 1
            assert d[o] == 0x2d; d[o] = 0x2c; n[name] = n.get(name, 0) + 1
    return n


def aarch64(path, d):
    n = {}
    for name, va, size in elf_funcs(path):
        o0 = elf_offset(path, va)
        for o in range(o0, o0 + size, 4):
            w = struct.unpack_from('<I', d, o)[0]
            if (w & 0xBFBFFC00) in (0x2E218800, 0x0E218800):   # frinta / frintn, vector (then fcvtzs)
                struct.pack_into('<I', d, o, 0x0EA19800 | (w & 0x404003FF)); n[name] = n.get(name, 0) + 1; continue
            if (w & 0xFF3C7C00) == 0x1E244000 and ((w >> 15) & 7) in (0, 4):        # frintn / frinta, scalar
                struct.pack_into('<I', d, o, 0x1E25C000 | (w & 0x00C003FF)); n[name] = n.get(name, 0) + 1; continue
            if (w & 0x7F20FC00) != 0x1E200000: continue                      # FP <-> integer conversion, scalar
            rmode, opc = (w >> 19) & 3, (w >> 16) & 7
            if rmode == 0 and opc in (0, 4): new = 0                         # fcvtns / fcvtas -> fcvtzs
            elif rmode == 0 and opc in (1, 5): new = 1                       # fcvtnu / fcvtau -> fcvtzu
            else: continue
            w = (w & ~(0x1F << 16)) | (3 << 19) | (new << 16)
            struct.pack_into('<I', d, o, w); n[name] = n.get(name, 0) + 1
    return n


def pe_x86(path, d):
    pe = struct.unpack_from('<I', d, 0x3c)[0]; base = struct.unpack_from('<I', d, pe + 0x34)[0]
    nsec = struct.unpack_from('<H', d, pe + 6)[0]; opt = struct.unpack_from('<H', d, pe + 20)[0]; so = pe + 24 + opt
    secs = [struct.unpack_from('<8sIIII', d, so + 40 * i) for i in range(nsec)]
    def off(rva):
        for _, vs, va, rs, ro in secs:
            if va <= rva < va + rs: return ro + rva - va
    helper = re.compile(rb'\x55\x8b\xec\xf3\x0f\x10\x4d\x08\xf3\x0f\x2d\xc1\x3d\x00\x00\x00\x80\x75\x0f\x0f\x2f\x0d....\xb9\xff\xff\xff\x7f\x0f\x47\xc1\x5d\xc3', re.S)
    hs = [m.start() for m in helper.finditer(d)]
    if len(hs) > 1: raise SystemExit(f'rounding helper found {len(hs)} times')
    def rva_of(o):
        for _, vs, va, rs, ro in secs:
            if ro <= o < ro + rs: return va + o - ro
    h_rva = t_rva = None
    if hs:
        h = hs[0]; cave = h + 36
        twin = b'\xf3\x0f\x2c\x44\x24\x04\xc3'                               # cvttss2si eax,[esp+4]; ret
        if d[cave:cave + 7] not in (b'\xcc' * 7, twin): raise SystemExit('no padding after the rounding helper')
        d[cave:cave + 7] = twin; h_rva, t_rva = rva_of(h), rva_of(cave)
    exp = struct.unpack_from('<I', d, pe + 24 + 96)[0]; e = off(exp)
    _, nn, af, an, ao = struct.unpack_from('<IIIII', d, e + 20)
    starts, wanted = set(), []
    for i in range(nn):
        nr = struct.unpack_from('<I', d, off(an) + 4 * i)[0]; o = struct.unpack_from('<H', d, off(ao) + 2 * i)[0]
        rva = struct.unpack_from('<I', d, off(af) + 4 * o)[0]; nm = d[off(nr):d.index(b'\0', off(nr))].decode()
        if off(rva) is None: continue
        if d[off(rva)] == 0xe9: rva = rva + 5 + struct.unpack_from('<i', d, off(rva) + 1)[0]
        starts.add(rva)
        m = re.match(r'\?(\w+)@(\w+)@@', nm)
        if m and not nm.startswith('??') and f'{m.group(2)}::{m.group(1)}' in FUNCS: wanted.append((f'{m.group(2)}::{m.group(1)}', rva))
        if nm in CORE: wanted.append((CORE[nm], rva))
    dis = subprocess.run(['objdump', '-d', '-w', path], capture_output=True, text=True).stdout
    for m in re.finditer(r'call\s+0x([0-9a-f]+)', dis): starts.add(int(m.group(1), 16) - base)
    st = sorted(starts); n = {}
    for name, rva in wanted:
        end = st[st.index(rva) + 1]
        lines = subprocess.run(['objdump', '-d', '-w', f'--start-address={base + rva:#x}', f'--stop-address={base + end:#x}', path],
                               capture_output=True, text=True).stdout
        for l in lines.splitlines():
            mm = re.match(r'\s*([0-9a-f]+):\s+e8 (?:[0-9a-f]{2} ){4}\s*call\s+0x([0-9a-f]+)', l)
            if mm and h_rva is not None and int(mm.group(2), 16) - base in (h_rva, t_rva):
                at = int(mm.group(1), 16) - base; o = off(at)
                struct.pack_into('<i', d, o + 1, t_rva - (at + 5)); n[name] = n.get(name, 0) + 1
            else:
                mm = re.match(r'\s*([0-9a-f]+):\s+((?:[0-9a-f]{2} )+)\s*cvts[sd]2si\b', l)
                if mm:
                    b = bytes.fromhex(mm.group(2).replace(' ', '')); o = off(int(mm.group(1), 16) - base) + b.index(b'\x0f\x2d') + 1
                    assert d[o] == 0x2d; d[o] = 0x2c; n[name] = n.get(name, 0) + 1
    return n


def macho(path, d):
    """OldUnreal's macOS executable: the functions by their demangled names, each slice as its architecture."""
    import capstone
    here = os.path.dirname(os.path.abspath(__file__))
    for rel in (('macos',), ('..', '..', '..', 'tools', 'macos')):     # tools/macos beside this folder, or the shared one three folders up
        if os.path.exists(os.path.join(here, *rel, 'mac_hook_patch.py')): sys.path.insert(0, os.path.join(here, *rel)); break
    import mac_hook_patch as mh
    n = {}
    for arch, base, size in mh.slices(d):
        sl = mh.Slice(d, arch, base, size)
        names = sorted(sl.syms)
        dem = subprocess.run(['c++filt'], input='\n'.join(names), capture_output=True, text=True).stdout.splitlines()
        wanted = []
        for mangled, pretty in zip(names, dem):
            m = re.match(r'(\w+::~?[\w*=]+)\(', pretty.replace('operator*=', 'operator*=').replace(' ', ''))
            key = m.group(1) if m else None
            if key in FUNCS: wanted.append((key, sl.syms[mangled]))
            elif key in ('FRotator::operator*', 'FRotator::operator*=') and re.search(r'\((float|FLOAT)\)', pretty.replace(' ', '')): wanted.append((key, sl.syms[mangled]))
        for name, va in wanted:
            if not sl.text(va): continue
            end = next((f for f in sl.funcs if f > va), va + 0x4000); o0 = sl.off(va); k = 0
            if arch == 'arm64':
                for o in range(o0, o0 + (end - va), 4):
                    w = struct.unpack_from('<I', d, o)[0]
                    if (w & 0xBFBFFC00) in (0x2E218800, 0x0E218800):
                        struct.pack_into('<I', d, o, 0x0EA19800 | (w & 0x404003FF)); k += 1; continue
                    if (w & 0xFF3C7C00) == 0x1E244000 and ((w >> 15) & 7) in (0, 4):
                        struct.pack_into('<I', d, o, 0x1E25C000 | (w & 0x00C003FF)); k += 1; continue
                    if (w & 0x7F20FC00) != 0x1E200000: continue
                    rmode, opc = (w >> 19) & 3, (w >> 16) & 7
                    if rmode == 0 and opc in (0, 4): new = 0
                    elif rmode == 0 and opc in (1, 5): new = 1
                    else: continue
                    struct.pack_into('<I', d, o, (w & ~(0x1F << 16)) | (3 << 19) | (new << 16)); k += 1
            else:
                md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
                for ins in md.disasm(bytes(d[o0:o0 + (end - va)]), va):
                    if ins.mnemonic in ('cvtss2si', 'cvtsd2si', 'vcvtss2si', 'vcvtsd2si'):
                        j = bytes(ins.bytes).find(b'\x2d', 1); o = o0 + (ins.address - va) + j
                        assert d[o] == 0x2d; d[o] = 0x2c; k += 1
                    elif ins.mnemonic in ('cvttss2si', 'cvttsd2si'):
                        k += 0
            if k: n[f'{name} [{arch}]'] = n.get(f'{name} [{arch}]', 0) + k
    return n


def main():
    args = [a for a in sys.argv[1:] if not a.startswith('--')]
    if len(args) != 1: sys.exit(__doc__)
    path = args[0]; check = '--check' in sys.argv
    if not check and not os.path.exists(path + '.orig'): shutil.copy2(path, path + '.orig')
    d = bytearray(open(path, 'rb').read())
    if d[:4] == b'\x7fELF':
        mach = struct.unpack_from('<H', d, 18)[0]
        n = {62: x86_64, 183: aarch64}[mach](path, d)
    elif d[:2] == b'MZ': n = pe_x86(path, d)
    elif d[:4] in (b'\xca\xfe\xba\xbe', b'\xcf\xfa\xed\xfe'):
        n = macho(path, d)
        if not check: open(path, 'wb').write(d)
        print(f'{os.path.basename(path)}: {sum(n.values())} conversions truncate' + (' [check]' if check else ''))
        for k in sorted(n): print(f'  {k}: {n[k]}')
        return
    else: sys.exit('not ELF, PE or Mach-O')
    if not check: open(path, 'wb').write(d)
    if not n: print(f'{os.path.basename(path)}: nothing left to patch'); return
    names = list(CORE.values()) if any(k in CORE.values() for k in n) else FUNCS
    print(f'{os.path.basename(path)}: {sum(n.values())} conversions truncate in {len(n)} functions'
          + (f' (none in: {", ".join(f for f in names if f not in n)})' if len(n) < len(names) else '') + (' [check]' if check else ''))
    for k in names:
        if k in n: print(f'  {k}: {n[k]}')


if __name__ == '__main__':
    main()
