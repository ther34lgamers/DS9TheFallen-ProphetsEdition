#!/usr/bin/env python3
"""Run routines of a game's original 32-bit UE1 modules (Core.dll, Engine.dll, ...) in the Unicorn CPU emulator.

The modules are mapped at their preferred bases and linked to each other, so a routine in Engine.dll that calls FArray::Realloc
or operator<<(FArchive&,FCompactIndex&) runs Core's real code. Imports from anything not loaded (MSVCRT, KERNEL32, ...) go to
16-byte slots; calling one stops the run with its name unless a Python stand-in is registered (`hook_import`). Any address can
be intercepted the same way (`hook_addr`), which is how a caller skips a routine it handles itself (for example
UObject::Serialize, whose tagged properties are easier to parse in Python).

Provided: a heap behind Core's GMalloc (Malloc/Realloc/Free; `alloc` for direct use), GLazyLoad = 0 (lazy arrays load at once),
a few C runtime functions, and `FakeArchive`, an FArchive whose virtuals read from a byte buffer with absolute positions and
record every read (position, size, caller), which is the field trace of a serializer.

No module start-up code runs: globals keep their file values unless a caller sets them. Never run code from untrusted modules
outside the emulator; nothing here executes on the host.

    emu = Emu([core_dll, engine_dll])
    ar = FakeArchive(emu, package_bytes, version=73)
    obj = emu.alloc(0x400); emu.call(emu.sym('??0UMesh@@QAE@XZ'), this=obj)
    emu.call(emu.sym('?Serialize@UMesh@@UAEXAAVFArchive@@@Z'), this=obj, args=[ar.addr])

Needs `unicorn` and `pefile` (build/venv-re: `python3 -m venv build/venv-re && build/venv-re/bin/pip install unicorn pefile`).
"""
import os
import struct

import pefile
from unicorn import (UC_ARCH_X86, UC_HOOK_CODE, UC_HOOK_MEM_READ_UNMAPPED, UC_HOOK_MEM_WRITE_UNMAPPED,
                     UC_HOOK_MEM_FETCH_UNMAPPED, UC_MODE_32, Uc, UcError)
from unicorn.x86_const import (UC_X86_REG_EAX, UC_X86_REG_ECX, UC_X86_REG_EIP, UC_X86_REG_ESP, UC_X86_REG_FS,
                               UC_X86_REG_GDTR, UC_X86_REG_SS, UC_X86_REG_DS, UC_X86_REG_ES, UC_X86_REG_CS, UC_X86_REG_FPCW)

STACK_BASE, STACK_SIZE = 0x00800000, 0x00200000
RETURN_ADDR = 0x00700000
HEAP_BASE, HEAP_SIZE = 0x30000000, 0x20000000
SLOT_BASE, SLOT_SIZE = 0x60000000, 0x00100000
CODE_BASE, CODE_SIZE = 0x68000000, 0x00100000          # native x86 stand-ins (native_import)
# _ftol: ST0 truncated to a 64-bit integer in EDX:EAX, ST0 popped (MSVC's float-to-integer helper)
FTOL = bytes.fromhex('83EC0C' 'D93C24' '668B0424' '660D000C' '6689442402' 'D96C2402' 'DF7C2404' 'D92C24'
                     '8B442404' '8B542408' '83C40C' 'C3')
GDT_BASE, FS_BASE = 0x00500000, 0x00600000


class EmuError(RuntimeError):
    pass


class TailCall:
    """Returned by a hook: continue in `addr` (with ECX = `ecx` if given) as if the caller had called it, so it returns straight
    to the caller. Use it instead of Emu.call inside a hook: a nested call would start on the outer call's stack."""
    def __init__(self, addr, ecx=None):
        self.addr, self.ecx = addr, ecx


class Module:
    def __init__(self, path):
        self.path = path; self.name = os.path.basename(path).lower()
        self.pe = pefile.PE(path, fast_load=False)
        self.base = self.pe.OPTIONAL_HEADER.ImageBase
        self.size = (self.pe.OPTIONAL_HEADER.SizeOfImage + 0xFFF) & ~0xFFF
        self.exports = {}; self.ordinals = {}
        for e in getattr(self.pe, 'DIRECTORY_ENTRY_EXPORT', None).symbols if hasattr(self.pe, 'DIRECTORY_ENTRY_EXPORT') else []:
            addr = self.base + e.address
            if e.name: self.exports[e.name.decode('latin-1')] = addr
            self.ordinals[e.ordinal] = addr


class Emu:
    def __init__(self, paths):
        self.uc = Uc(UC_ARCH_X86, UC_MODE_32)
        self.modules = [Module(p) for p in paths]
        spans = sorted((m.base, m.base + m.size, m.name) for m in self.modules)
        for (a0, a1, n0), (b0, b1, n1) in zip(spans, spans[1:]):
            if b0 < a1: raise EmuError(f'{n0} and {n1} overlap at their preferred bases (relocation is not implemented)')
        for m in self.modules:
            self.uc.mem_map(m.base, m.size)
            self.uc.mem_write(m.base, m.pe.header[:m.pe.OPTIONAL_HEADER.SizeOfHeaders])
            for s in m.pe.sections:
                self.uc.mem_write(m.base + s.VirtualAddress, s.get_data()[:max(s.Misc_VirtualSize, s.SizeOfRawData)])
        for base, size in ((STACK_BASE, STACK_SIZE), (RETURN_ADDR & ~0xFFF, 0x1000), (HEAP_BASE, HEAP_SIZE), (SLOT_BASE, SLOT_SIZE),
                           (CODE_BASE, CODE_SIZE)):
            self.uc.mem_map(base, size)
        self.slots = {}; self.hooks = {}; self._next_slot = SLOT_BASE; self._next_code = CODE_BASE; self.native = set()
        self._float_cell = SLOT_BASE + SLOT_SIZE - 0x100; self._float_thunk = SLOT_BASE + SLOT_SIZE - 0x80
        self._heap_top = HEAP_BASE; self._blocks = {}
        self._link()
        self.write(self._float_thunk, b'\xDD\x05' + struct.pack('<I', self._float_cell) + b'\xC3')   # fld qword [cell]; ret
        self.native.add(self._float_thunk & ~0xF)                # executable code in the slot area, not an import
        self._setup_fs()
        self.uc.reg_write(UC_X86_REG_FPCW, 0x027F)
        self.uc.hook_add(UC_HOOK_MEM_READ_UNMAPPED | UC_HOOK_MEM_WRITE_UNMAPPED | UC_HOOK_MEM_FETCH_UNMAPPED, self._on_unmapped)
        self.uc.hook_add(UC_HOOK_CODE, self._on_code)
        self.history = None                     # set to a collections.deque(maxlen=N) to record the last N instruction addresses
        self._install_runtime()

    # -- memory --------------------------------------------------------------------------------------------------------
    def read(self, a, n): return bytes(self.uc.mem_read(a, n))
    def write(self, a, data): self.uc.mem_write(a, bytes(data))
    def r32(self, a): return struct.unpack('<I', self.read(a, 4))[0]
    def w32(self, a, v): self.write(a, struct.pack('<I', v & 0xFFFFFFFF))
    def cstr(self, a, limit=4096):
        """NUL-terminated string at a (read in small chunks, so a string near the end of a mapping is fine)."""
        out = b''
        while len(out) < limit:
            n = min(256, limit - len(out), 0x1000 - ((a + len(out)) & 0xFFF))
            chunk = self.read(a + len(out), n)
            k = chunk.find(0)
            if k >= 0: return (out + chunk[:k]).decode('latin-1')
            out += chunk
        return out.decode('latin-1')

    def alloc(self, size, align=16):
        """Zeroed heap block (also what GMalloc->Malloc returns)."""
        self._heap_top = (self._heap_top + align - 1) & ~(align - 1)
        a = self._heap_top; self._heap_top += max(size, 1)
        if self._heap_top > HEAP_BASE + HEAP_SIZE: raise EmuError('emulator heap exhausted')
        self._blocks[a] = size
        return a

    def reset_heap(self, mark):
        """Release every block allocated after `mark` (a value of `heap_mark()`); the memory is zeroed again."""
        top = self._heap_top
        if top > mark: self.write(mark, b'\0' * (top - mark))
        self._heap_top = mark; self._blocks = {a: s for a, s in self._blocks.items() if a < mark}

    def heap_mark(self): return self._heap_top

    # -- symbols and hooks ---------------------------------------------------------------------------------------------
    def sym(self, name):
        for m in self.modules:
            if name in m.exports: return m.exports[name]
        raise KeyError(name)

    def module(self, name):
        return next(m for m in self.modules if m.name == name.lower())

    def hook_addr(self, addr, handler, pops=0):
        """Replace the routine at `addr`: handler(emu, ecx, args) -> EAX; `pops` = argument bytes the callee pops."""
        self.hooks[addr] = (handler, pops)

    def hook_import(self, name_part, handler, pops=0, dll=None):
        hits = [a for a, (d, n) in self.slots.items() if name_part in n and (dll is None or d == dll.lower())]
        if not hits: raise KeyError(f'no unresolved import matches {name_part!r}')
        for a in hits: self.hooks[a] = (handler, pops)

    def native_import(self, name, code, dll=None):
        """Replace an unresolved import by native x86 code (for helpers a Python hook cannot express, such as _ftol, which
        works on the x87 stack). The import's slot jumps to the code."""
        hits = [a for a, (d, n) in self.slots.items() if n == name and (dll is None or d == dll.lower())]
        if not hits: return False
        addr = self._next_code; self._next_code += (len(code) + 15) & ~15; self.write(addr, code)
        for s in hits:
            self.write(s, b'\xE9' + struct.pack('<i', addr - (s + 5))); self.native.add(s)
        return True

    def slot_value(self, name_part):
        """Address of the slot of a data import (read/write it as a variable)."""
        hits = [a for a, (d, n) in self.slots.items() if name_part in n]
        if len(hits) != 1: raise KeyError(f'{name_part!r} matches {len(hits)} imports')
        return hits[0]

    # -- calls ---------------------------------------------------------------------------------------------------------
    def call(self, addr, args=(), this=None, max_insns=200_000_000):
        """Run a routine from a fresh stack (never from inside a hook: return TailCall there instead)."""
        sp = STACK_BASE + STACK_SIZE - 0x1000
        for a in reversed(list(args)):
            sp -= 4; self.w32(sp, a)
        sp -= 4; self.w32(sp, RETURN_ADDR)
        self.uc.reg_write(UC_X86_REG_ESP, sp)
        if this is not None: self.uc.reg_write(UC_X86_REG_ECX, this)
        self._budget = max_insns; self._error = None
        try:
            self.uc.emu_start(addr, RETURN_ADDR)
        except UcError as e:
            raise EmuError(f'emulation failed at EIP={self.uc.reg_read(UC_X86_REG_EIP):#010x}: {e}') from e
        if self._error: raise self._error
        return self.uc.reg_read(UC_X86_REG_EAX)

    def static_initialisers(self, module):
        """[(table slot address, routine address)] of a module's C++ static initialisers: the C runtime's table of routine
        pointers at the start of .data (zero padding between object files), which the DLL entry point would run. The emulator
        never runs the entry point, so statics with dynamic initialisers stay zero unless these are run."""
        m = self.module(module) if isinstance(module, str) else module
        text = next(x for x in m.pe.sections if x.Name.startswith(b'.text')); t0 = m.base + text.VirtualAddress; t1 = t0 + text.Misc_VirtualSize
        data = next(x for x in m.pe.sections if x.Name.startswith(b'.data')); a = m.base + data.VirtualAddress; end = a + data.SizeOfRawData
        out = []
        while a < end:
            v = self.r32(a)
            if t0 <= v < t1: out.append((a, v))
            elif v != 0: break
            a += 4
        return out

    def _plain_initialiser(self, addr, md, limit=600):
        """True if the routine at addr only stores constants: no call, no conditional branch, no indirect jump before its ret
        (direct jmp thunks are followed). Such a routine is safe to run whatever else is missing in the emulated process."""
        for _ in range(limit):
            ins = next(md.disasm(self.read(addr, 16), addr), None)
            if ins is None: return False
            if ins.mnemonic == 'jmp':
                if not ins.op_str.startswith('0x'): return False
                addr = int(ins.op_str, 16); continue
            if ins.mnemonic.startswith('ret'): return True
            if ins.mnemonic == 'call' or ins.mnemonic.startswith('j') or ins.mnemonic.startswith('loop'): return False
            addr += ins.size
        return False

    def run_plain_static_initialisers(self, modules=None):
        """Run every static initialiser that only stores constants (see _plain_initialiser), for the given modules (default:
        all). Returns {module name: (run, skipped)}. The skipped ones construct classes or register natives and need the
        object system; callers that need those set them up themselves. Needs capstone."""
        import capstone
        md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32); res = {}
        for m in (self.modules if modules is None else [self.module(x) for x in modules]):
            run = skipped = 0
            for _, routine in self.static_initialisers(m):
                if self._plain_initialiser(routine, md): self.call(routine); run += 1
                else: skipped += 1
            res[m.name] = (run, skipped)
        return res

    def symbolize(self, addr):
        """'module!nearest_export+offset' for an address in a loaded module."""
        for m in self.modules:
            if m.base <= addr < m.base + m.size:
                if not hasattr(m, '_sorted'):
                    m._sorted = sorted((a, n) for n, a in m.exports.items())
                import bisect
                k = bisect.bisect_right([a for a, _ in m._sorted], addr) - 1
                if k >= 0: return f'{m.name}!{m._sorted[k][1]}+{addr - m._sorted[k][0]:#x}'
                return f'{m.name}+{addr - m.base:#x}'
        return hex(addr)

    def call_target(self, ret):
        """For a return address: the target of the direct call before it, named if it is (or jumps to) an export."""
        try:
            b = self.read(ret - 5, 5)
            if b[0] != 0xE8: return None
            tgt = (ret + struct.unpack('<i', b[1:])[0]) & 0xFFFFFFFF
        except Exception:
            return None
        names = {a: n for m in self.modules for n, a in m.exports.items()}
        if tgt in names: return f'{tgt:#x} {names[tgt]}'
        try:
            j = self.read(tgt, 5)
            if j[0] == 0xE9:
                t2 = (tgt + 5 + struct.unpack('<i', j[1:])[0]) & 0xFFFFFFFF
                return f'{t2:#x} {names.get(t2, "")}'
        except Exception:
            pass
        return f'{tgt:#x}'

    def backtrace(self, depth=12):
        """Return addresses along the EBP chain (valid where the code keeps frame pointers)."""
        from unicorn.x86_const import UC_X86_REG_EBP
        out = [self.uc.reg_read(UC_X86_REG_EIP)]; bp = self.uc.reg_read(UC_X86_REG_EBP)
        for _ in range(depth):
            try: ret = self.r32(bp + 4); bp = self.r32(bp)
            except Exception: break
            if not ret or ret == RETURN_ADDR: break
            out.append(ret)
        return out

    def caller(self):
        """Return address of the routine a hook is running for (call site + 5)."""
        return self.r32(self.uc.reg_read(UC_X86_REG_ESP))

    # -- internals -----------------------------------------------------------------------------------------------------
    def _slot(self, dll, name):
        a = self._next_slot; self._next_slot += 16; self.slots[a] = (dll, name); return a

    def _link(self):
        by_name = {m.name: m for m in self.modules}
        for m in self.modules:
            for entry in getattr(m.pe, 'DIRECTORY_ENTRY_IMPORT', []):
                dll = entry.dll.decode().lower(); target = by_name.get(dll)
                for imp in entry.imports:
                    name = imp.name.decode('latin-1') if imp.name else f'ord{imp.ordinal}'
                    addr = None
                    if target is not None:
                        addr = target.exports.get(name) if imp.name else target.ordinals.get(imp.ordinal)
                    if addr is None: addr = self._slot(dll, name)
                    self.w32(imp.address, addr)

    def _setup_fs(self):
        self.uc.mem_map(FS_BASE, 0x1000); self.uc.mem_map(GDT_BASE, 0x1000)
        def desc(base, limit, access, flags):
            return struct.pack('<HHBBBB', limit & 0xFFFF, base & 0xFFFF, (base >> 16) & 0xFF, access,
                               ((flags & 0xF) << 4) | ((limit >> 16) & 0xF), (base >> 24) & 0xFF)
        self.write(GDT_BASE, desc(0, 0, 0, 0) + desc(0, 0xFFFFF, 0x9B, 0xC) + desc(0, 0xFFFFF, 0x93, 0xC) + desc(FS_BASE, 0xFFF, 0x93, 0x4))
        self.uc.reg_write(UC_X86_REG_GDTR, (0, GDT_BASE, 31, 0))
        self.uc.reg_write(UC_X86_REG_CS, 8)
        for r in (UC_X86_REG_SS, UC_X86_REG_DS, UC_X86_REG_ES): self.uc.reg_write(r, 16)
        self.uc.reg_write(UC_X86_REG_FS, 24)
        self.w32(FS_BASE, 0xFFFFFFFF)                       # empty SEH chain

    def make_vtable(self, handlers):
        """A vtable whose slots call Python: handlers = [(handler, pops) or None, ...]. Returns its address."""
        vt = self.alloc(4 * len(handlers))
        for i, h in enumerate(handlers):
            a = self._slot('<vtable>', f'slot{i}')
            if h: self.hooks[a] = h
            self.w32(vt + 4 * i, a)
        return vt

    def _install_runtime(self):
        # GMalloc: an FMalloc whose Malloc/Realloc/Free run here
        def malloc(e, ecx, a): return e.alloc(a[0])
        def free(e, ecx, a): return 0
        def realloc(e, ecx, a):
            old, size = a[0], a[1]
            if size == 0: return 0
            new = e.alloc(size)
            if old: e.write(new, e.read(old, min(size, e._blocks.get(old, size))))
            return new
        noop = (lambda e, ecx, a: 0)
        vt = self.make_vtable([(malloc, 8), (realloc, 12), (free, 4), (noop, 0), (noop, 0), (noop, 0), (noop, 0), (noop, 0)])
        fm = self.alloc(8); self.w32(fm, vt)
        for m in self.modules:
            if '?GMalloc@@3PAVFMalloc@@A' in m.exports: self.w32(m.exports['?GMalloc@@3PAVFMalloc@@A'], fm)
            if '?GLazyLoad@@3HA' in m.exports: self.w32(m.exports['?GLazyLoad@@3HA'], 0)
        crt = {
            'memcpy': lambda e, ecx, a: (e.write(a[0], e.read(a[1], a[2])) if a[2] else None, a[0])[1],
            'memmove': lambda e, ecx, a: (e.write(a[0], e.read(a[1], a[2])) if a[2] else None, a[0])[1],
            'memset': lambda e, ecx, a: (e.write(a[0], bytes([a[1] & 0xFF]) * a[2]) if a[2] else None, a[0])[1],
            'memcmp': lambda e, ecx, a: (lambda x, y: (x > y) - (x < y))(e.read(a[0], a[2]), e.read(a[1], a[2])),
            'strlen': lambda e, ecx, a: len(e.cstr(a[0], 1 << 16)),
            'strcpy': lambda e, ecx, a: (e.write(a[0], e.read(a[1], len(e.cstr(a[1], 1 << 16)) + 1)), a[0])[1],
            'malloc': lambda e, ecx, a: e.alloc(a[0]),
            'free': lambda e, ecx, a: 0,
            '_strnset': lambda e, ecx, a: (e.write(a[0], bytes([a[1] & 0xFF]) * min(a[2], len(e.cstr(a[0], 1 << 16)))), a[0])[1],
            'vsprintf': lambda e, ecx, a: e._vsprintf(a[0], a[1], a[2]),
            '_vsnprintf': lambda e, ecx, a: e._vsprintf(a[0], a[2], a[3], a[1]),
            'sprintf': lambda e, ecx, a: e._vsprintf(a[0], a[1], e.uc.reg_read(UC_X86_REG_ESP) + 12),
            'strcmp': lambda e, ecx, a: e._cmp(e.cstr(a[0], 1 << 16), e.cstr(a[1], 1 << 16)),
            'strncmp': lambda e, ecx, a: e._cmp(e.cstr(a[0], 1 << 16)[:a[2]], e.cstr(a[1], 1 << 16)[:a[2]]),
            '_stricmp': lambda e, ecx, a: e._cmp(e.cstr(a[0], 1 << 16).lower(), e.cstr(a[1], 1 << 16).lower()),
            '_strnicmp': lambda e, ecx, a: e._cmp(e.cstr(a[0], 1 << 16)[:a[2]].lower(), e.cstr(a[1], 1 << 16)[:a[2]].lower()),
            'strncpy': lambda e, ecx, a: (e.write(a[0], (e.cstr(a[1], a[2]).encode('latin-1') + b'\0' * a[2])[:a[2]]), a[0])[1],
            'strcat': lambda e, ecx, a: (e.write(a[0] + len(e.cstr(a[0], 1 << 16)), e.cstr(a[1], 1 << 16).encode('latin-1') + b'\0'), a[0])[1],
            'strchr': lambda e, ecx, a: (lambda s, i: a[0] + i if i >= 0 else 0)(e.cstr(a[0], 1 << 16), e.cstr(a[0], 1 << 16).find(chr(a[1] & 0xFF))),
            'strstr': lambda e, ecx, a: (lambda i: a[0] + i if i >= 0 else 0)(e.cstr(a[0], 1 << 16).find(e.cstr(a[1], 1 << 16))),
            'toupper': lambda e, ecx, a: ord(chr(a[0] & 0xFF).upper()) if a[0] < 256 else a[0],
            'tolower': lambda e, ecx, a: ord(chr(a[0] & 0xFF).lower()) if a[0] < 256 else a[0],
            'atoi': lambda e, ecx, a: int((__import__('re').match(r'\s*[-+]?\d*', e.cstr(a[0])).group(0).strip() or '0')),
            'sqrt': lambda e, ecx, a: __import__('math').sqrt(e._dbl(a, 0)),
            'sin': lambda e, ecx, a: __import__('math').sin(e._dbl(a, 0)),
            'cos': lambda e, ecx, a: __import__('math').cos(e._dbl(a, 0)),
            'tan': lambda e, ecx, a: __import__('math').tan(e._dbl(a, 0)),
            'acos': lambda e, ecx, a: __import__('math').acos(max(-1.0, min(1.0, e._dbl(a, 0)))),
            'asin': lambda e, ecx, a: __import__('math').asin(max(-1.0, min(1.0, e._dbl(a, 0)))),
            'atan': lambda e, ecx, a: __import__('math').atan(e._dbl(a, 0)),
            'atan2': lambda e, ecx, a: __import__('math').atan2(e._dbl(a, 0), e._dbl(a, 2)),
            'floor': lambda e, ecx, a: float(__import__('math').floor(e._dbl(a, 0))),
            'ceil': lambda e, ecx, a: float(__import__('math').ceil(e._dbl(a, 0))),
            'fmod': lambda e, ecx, a: __import__('math').fmod(e._dbl(a, 0), e._dbl(a, 2)),
            'pow': lambda e, ecx, a: __import__('math').pow(e._dbl(a, 0), e._dbl(a, 2)),
            'exp': lambda e, ecx, a: __import__('math').exp(e._dbl(a, 0)),
            'log': lambda e, ecx, a: __import__('math').log(e._dbl(a, 0)),
            'fabs': lambda e, ecx, a: abs(e._dbl(a, 0)),
            '??2@YAPAXI@Z': lambda e, ecx, a: e.alloc(a[0]),        # operator new
            '??3@YAXPAX@Z': lambda e, ecx, a: 0,                    # operator delete
        }
        for name, fn in crt.items():
            try: self.hook_import(name, fn, dll='msvcrt.dll') if not name.startswith('?') else self._hook_exact('msvcrt.dll', name, fn)
            except KeyError: pass
        try: self.hook_import('GetTickCount', lambda e, ecx, a: 0, dll='kernel32.dll')
        except KeyError: pass
        self.native_import('_ftol', FTOL, dll='msvcrt.dll')
        # type_info::name(): thiscall; return the decorated name stored at +8 (enough for code that uses it as a tag)
        self._hook_exact('msvcrt.dll', '?name@type_info@@QBEPBDXZ', lambda e, ecx, a: ecx + 8)

    @staticmethod
    def _cmp(x, y): return (x > y) - (x < y)

    @staticmethod
    def _dbl(args, i):
        """A double passed on the stack as two dwords starting at args[i]."""
        return struct.unpack('<d', struct.pack('<II', args[i], args[i + 1]))[0]

    def _vsprintf(self, out, fmt_addr, va, limit=None):
        """C vsprintf for the conversions UE1 code uses (%s %d %i %u %x %X %c %f %g %e %%, with flags/width/precision)."""
        import re
        fmt = self.cstr(fmt_addr, 4096); res = []; i = 0
        for m in re.finditer(r'%([-+ #0]*)(\*|\d+)?(?:\.(\*|\d+))?(h|l|ll|L)?([sdiuxXcfgeEGp%])', fmt):
            res.append(fmt[i:m.start()]); i = m.end()
            flags, width, prec, _, conv = m.groups()
            if width == '*': width = str(self.r32(va)); va += 4
            if prec == '*': prec = str(self.r32(va)); va += 4
            spec = '%' + (flags or '') + (width or '') + ('.' + prec if prec is not None else '')
            if conv == '%': res.append('%'); continue
            if conv in 'fgeEG':
                v = struct.unpack('<d', self.read(va, 8))[0]; va += 8; res.append((spec + conv) % v); continue
            raw = self.r32(va); va += 4
            if conv == 's': res.append((spec + 's') % (self.cstr(raw, 1 << 16) if raw else '(null)'))
            elif conv == 'c': res.append((spec + 'c') % chr(raw & 0xFF))
            elif conv in 'di': res.append((spec + 'd') % struct.unpack('<i', struct.pack('<I', raw))[0])
            elif conv == 'p': res.append('%08X' % raw)
            else: res.append((spec + conv) % raw)
        res.append(fmt[i:]); s = ''.join(res).encode('latin-1', 'replace')
        self.last_printf = s.decode('latin-1')
        if limit is not None and len(s) >= limit:
            self.write(out, s[:limit]); return -1
        self.write(out, s + b'\0'); return len(s)

    def _hook_exact(self, dll, name, fn, pops=0):
        hits = [a for a, (d, n) in self.slots.items() if n == name and d == dll]
        for a in hits: self.hooks[a] = (fn, pops)

    def _on_code(self, uc, address, size, user):
        if self.history is not None: self.history.append(address)
        h = self.hooks.get(address)
        if h is None:
            if SLOT_BASE <= address < SLOT_BASE + SLOT_SIZE and (address & ~0xF) not in self.native:
                dll, name = self.slots.get(address & ~0xF, ('?', hex(address)))
                self._error = EmuError(f'call into unhandled import {dll}!{name} (from {self.caller():#010x})'); uc.emu_stop()
                return
            self._budget -= 1
            if self._budget < 0:
                self._error = EmuError(f'instruction budget exhausted at {address:#010x}'); uc.emu_stop()
            return
        handler, pops = h
        sp = uc.reg_read(UC_X86_REG_ESP)
        args = [self.r32(sp + 4 + 4 * i) for i in range(8)]
        try:
            result = handler(self, uc.reg_read(UC_X86_REG_ECX), args)
        except Exception as e:                               # surface Python errors from hooks instead of losing them
            self._error = e if isinstance(e, EmuError) else EmuError(f'hook at {address:#010x} failed: {e!r}'); uc.emu_stop(); return
        if isinstance(result, TailCall):
            if result.ecx is not None: uc.reg_write(UC_X86_REG_ECX, result.ecx)
            uc.reg_write(UC_X86_REG_EIP, result.addr); return
        if isinstance(result, float):            # a double in ST0 (cdecl): the thunk loads it and returns to the caller
            self.write(self._float_cell, struct.pack('<d', result))
            uc.reg_write(UC_X86_REG_EIP, self._float_thunk); return
        uc.reg_write(UC_X86_REG_EAX, (result or 0) & 0xFFFFFFFF)
        uc.reg_write(UC_X86_REG_ESP, sp + 4 + pops)
        uc.reg_write(UC_X86_REG_EIP, self.r32(sp))

    def _on_unmapped(self, uc, access, address, size, value, user):
        self._error = EmuError(f'unmapped access at {address:#010x} (EIP={uc.reg_read(UC_X86_REG_EIP):#010x})')
        return False


class FakeArchive:
    """A loading FArchive over `data` (a whole package file; positions are absolute file offsets).

    Layout of the game's FArchive (The Fallen, engine 338): +4 ArVer, +8 ArNetVer, +0xc IsLoading, +0x10 IsSaving, +0x14 IsTrans,
    +0x18 IsPersistent, +0x1c ForEdit, +0x20 ForClient, +0x24 ForServer, +0x28 IsError, +0x2c (mode; 2 by default),
    +0x30 LibVersion (C3D library version; 0x7fffffff by default). Vtable: see VTABLE below (25 slots, 0x00..0x60).

    Create one per Emu and `reset` it for each read. `names` maps package name indices to strings for the trace; object references are read as compact indices and stored as
    NULL pointers (a routine that dereferences one fails visibly). Every read is appended to `trace` as
    (position, size, kind, caller, tag-stack); so are TagStart/TagEnd calls (size 0, kind 'tag+:<name>' / 'tag-'), which mark the
    record boundaries of tagged (C3D) data.
    """
    def __init__(self, emu, data, version=73, net_version=338, names=None, mode=2, lib_version=0x7FFFFFFF):
        self.emu, self.data, self.pos = emu, data, 0
        self.names = names or []; self.trace = []; self.tags = []; self.lazy = []; self.name_map = None
        e = emu
        def ser(e_, ecx, a):
            v, n = a[0], a[1]
            if n:
                if self.pos + n > len(self.data): raise EmuError(f'read past end of data ({self.pos}+{n})')
                e.write(v, self.data[self.pos:self.pos + n])
            self.trace.append((self.pos, n, 'bytes', e.caller(), tuple(self.tags))); self.pos += n
            return 0
        def ser_bits(e_, ecx, a):
            nbytes = (a[1] + 7) // 8; return ser(e_, ecx, [a[0], nbytes])
        def ser_int(e_, ecx, a):
            return ser(e_, ecx, [a[0], 4])
        def obj(e_, ecx, a):
            start = self.pos; idx = self._ci()
            e.w32(a[0], 0); self.trace.append((start, self.pos - start, f'object:{idx}', e.caller(), tuple(self.tags)))
            return ecx
        def name(e_, ecx, a):
            start = self.pos; idx = self._ci()
            e.w32(a[0], self.name_map(idx) if self.name_map else idx)
            label = self.names[idx] if 0 <= idx < len(self.names) else f'#{idx}'
            self.trace.append((start, self.pos - start, f'name:{label}', e.caller(), tuple(self.tags)))
            return ecx
        def tell(e_, ecx, a): return self.pos
        def total(e_, ecx, a): return len(self.data)
        def at_end(e_, ecx, a): return int(self.pos >= len(self.data))
        def seek(e_, ecx, a):
            self.trace.append((self.pos, 0, f'seek:{a[0]}', e.caller(), tuple(self.tags))); self.pos = a[0]; return 0
        def attach(e_, ecx, a): self.lazy.append(a[0]); return 0
        def tag_start(e_, ecx, a):
            name = self._c3dstring(a[0]); self.tags.append(name)
            self.trace.append((self.pos, 0, 'tag+:' + name, e.caller(), tuple(self.tags))); return 0
        def tag_end(e_, ecx, a):
            self.trace.append((self.pos, 0, 'tag-', e.caller(), tuple(self.tags)))
            if self.tags: self.tags.pop()
            return 0
        def tag(e_, ecx, a): return 0
        def get_lib(e_, ecx, a): return e.r32(self.addr + 0x30)
        def set_lib(e_, ecx, a):
            self.trace.append((self.pos, 0, f'setlibversion:{a[0]}', e.caller(), tuple(self.tags))); e.w32(self.addr + 0x30, a[0]); return 0
        nothing = lambda e_, ecx, a: 0
        VTABLE = [(nothing, 0), (ser, 8), (ser_bits, 8), (ser_int, 8), (nothing, 4), (nothing, 8), (obj, 4), (name, 4),
                  (nothing, 4), (nothing, 4), (tell, 0), (total, 0), (at_end, 0), (seek, 4), (attach, 4), (nothing, 8),
                  (nothing, 8), (nothing, 0), (nothing, 0), (nothing, 0), (tag_start, 4), (tag_end, 0), (tag, 4), (get_lib, 0),
                  (set_lib, 4)]
        self.vtable = e.make_vtable(VTABLE)
        self.addr = e.alloc(0x40)
        e.w32(self.addr, self.vtable)
        for off, val in ((4, version), (8, net_version), (0xc, 1), (0x18, 1), (0x2c, mode), (0x30, lib_version)):
            e.w32(self.addr + off, val)

    def reset(self, data, pos=0, version=None, names=None, lib_version=0x7FFFFFFF, mode=2):
        """Reuse this archive for another read (one archive per run: each one costs vtable slots)."""
        self.data, self.pos = data, pos; self.trace = []; self.tags = []; self.lazy = []
        if names is not None: self.names = names
        e = self.emu
        if version is not None: e.w32(self.addr + 4, version)
        e.w32(self.addr + 0x2c, mode); e.w32(self.addr + 0x30, lib_version); e.w32(self.addr + 0x28, 0)

    def _ci(self):
        d = self.data; p = self.pos; b = d[p]; p += 1
        neg = b & 0x80; v = b & 0x3F
        if b & 0x40:
            sh = 6
            while True:
                b = d[p]; p += 1; v |= (b & 0x7F) << sh; sh += 7
                if not b & 0x80: break
        self.pos = p
        return -v if neg else v

    def _c3dstring(self, addr):
        # C3DSTRING: first dword is the char* (observed); fall back to the address for the trace
        try:
            p = self.emu.r32(addr); return self.emu.cstr(p, 256) if p else ''
        except Exception:
            return f'@{addr:#x}'
