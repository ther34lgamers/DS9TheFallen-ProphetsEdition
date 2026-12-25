#!/usr/bin/env python3
"""Compact disassembly of a function of one of the game's PE modules, for reading how a native works.

  asm.py <module.dll> <address> <instructions> [mnemonic prefixes, comma separated]

Follows a leading jmp (the export thunks). With prefixes only matching instructions are printed, e.g. `f,cmp,test,j`
shows the arithmetic and the branches of a loop. Needs `pefile` and `capstone`. Output is data from the game's binary.
"""
import sys, pefile, capstone
pe = pefile.PE(sys.argv[1], fast_load=True); base = pe.OPTIONAL_HEADER.ImageBase; img = pe.get_memory_mapped_image()
md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32)
def dis(va, n):
    out = []
    for i in md.disasm(img[va - base:va - base + n * 8], va):
        out.append(i)
        if len(out) >= n or i.mnemonic == 'ret': break
    return out
va = int(sys.argv[2], 16); first = dis(va, 1)[0]
if first.mnemonic == 'jmp': va = int(first.op_str, 16)
keep = sys.argv[4].split(',') if len(sys.argv) > 4 else None
for i in dis(va, int(sys.argv[3])):
    if keep is None or any(i.mnemonic.startswith(k) for k in keep): print(f'{i.address:x} {i.mnemonic} {i.op_str}')
