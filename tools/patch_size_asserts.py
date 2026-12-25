#!/usr/bin/env python3
"""Neutralise `check(sizeof(UClassX)==UClassX::StaticClass()->GetPropertiesSize())` assertions in an OldUnreal module
(ELF x86-64, ELF aarch64, PE x86, and Mach-O: OldUnreal's statically linked macOS executables, every slice), for games
whose script adds variables to native classes.

  patch_size_asserts.py <module.so|module.dll|macOS executable> [--check]

469e's Fire.so asserts the script size of UTexture, UFractalTexture, UFireTexture, UWaterTexture, UWaveTexture, ... in
UFireTexture::PostLoad; any game-only variable in Texture trips it. (The Engine library's own check is a different shape;
tools/patch_engine.py handles that one.) The pattern patched is `cmp $imm32,%eax; je +N` where the fall-through calls
appFailAssert: the `je` becomes `jmp`, so the assertion is skipped whatever the size. A copy is kept as <file>.orig.

aarch64 (needs `capstone`): the assertions are found by their text (x0 of the appFailAssert call: "sizeof(...)==...
GetPropertiesSize()"); either a `b.eq` skips the failing call that follows (it becomes `b`), or a `b.ne` leaves for a
failing block elsewhere (it becomes `nop`).

Mach-O (x86_64 and arm64, thin or universal; needs `capstone`): the calls of appFailAssert whose text (x0 / rdi) is such a
comparison, and in the function around each (from the symbol table) the conditional branch that decides it: one that jumps
over the call becomes unconditional, one that jumps into the failing block (the argument set-up and the call) is removed.
"""
import os, re, shutil, struct, subprocess, sys


def aarch64(path, d, check):
    import capstone
    sec = subprocess.run(['readelf', '-S', '-W', path], capture_output=True, text=True).stdout
    def section(n):
        m = re.search(r'\]\s+%s\s+\w+\s+(\w+)\s+(\w+)\s+(\w+)' % re.escape(n), sec); return [int(x, 16) for x in m.groups()]     # address, offset, size
    tva, toff, tsize = section('.text'); pva = section('.plt')[0]
    rel = subprocess.run(['readelf', '-r', '-W', path], capture_output=True, text=True).stdout
    ents = [l for l in rel[rel.index('.rela.plt'):].splitlines()[2:] if l.strip()]
    hits = [k for k, l in enumerate(ents) if 'appFailAssert' in l]
    if not hits: sys.exit('no appFailAssert stub found')
    stub = pva + 32 + 16 * hits[0]                              # PLT: a 32-byte header, then 16 bytes per entry
    md = capstone.Cs(capstone.CS_ARCH_ARM64, capstone.CS_MODE_ARM)
    ins = list(md.disasm(bytes(d[toff:toff + tsize]), tva)); at = {i.address: k for k, i in enumerate(ins)}
    secs = [(int(m.group(2), 16), int(m.group(3), 16), int(m.group(4), 16)) for m in re.finditer(r'\]\s+(\S+)\s+\w+\s+([0-9a-f]{8,16})\s+([0-9a-f]+)\s+([0-9a-f]+)', sec)]
    def cstring(va):
        for a, o, z in secs:
            if a and a <= va < a + z: e = d.find(b'\0', o + va - a); return bytes(d[o + va - a:e]).decode('latin-1')
        return ''
    def message(c):                                             # the assertion's text: x0 = adrp + add before the call
        page = lo = None
        for k in range(c - 1, max(c - 8, 0), -1):
            m, o = ins[k].mnemonic, ins[k].op_str
            if m == 'add' and o.startswith('x0, x0, #') and lo is None: lo = int(o.split('#')[1], 16)
            elif m == 'adrp' and o.startswith('x0, #'): page = int(o.split('#')[1], 16); break
        return cstring(page + (lo or 0)) if page is not None else ''
    calls = [k for k, i in enumerate(ins) if i.mnemonic == 'bl' and int(i.op_str.lstrip('#'), 16) == stub]
    sized = [c for c in calls if message(c).startswith('sizeof(') and 'GetPropertiesSize' in message(c)]
    allcalls = [k for k, i in enumerate(ins) if i.mnemonic in ('bl', 'blr')]
    n = 0
    def patch(k, word, what):
        nonlocal n
        n += 1; print(f'{ins[k].address:#x}: {what}' + ('' if check else ' -> skipped'))
        if not check: d[toff + ins[k].address - tva:toff + ins[k].address - tva + 4] = word.to_bytes(4, 'little')
    for c in sized:
        text = message(c)[:60]; start = max((k for k in allcalls if k < c), default=0) + 1       # the block: after the previous call
        # shape 1: `b.eq <past the call>` in the same block skips the failing call
        k = next((k for k in range(c - 1, start - 1, -1) if ins[k].mnemonic == 'b.eq' and int(ins[k].op_str.lstrip('#'), 16) > ins[c].address), None)
        if k is not None:
            patch(k, 0x14000000 | (((int(ins[k].op_str.lstrip('#'), 16) - ins[k].address) // 4) & 0x3ffffff), text); continue
        # shape 2: a `b.ne` elsewhere jumps into this block
        lo, hi = ins[start].address, ins[c].address
        src = [k for k, i in enumerate(ins) if i.mnemonic == 'b.ne' and lo <= int(i.op_str.lstrip('#'), 16) <= hi]
        if len(src) != 1: sys.exit(f'{ins[c].address:#x}: cannot find the branch for {text}')
        patch(src[0], 0xd503201f, text)
    if n and not check:
        if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
        open(path, 'wb').write(d)
    print(f'{n} size assertions ' + ('found' if check else 'patched'))


def pe_x86(path, d, check):
    """32-bit Windows: `je` over `push line; push file; push <text>; call appFailAssert` (the text by its address)."""
    pe = struct.unpack_from('<I', d, 0x3C)[0]; nsec = struct.unpack_from('<H', d, pe + 6)[0]; opt = pe + 24
    osz = struct.unpack_from('<H', d, pe + 20)[0]; base = struct.unpack_from('<I', d, opt + 28)[0]
    secs = [struct.unpack_from('<8sIIII', d, opt + osz + 40 * i) for i in range(nsec)]     # name, vsize, va, rawsize, rawoff
    def o2va(o):
        for n, vs, va, rs, ro in secs:
            if ro <= o < ro + rs: return base + va + o - ro
    n = 0
    for m in re.finditer(rb'sizeof\([^\0]{0,120}GetPropertiesSize\(\)\0', bytes(d)):
        text = m.group()[:-1].decode('latin-1'); push = b'\x68' + struct.pack('<I', o2va(m.start()))
        for r in [x.start() for x in re.finditer(re.escape(push), bytes(d))]:
            j = next((j for j in range(r - 2, r - 24, -1) if d[j] in (0x74, 0xEB) and j + 2 + d[j] > r + 5), None)
            if j is None: sys.exit(f'{o2va(r):#x}: no branch over the assertion {text[:60]}')
            if d[j] == 0xEB: continue                                    # already patched
            n += 1; print(f'{o2va(j):#x}: {text[:60]}' + ('' if check else ' -> skipped'))
            if not check: d[j] = 0xEB
    if n and not check:
        if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
        open(path, 'wb').write(d)
    print(f'{n} size assertions ' + ('found' if check else 'patched'))


def macho(path, d, check):
    import capstone
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'macos')); import mac_hook_patch as mh
    total = 0
    for arch, base, size in mh.slices(d):
        sl = mh.Slice(d, arch, base, size); arm = arch == 'arm64'
        fa = sl.syms.get('_Z13appFailAssertPKcS0_i')
        if fa is None: sys.exit(f'{arch}: no appFailAssert')
        md = capstone.Cs(*((capstone.CS_ARCH_ARM64, capstone.CS_MODE_ARM) if arm else (capstone.CS_ARCH_X86, capstone.CS_MODE_64)))
        md.detail = True
        text_secs = [(addr, sz, off) for seg, sec, addr, sz, off in sl.secs if (seg, sec) == ('__TEXT', '__text')]
        taddr, tsize, toff = text_secs[0]; tb = base + toff
        def cstr(va):
            for seg, sec, addr, sz, off in sl.secs:
                if addr <= va < addr + sz and seg == '__TEXT':
                    o = base + off + va - addr; return bytes(d[o:d.index(b'\0', o)]).decode('latin-1')
            return ''
        # the calls of appFailAssert
        calls = []
        if arm:
            for i in range(0, tsize, 4):
                w = struct.unpack_from('<I', d, tb + i)[0]
                if w & 0xFC000000 == 0x94000000:
                    imm = w & 0x3FFFFFF; imm = imm - (1 << 26) if imm & (1 << 25) else imm
                    if taddr + i + 4 * imm == fa: calls.append(taddr + i)
        else:
            for mm in re.finditer(rb'\xe8', bytes(d[tb:tb + tsize])):
                i = mm.start()
                if i + 5 <= tsize and taddr + i + 5 + struct.unpack_from('<i', d, tb + i + 1)[0] == fa: calls.append(taddr + i)
        n = 0
        for c in calls:
            f = max((x for x in sl.funcs if x <= c), default=None); end = next((x for x in sl.funcs if x > c), taddr + tsize)
            ins = [i for i in md.disasm(bytes(d[tb + f - taddr:tb + end - taddr]), f)]
            k = next((j for j, i in enumerate(ins) if i.address == c), None)
            if k is None: continue                                   # (a byte pattern inside another instruction)
            # the text: x0 (adrp + add) or rdi (lea rip) before the call; the failing block: the set-up of the arguments
            msg = ''; first = k
            for j in range(k - 1, max(k - 10, -1), -1):
                i = ins[j]; ops = i.op_str
                if arm:
                    if i.mnemonic in ('adrp', 'add', 'mov', 'movz', 'orr') and re.match(r'[xw][0-3]\b', ops): first = j
                    else: break
                else:
                    if i.mnemonic in ('lea', 'mov') and re.match(r'(rdi|rsi|edx|rdx|ecx|rcx|edi|esi)\b', ops): first = j
                    else: break
            if arm:
                page = lo = None
                for j in range(first, k):
                    o = ins[j].op_str
                    if ins[j].mnemonic == 'adrp' and o.startswith('x0, #'): page = int(o.split('#')[1], 16)
                    elif ins[j].mnemonic == 'add' and o.startswith('x0, x0, #'): lo = int(o.split('#')[1], 16)
                if page is not None: msg = cstr(page + (lo or 0))
            else:
                for j in range(first, k):
                    i = ins[j]
                    if i.mnemonic == 'lea' and i.op_str.startswith('rdi, [rip'):
                        msg = cstr(i.address + i.size + int(re.search(r'rip \+ (0x[0-9a-f]+|\d+)\]', i.op_str).group(1), 0))
            if not (msg.startswith('sizeof(') and 'GetPropertiesSize' in msg): continue
            lo_a, hi_a = ins[first].address, c
            def target(i):
                if arm:
                    if i.mnemonic.startswith('b.') or i.mnemonic in ('cbz', 'cbnz', 'tbz', 'tbnz'): return i.operands[-1].imm
                elif capstone.CS_GRP_JUMP in i.groups and i.mnemonic.startswith('j') and i.mnemonic != 'jmp' and i.operands and i.operands[0].type == capstone.x86.X86_OP_IMM:
                    return i.operands[0].imm
                return None
            into = [i for i in ins if target(i) is not None and lo_a <= target(i) <= hi_a]
            over = [i for i in ins[max(first - 6, 0):first] if target(i) is not None and target(i) > c]
            done = [i for i in ins[max(first - 6, 0):first] if (arm and i.mnemonic == 'b' and i.operands[0].imm > c) or (not arm and i.mnemonic == 'jmp' and i.operands and i.operands[0].type == capstone.x86.X86_OP_IMM and i.operands[0].imm > c)]
            if not into and not over and done: print(f'{arch} {c:#x}: {msg[:60]}: patched'); continue
            if len(into) + len(over) != 1: sys.exit(f'{arch} {c:#x}: {msg[:60]}: {len(into)} branches into the block, {len(over)} over it')
            i = (into + over)[0]; o = tb + i.address - taddr
            if into:
                new = (b'\x1f\x20\x03\xd5' if arm else b'\x90' * i.size); what = 'removed'
            elif arm:
                new = struct.pack('<I', 0x14000000 | (((target(i) - i.address) // 4) & 0x3FFFFFF)); what = 'always taken'
            else:
                rel = target(i) - (i.address + 5)
                new = (b'\xeb' + bytes([(target(i) - (i.address + 2)) & 0xFF]) if i.size == 2 else b'\xe9' + struct.pack('<i', rel) + b'\x90' * (i.size - 5)); what = 'always taken'
            n += 1; print(f'{arch} {i.address:#x}: {i.mnemonic} {i.op_str} for {msg[:60]}' + ('' if check else f' -> {what}'))
            if not check: d[o:o + len(new)] = new
        print(f'{arch}: {n} size assertions ' + ('found' if check else 'patched')); total += n
    if total and not check:
        if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
        open(path, 'wb').write(d)


def main():
    path = sys.argv[1]; check = '--check' in sys.argv
    d = bytearray(open(path, 'rb').read())
    if d[:4] in (b'\xca\xfe\xba\xbe', b'\xcf\xfa\xed\xfe'): return macho(path, d, check)
    if d[:2] == b'MZ': return pe_x86(path, d, check)
    if d[18:20] == b'\xb7\x00': return aarch64(path, d, check)
    hdr = subprocess.run(['objdump', '-h', path], capture_output=True, text=True).stdout
    m = re.search(r'\.text\s+(\w+)\s+(\w+)\s+(\w+)\s+(\w+)', hdr); size, va, off = int(m.group(1), 16), int(m.group(2), 16), int(m.group(4), 16)
    plt = subprocess.run(['objdump', '-d', '-j', '.plt', '-j', '.plt.sec', '-j', '.plt.got', path], capture_output=True, text=True).stdout
    targets = {int(x.group(1), 16) for x in re.finditer(r'^([0-9a-f]+) <_Z13appFailAssert[^>]*@plt>:', plt, re.M)}
    if not targets: sys.exit('no appFailAssert stub found')
    n = 0
    for mm in re.finditer(rb'\x3d(....)\x74(.)', bytes(d[off:off + size]), re.S):
        at = off + mm.start(); je = at + 5; fall = je + 2
        hit = False
        for k in range(fall, fall + 0x28):                    # the failing path: lea/mov argument set-up, then the call
            if d[k] == 0xE8:
                tgt = (k - off + va) + 5 + struct.unpack_from('<i', d, k + 1)[0]
                if tgt in targets: hit = True; break
        if not hit: continue
        # the assertion's text (lea <string>(%rip),%rdi before the call) has to be a size comparison
        text = ''
        for j in range(fall, k - 6):
            if d[j:j + 3] == b'\x48\x8d\x3d':
                sva = (j - off + va) + 7 + struct.unpack_from('<i', d, j + 3)[0]      # .rodata: file offset == address in these modules
                text = bytes(d[sva:d.find(b'\0', sva)]).decode('latin-1'); break
        if not (text.startswith('sizeof(') and 'GetPropertiesSize' in text): continue
        n += 1; print(f'{je - off + va:#x}: {text[:60]}' + ('' if check else ' -> skipped'))
        if not check: d[je] = 0xEB
    if n and not check:
        if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
        open(path, 'wb').write(d)
    print(f'{n} size assertions ' + ('found' if check else 'patched'))


if __name__ == '__main__':
    main()
