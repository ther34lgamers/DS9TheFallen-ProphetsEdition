#!/usr/bin/env python3
"""Let OldUnreal 469e's script compiler accept a native class whose script superclass is not its C++ superclass
(Editor.so, ELF x86-64; Editor.dll, PE x86 (the Windows build sandbox); and OldUnreal's statically linked macOS UCC, both slices; for the UCC of a build sandbox only).

  patch_ucc_superclass.py <Editor.so|macOS UCC> [--check]

The compiler, at `class X expands Y`, does

    if( Class->SuperField == NULL )      Class->SuperField = Y;
    else if( Class->SuperField != Y )    throw "X's superclass must be <C++ superclass>, not Y";

A game that puts a script class between two classes that are native in 469e (The Fallen: Inventory -> CTVE_Inventory ->
Pickup) cannot be compiled that way. The patch makes the first branch unconditional, so the script's superclass always
wins; for every other class that assigns the value already there. The check that follows ("Native classes cannot expand
non-native classes") is skipped as well: the compiler can reach the native class before it has read the inserted class's
`native` keyword. The native layout below the inserted class is then the
business of whatever loads the result (src/native/DS9Layout). A copy is kept as <file>.orig.

Mach-O (needs capstone): in FScriptCompiler::CompileDeclaration, found by shape, per slice. x86_64: `mov 0x48(%r),%rax; test;
je <assign>; cmp %y,%rax; je` (the je becomes jmp + nop) and `testb $0x4,0x3b(%r); jne` (jne -> jmp). arm64: `ldr x,[r,#0x48];
cbz x,<assign>; cmp x,y; b.eq` (cbz -> b) and `ldrb w,[x,#0x3b]; tbnz w,#2` (tbnz -> b). The assign block is checked to store
y into [r,#0x48].
"""
import os, re, shutil, sys

# mov 0x48(%rsi),%rax; test %rax,%rax; je rel32; cmp %rbx,%rax; je rel32
PAT = re.compile(rb'\x48\x8b\x46\x48\x48\x85\xc0\x0f\x84(....)\x48\x39\xd8\x0f\x84', re.S)
# testb $0x4,0x3b(%rcx) (the superclass's RF_Native); jne ok; lea <message>,%rdi   -> "Native classes cannot expand non-native classes"
PAT2 = re.compile(rb'\xf6\x41\x3b\x04\x75(.)\x48\x8d\x3d', re.S)
DONE = re.compile(rb'\x48\x8b\x46\x48\x48\x85\xc0\xe9(....)\x90\x48\x39\xd8\x0f\x84', re.S)


def macho(path, d, check):
    import capstone, struct
    sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'macos')); import mac_hook_patch as mh
    total = 0
    for arch, base, size in mh.slices(d):
        sl = mh.Slice(d, arch, base, size); arm = arch == 'arm64'
        f = sl.syms.get('_ZN15FScriptCompiler18CompileDeclarationER6FTokenRi')
        if f is None: sys.exit(f'{arch}: no FScriptCompiler::CompileDeclaration (not a UCC)')
        end = next(x for x in sl.funcs if x > f); o0 = sl.off(f)
        md = capstone.Cs(*((capstone.CS_ARCH_ARM64, capstone.CS_MODE_ARM) if arm else (capstone.CS_ARCH_X86, capstone.CS_MODE_64)))
        ins = list(md.disasm(bytes(d[o0:o0 + end - f]), f)); at = {i.address: k for k, i in enumerate(ins)}
        def put(i, new, what):
            nonlocal total
            total += 1; print(f'{arch} {i.address:#x}: {i.mnemonic} {i.op_str}: {what}' + (' [check]' if check else ''))
            if not check: d[o0 + i.address - f:o0 + i.address - f + len(new)] = new
        sup = nat = 0
        for k in range(len(ins) - 4):
            a, b, c, e = ins[k], ins[k + 1], ins[k + 2], ins[k + 3]
            if arm:
                m = re.match(r'(x\d+), \[(x\d+), #0x48\]$', a.op_str)
                if a.mnemonic == 'ldr' and m and (b.op_str.startswith(m.group(1) + ', #') or b.mnemonic == 'b') and c.mnemonic == 'cmp' and c.op_str.startswith(m.group(1) + ', ') and e.mnemonic == 'b.eq':
                    if b.mnemonic not in ('cbz', 'b'): continue
                    tgt = int(b.op_str.split('#')[1], 16); y = c.op_str.split(', ')[1]
                    t = ins[at[tgt]]
                    if not (t.mnemonic == 'str' and t.op_str == f'{y}, [{m.group(2)}, #0x48]'): continue
                    sup += 1
                    if b.mnemonic == 'b': print(f'{arch} {b.address:#x}: already patched'); continue
                    put(b, struct.pack('<I', 0x14000000 | (((tgt - b.address) // 4) & 0x3FFFFFF)), 'the script superclass now always wins')
                m2 = re.match(r'(w\d+), \[x\d+, #0x3b\]$', a.op_str)
                if a.mnemonic == 'ldrb' and m2 and (b.mnemonic == 'tbnz' and b.op_str.startswith(m2.group(1) + ', #2, ') or b.mnemonic == 'b'):
                    if not (c.mnemonic == 'mov' and c.op_str.startswith('x0, ') and e.mnemonic == 'bl' and int(e.op_str.lstrip('#'), 16) == sl.syms.get('_Z9appThrowfPKwz')): continue
                    nat += 1
                    if b.mnemonic == 'b': print(f'{arch} {b.address:#x}: already patched'); continue
                    tgt = int(b.op_str.split('#')[-1], 16)
                    put(b, struct.pack('<I', 0x14000000 | (((tgt - b.address) // 4) & 0x3FFFFFF)), 'native-superclass check skipped')
            else:
                m = re.match(r'(r\w+), qword ptr \[(r\w+) \+ 0x48\]$', a.op_str)
                cmpi = e if e.mnemonic == 'cmp' else ins[k + 4] if e.mnemonic == 'nop' else None      # (nop: after the patch)
                if a.mnemonic == 'mov' and m and b.mnemonic == 'test' and c.mnemonic in ('je', 'jmp') and cmpi is not None and cmpi.mnemonic == 'cmp' and cmpi.op_str.startswith(m.group(1) + ', '):
                    y = cmpi.op_str.split(', ')[1]; tgt = int(c.op_str, 16); t = ins[at[tgt]]
                    if not (t.mnemonic == 'mov' and t.op_str == f'qword ptr [{m.group(2)} + 0x48], {y}'): continue
                    sup += 1
                    if c.mnemonic == 'jmp': print(f'{arch} {c.address:#x}: already patched'); continue
                    if c.size != 6: sys.exit(f'{arch} {c.address:#x}: a short je')
                    put(c, b'\xe9' + struct.pack('<i', tgt - (c.address + 5)) + b'\x90', 'the script superclass now always wins')
                if a.mnemonic == 'test' and re.match(r'byte ptr \[r\w+ \+ 0x3b\], 4$', a.op_str) and b.mnemonic in ('jne', 'jmp') and c.mnemonic == 'lea' and c.op_str.startswith('rdi, [rip'):
                    msg = c.address + c.size + int(re.search(r'rip \+ (0x[0-9a-f]+)\]', c.op_str).group(1), 16)
                    mo = sl.off(msg)
                    if not bytes(d[mo:mo + 112]).startswith('Native classes cannot expand'.encode('utf-32-le')): continue
                    nat += 1
                    if b.mnemonic == 'jmp': print(f'{arch} {b.address:#x}: already patched'); continue
                    if b.size != 2: sys.exit(f'{arch} {b.address:#x}: a long jne')
                    put(b, b'\xeb' + bytes(d[o0 + b.address - f + 1:o0 + b.address - f + 2]), 'native-superclass check skipped')
        if (sup, nat) != (1, 1): sys.exit(f'{arch}: found the superclass comparison {sup} times and the native check {nat} times (expected once each)')
    if total and not check:
        if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
        open(path, 'wb').write(d)


# Editor.dll (PE, x86, OldUnreal 469e's Windows patch): the same two places in FScriptCompiler::CompileDeclaration
#   mov edx,[edi+14h]; mov ecx,[edx+28h]; test ecx,ecx; jne other; mov [edx+28h],eax; jmp done; other: cmp ecx,eax; je done   (jne -> 2 nops)
#   test [eax+1Ch],4000000h; jne ok; push <"Native classes cannot expand ...">; call esi                                     (jne -> jmp)
PE1 = re.compile(rb'\x8b\x57\x14\x8b\x4a\x28\x85\xc9(\x75\x08|\x90\x90)\x89\x42\x28\xe9....\x3b\xc8\x0f\x84', re.S)
PE2 = re.compile(rb'\xf7\x40\x1c\x00\x00\x00\x04(\x75|\xeb)\x0a\x68(....)\xff\xd6', re.S)


def pe(path, d, check):
    if 'Native classes cannot expand'.encode('utf-16-le') not in d: sys.exit('not a script compiler: message not found')
    pe_ = int.from_bytes(d[0x3c:0x40], 'little'); nsec = int.from_bytes(d[pe_ + 6:pe_ + 8], 'little'); opt = int.from_bytes(d[pe_ + 20:pe_ + 22], 'little')
    base = int.from_bytes(d[pe_ + 52:pe_ + 56], 'little'); mo = d.find('Native classes cannot expand'.encode('utf-16-le')); va = None
    for i in range(nsec):      # the message's address: the second check pushes it
        s = pe_ + 24 + opt + i * 40; vsz, vad, rsz, rof = (int.from_bytes(d[s + k:s + k + 4], 'little') for k in (8, 12, 16, 20))
        if rof <= mo < rof + rsz: va = base + vad + mo - rof
    h1 = list(PE1.finditer(bytes(d))); h2 = [m for m in PE2.finditer(bytes(d)) if int.from_bytes(m.group(2), 'little') == va]
    if len(h1) != 1 or len(h2) != 1: sys.exit(f'expected the superclass comparison once and the native check once, found {len(h1)} and {len(h2)}')
    a, b = h1[0].start(1), h2[0].start(1)
    if d[a] == 0x90 and d[b] == 0xeb: print('already patched'); return
    print(f'superclass comparison at file offset {a:#x}, native-superclass check at {b:#x}' + ('' if check else ': skipped'))
    if check: return
    d[a:a + 2] = b'\x90\x90'; d[b] = 0xeb
    if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
    open(path, 'wb').write(d)


def main():
    path = sys.argv[1]; d = bytearray(open(path, 'rb').read())
    if d[:2] == b'MZ': return pe(path, d, '--check' in sys.argv)
    if d[:4] in (b'\xca\xfe\xba\xbe', b'\xcf\xfa\xed\xfe'): return macho(path, d, '--check' in sys.argv)
    if b'superclass must be'.decode().encode('utf-32-le') not in d: sys.exit('not a script compiler: message not found')
    hits = list(PAT.finditer(bytes(d)))
    if not hits and DONE.search(bytes(d)): print('already patched'); return
    if len(hits) != 1: sys.exit(f'expected the comparison once, found {len(hits)}')
    at = hits[0].start() + 7; rel = int.from_bytes(d[at + 2:at + 6], 'little', signed=True)
    print(f'superclass comparison at file offset {at:#x}' + ('' if '--check' in sys.argv else ': the script superclass now always wins'))
    if '--check' in sys.argv: return
    d[at:at + 6] = b'\xe9' + (rel + 1).to_bytes(4, 'little', signed=True) + b'\x90'      # je rel32 (6 bytes) -> jmp rel32 (5) + nop
    # second check: the superclass of a native class must be flagged native. The inserted class is, by its declaration, but
    # the compiler may reach the native class first (it orders classes by their C++ superclass). Skipped.
    msg = d.find('Native classes cannot expand'.encode('utf-32-le')); hits2 = []
    for m2 in PAT2.finditer(bytes(d)):
        lea = m2.end(); tgt = lea + 4 + int.from_bytes(d[lea:lea + 4], 'little', signed=True)      # .text and .rodata: file offset == address here
        if tgt == msg: hits2.append(m2.start() + 4)
    if len(hits2) != 1: sys.exit(f'expected the native-superclass check once, found {len(hits2)}')
    d[hits2[0]] = 0xEB; print(f'native-superclass check at {hits2[0]:#x}: skipped')
    if not os.path.exists(path + '.orig'): shutil.copyfile(path, path + '.orig')
    open(path, 'wb').write(d)


if __name__ == '__main__':
    main()
