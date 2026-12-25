#!/usr/bin/env python3
"""Run routines of the original SoftDrv.dll (PE32, x86) in the Unicorn CPU emulator.

The port of SoftDrv (src/native/SoftDrv) is verified function by function against the original machine code: a test fills the
DLL's global state and a scratch frame buffer with random data, calls the original routine here and the ported routine natively,
and compares the memory they wrote. Leaf routines that only touch globals and the buffers they are handed (the blits, the
clears, the span stubs) run without any engine; a routine that calls into Engine.dll/Core.dll needs a Python stand-in for each import it uses
(`hook_import`, see tools/softdrv_engine_stubs.py); an unhooked call stops the run with the import's name. fs:[0] (the SEH chain head)
points at a scratch page.

Needs `unicorn` and `pefile` (build/venv-re has both: `python3 -m venv build/venv-re && build/venv-re/bin/pip install unicorn pefile`).

    from softdrv_oracle import Oracle
    o = Oracle()                              # maps the DLL at its preferred base 0x10000000
    o.write32(0x10068820, 5)                  # set a global
    o.call(0x1001b390, this=obj, args=[0])    # thiscall: ECX = this, stack args
    data = o.read(addr, n)
"""
import os
import struct
import sys

import pefile
from unicorn import (UC_ARCH_X86, UC_HOOK_CODE, UC_HOOK_MEM_READ_UNMAPPED, UC_HOOK_MEM_WRITE_UNMAPPED, UC_MODE_32, Uc,
                     UcError)
from unicorn.x86_const import (UC_X86_REG_EAX, UC_X86_REG_ECX, UC_X86_REG_EDX, UC_X86_REG_EIP, UC_X86_REG_ESP,
                               UC_X86_REG_FS, UC_X86_REG_GDTR, UC_X86_REG_SS, UC_X86_REG_DS, UC_X86_REG_ES, UC_X86_REG_CS,
                               UC_X86_REG_FPCW)

DEFAULT_DLL = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'third_party', 'oldunreal-469e', 'patch-windows',
                           'System', 'SoftDrv.dll')
# Unreal 227k's SoftDrv.dll (Windows x86, from OldUnreal-UnrealPatch227k-Windows.zip; scripts/fetch-deps.sh extracts it): the reference
# of the 227 device (tests/native/softdrv227_*_test.py).
DLL_227 = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'third_party', 'oldunreal-227k', 'patch-windows', 'System',
                       'SoftDrv.dll')
# The C runtime's CPU feature flags of each DLL (see Oracle.__init__); 227's float helpers need no patch (its __isa_available, 0 here,
# selects the x87 paths).
CRT_FLAGS = {DEFAULT_DLL: 0x1003e550}

STACK_BASE, STACK_SIZE = 0x00800000, 0x00100000
RETURN_ADDR = 0x00700000            # a call returns here; emulation stops when EIP reaches it
SCRATCH_BASE, SCRATCH_SIZE = 0x30000000, 0x04000000   # test buffers (frame buffer, textures, span lists)
IMPORT_BASE, IMPORT_SIZE = 0x50000000, 0x00100000     # one 16-byte slot per imported symbol
GDT_BASE = 0x00500000
FS_BASE = 0x00600000                                  # the thread information block (fs:[0] is the exception list head)
FLOAT_THUNK, FLOAT_CELL = IMPORT_BASE + 0x80000, IMPORT_BASE + 0x80100   # `fld qword [cell]; ret`: how a hook returns a double


class Oracle:
    def __init__(self, dll_path=DEFAULT_DLL):
        crt_flags = CRT_FLAGS.get(dll_path)
        self.pe = pefile.PE(dll_path)
        self.base = self.pe.OPTIONAL_HEADER.ImageBase
        self.image_size = (self.pe.OPTIONAL_HEADER.SizeOfImage + 0xFFF) & ~0xFFF
        self.uc = Uc(UC_ARCH_X86, UC_MODE_32)
        self.uc.mem_map(self.base, self.image_size)
        self.uc.mem_write(self.base, self.pe.header[:self.pe.OPTIONAL_HEADER.SizeOfHeaders])
        for s in self.pe.sections:
            self.uc.mem_write(self.base + s.VirtualAddress, s.get_data()[:max(s.Misc_VirtualSize, s.SizeOfRawData)])
        self.uc.mem_map(STACK_BASE, STACK_SIZE)
        self.uc.mem_map(RETURN_ADDR & ~0xFFF, 0x1000)
        self.uc.mem_map(SCRATCH_BASE, SCRATCH_SIZE)
        self.uc.mem_map(IMPORT_BASE, IMPORT_SIZE)
        self.imports = {}          # slot address -> 'Engine.dll!?GIsMMX@@3HA'
        self.hooks = {}            # slot address -> handler
        self._bind_imports()
        self._setup_fs()
        self.uc.reg_write(UC_X86_REG_FPCW, 0x027F)       # Windows' default x87 control word: 53-bit precision, round to nearest
        # The C runtime's CPU feature flags (normally set at DLL start-up): bit 0x20 makes its float-to-int helper (0x10024d90) take
        # the SSE path instead of AVX-512, which the emulator lacks.
        if crt_flags:
            self.write(crt_flags, bytes([self.read(crt_flags, 1)[0] | 0x20]))
        self._next_slot = IMPORT_BASE + 0x70000        # stand-in functions that are not imports (make_function)
        self.write(FLOAT_THUNK, b'\xDD\x05' + struct.pack('<I', FLOAT_CELL) + b'\xC3')
        self._scratch_top = SCRATCH_BASE
        self.uc.hook_add(UC_HOOK_MEM_READ_UNMAPPED | UC_HOOK_MEM_WRITE_UNMAPPED, self._on_unmapped)
        self.uc.hook_add(UC_HOOK_CODE, self._on_code)

    # -- memory -------------------------------------------------------------------------------------------------------
    def read(self, addr, n):
        return bytes(self.uc.mem_read(addr, n))

    def write(self, addr, data):
        self.uc.mem_write(addr, bytes(data))

    def read32(self, addr):
        return struct.unpack('<I', self.read(addr, 4))[0]

    def write32(self, addr, value):
        self.write(addr, struct.pack('<I', value & 0xFFFFFFFF))

    def alloc(self, size, align=16):
        """Reserve `size` bytes of scratch memory and return its (guest) address."""
        self._scratch_top = (self._scratch_top + align - 1) & ~(align - 1)
        addr = self._scratch_top
        self._scratch_top += size
        if self._scratch_top > SCRATCH_BASE + SCRATCH_SIZE:
            raise MemoryError('oracle scratch memory exhausted')
        return addr

    def reset_scratch(self):
        self._scratch_top = SCRATCH_BASE

    # -- calls --------------------------------------------------------------------------------------------------------
    def call(self, addr, args=(), this=None, max_insns=50_000_000):
        """Call a routine (cdecl, or thiscall with ECX=this; the original's callee pops its own stack args, which does not
        matter here because every call starts from a fresh stack pointer). Returns EAX."""
        sp = STACK_BASE + STACK_SIZE - 0x1000
        for a in reversed(list(args)):
            sp -= 4
            self.write32(sp, a)
        sp -= 4
        self.write32(sp, RETURN_ADDR)
        self.uc.reg_write(UC_X86_REG_ESP, sp)
        if this is not None:
            self.uc.reg_write(UC_X86_REG_ECX, this)
        self._insn_budget = max_insns
        try:
            self.uc.emu_start(addr, RETURN_ADDR)
        except UcError as e:
            raise RuntimeError('emulation failed at EIP=0x%08x: %s' % (self.uc.reg_read(UC_X86_REG_EIP), e)) from e
        return self.uc.reg_read(UC_X86_REG_EAX)

    # -- internals ----------------------------------------------------------------------------------------------------
    def _bind_imports(self):
        """Point every IAT entry at its own slot. A data import (GIsMMX, GIsEditor, ...) then reads as a variable in the slot
        (zero until set with set_import_var); executing a function import stops the run with its name."""
        slot = IMPORT_BASE
        for entry in getattr(self.pe, 'DIRECTORY_ENTRY_IMPORT', []):
            for imp in entry.imports:
                name = imp.name.decode() if imp.name else 'ord%d' % imp.ordinal
                self.imports[slot] = '%s!%s' % (entry.dll.decode(), name)
                self.write32(imp.address, slot)       # imp.address is the IAT entry's virtual address
                slot += 16

    def _setup_fs(self):
        """A GDT with one ring-3 data segment based at FS_BASE, loaded into FS."""
        self.uc.mem_map(FS_BASE, 0x1000)
        self.uc.mem_map(GDT_BASE, 0x1000)
        def descriptor(base, limit, access, flags):
            return struct.pack('<HHBBBB', limit & 0xFFFF, base & 0xFFFF, (base >> 16) & 0xFF, access,
                               ((flags & 0xF) << 4) | ((limit >> 16) & 0xF), (base >> 24) & 0xFF)
        self.write(GDT_BASE, descriptor(0, 0, 0, 0) + descriptor(0, 0xFFFFF, 0x9B, 0xC) + descriptor(0, 0xFFFFF, 0x93, 0xC)
                   + descriptor(FS_BASE, 0xFFF, 0x93, 0x4))
        self.uc.reg_write(UC_X86_REG_GDTR, (0, GDT_BASE, 32 - 1, 0))
        self.uc.reg_write(UC_X86_REG_CS, 1 << 3)          # flat code and data (ring 0, as the emulator runs); FS on its own descriptor
        for reg in (UC_X86_REG_SS, UC_X86_REG_DS, UC_X86_REG_ES):
            self.uc.reg_write(reg, 2 << 3)
        self.uc.reg_write(UC_X86_REG_FS, 3 << 3)

    def hook_import(self, name_part, handler, pops=0):
        """Stand in for the imported function whose name contains `name_part`. The handler is called as handler(oracle, ecx, args)
        with the 32-bit stack words after the return address, and returns EAX (an int), or a float for a function that returns a
        double in ST0 (cdecl). `pops` is the number of argument bytes a stdcall/thiscall callee pops (0 for cdecl)."""
        hits = [a for a, n in self.imports.items() if name_part in n]
        if len(hits) != 1:
            raise KeyError('%r matches %d imports' % (name_part, len(hits)))
        self.hooks[hits[0]] = (handler, pops)

    def make_function(self, handler, pops=0, name='stand-in'):
        """A callable address (for a vtable entry, say) that runs `handler` like a hooked import (see hook_import)."""
        slot = self._next_slot; self._next_slot += 16
        self.imports[slot] = name; self.hooks[slot] = (handler, pops)
        return slot

    def set_import_var(self, name_part, value):
        """Set the 32-bit data import whose name contains `name_part` (e.g. 'GIsMMX')."""
        hits = [a for a, n in self.imports.items() if name_part in n]
        if len(hits) != 1:
            raise KeyError('%r matches %d imports' % (name_part, len(hits)))
        self.write32(hits[0], value)

    def _on_code(self, uc, address, size, user):
        if IMPORT_BASE <= address < IMPORT_BASE + IMPORT_SIZE:
            if address == FLOAT_THUNK or address == FLOAT_THUNK + 6:
                return                                  # the return thunk of a float-returning hook
            slot = address & ~0xF
            if slot not in self.hooks:
                uc.emu_stop()
                raise RuntimeError('call into import %s' % self.imports.get(slot, hex(address)))
            handler, pops = self.hooks[slot]
            sp = uc.reg_read(UC_X86_REG_ESP)
            args = [self.read32(sp + 4 + 4 * i) for i in range(10)]
            result = handler(self, uc.reg_read(UC_X86_REG_ECX), args)
            if isinstance(result, float):               # double in ST0: let the thunk load it and return
                self.write(FLOAT_CELL, struct.pack('<d', result))
                uc.reg_write(UC_X86_REG_EIP, FLOAT_THUNK)
            else:
                uc.reg_write(UC_X86_REG_EAX, (result or 0) & 0xFFFFFFFF)
                uc.reg_write(UC_X86_REG_ESP, sp + 4 + pops)
                uc.reg_write(UC_X86_REG_EIP, self.read32(sp))
            return
        self._insn_budget -= 1
        if self._insn_budget < 0:
            uc.emu_stop()
            raise RuntimeError('instruction budget exhausted at 0x%08x' % address)

    def _on_unmapped(self, uc, access, address, size, value, user):
        raise RuntimeError('unmapped access at 0x%08x (EIP=0x%08x)' % (address, uc.reg_read(UC_X86_REG_EIP)))


if __name__ == '__main__':
    o = Oracle(sys.argv[1] if len(sys.argv) > 1 else DEFAULT_DLL)
    print('image 0x%08x size 0x%x, %d imported symbols' % (o.base, o.image_size, len(o.imports)))
