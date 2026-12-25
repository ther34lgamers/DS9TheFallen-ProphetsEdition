#!/usr/bin/env python3
"""Make OldUnreal 469e's Engine library tolerate NAB's extra script variables on native classes (all platforms).

UGameEngine::Init and ::LoadMap verify that the UnrealScript size of ~109 native classes equals the C++ size and
raise "Engine C++/UnrealScript class size mismatch" (GError->Logf(...), which throws) otherwise. NAB adds variables
to GameInfo, PlayerPawn, PlayerReplicationInfo, Projectile, Weapon and locationid. That is safe for classes
without natively derived members (objects are allocated from the script size), but trips the check.

The patch finds every reference to the message string and replaces the *call* that raises the error with a no-op,
leaving all argument set-up alone (so it is also safe in relocatable Windows DLLs, where patching address-carrying
instructions would be corrupted by base relocations). The VERIFY lines that name the mismatching classes are still
logged. Supported: ELF x86-64 (Linux amd64), ELF aarch64 (Linux arm64), PE x86 (Windows 32-bit) and PE x64, and Mach-O
x86-64 and arm64, also universal (OldUnreal's macOS app: one statically linked executable that holds the Engine; every
slice is patched).

  patch_engine.py <Engine.so|Engine.dll|UnrealTournament> [--check | --revert]

Without a flag it patches (keeping <file>.orig); --check only reports the sites found. Needs `capstone`.
"""
import os, shutil, struct, sys
import capstone

MSG = "Engine C++/UnrealScript class size mismatch"


def macho_slices(d):
    """[(arch, file offset, size)] of a Mach-O file (thin or universal); [] for anything else."""
    if d[:4] == b"\xca\xfe\xba\xbe":
        n = struct.unpack_from(">I", d, 4)[0]; out = []
        for i in range(n):
            cpu, _, off, size, _ = struct.unpack_from(">iiIII", d, 8 + 20 * i)
            out.append(({0x01000007: "x86-64", 0x0100000C: "aarch64"}.get(cpu, hex(cpu)), off, size))
        return out
    if d[:4] == b"\xcf\xfa\xed\xfe":
        cpu = struct.unpack_from("<i", d, 4)[0]
        return [({0x01000007: "x86-64", 0x0100000C: "aarch64"}.get(cpu, hex(cpu)), 0, len(d))]
    return []


class Image:
    """Minimal ELF/PE/Mach-O reader: sections with (name, va, offset, size) and the machine type. For Mach-O one slice
    (data = the whole file, base and size its slice): offsets are the slice's, .text is __TEXT,__text."""
    def __init__(self, path, data=None, base=0, size=None, arch=None):
        self.path = path; whole = data if data is not None else open(path, "rb").read()
        self.slice_base = 0; self.d = d = whole
        self.secs = []
        if arch is not None:
            self.fmt = "mach-o"; self.slice_base = base; self.d = d = whole[base:base + size]; self.arch = arch
            if d[:4] != b"\xcf\xfa\xed\xfe": raise SystemExit("not a 64-bit Mach-O slice")
            ncmds = struct.unpack_from("<I", d, 16)[0]; o = 32
            for _ in range(ncmds):
                cmd, csize = struct.unpack_from("<II", d, o)
                if cmd == 0x19:                                             # LC_SEGMENT_64
                    nsect = struct.unpack_from("<I", d, o + 64)[0]
                    for k in range(nsect):
                        so = o + 72 + 80 * k
                        sect = d[so:so + 16].rstrip(b"\0").decode(); seg = d[so + 16:so + 32].rstrip(b"\0").decode()
                        addr, ssize, soff = struct.unpack_from("<QQI", d, so + 32)
                        name = ".text" if (seg, sect) == ("__TEXT", "__text") else seg + "," + sect
                        self.secs.append((name, addr, soff, ssize))
                o += csize
            return
        if d[:4] == b"\x7fELF":
            self.fmt = "elf"; self.bits = 64 if d[4] == 2 else 32
            if self.bits != 64: raise SystemExit("32-bit ELF is not supported")
            self.machine = struct.unpack_from("<H", d, 0x12)[0]            # 62 x86-64, 183 aarch64
            shoff, = struct.unpack_from("<Q", d, 0x28); ent, num, strx = struct.unpack_from("<HHH", d, 0x3A)
            raw = [struct.unpack_from("<IIQQQQ", d, shoff + i * ent) for i in range(num)]
            so = raw[strx][4]
            for nm, ty, fl, addr, off, size in raw:
                j = so + nm; self.secs.append((d[j:d.index(b"\0", j)].decode(), addr, off, size))
            self.arch = {62: "x86-64", 183: "aarch64"}.get(self.machine)
        elif d[:2] == b"MZ":
            self.fmt = "pe"; pe = struct.unpack_from("<I", d, 0x3C)[0]
            self.machine = struct.unpack_from("<H", d, pe + 4)[0]          # 0x14c x86, 0x8664 x64
            nsec = struct.unpack_from("<H", d, pe + 6)[0]; opt = struct.unpack_from("<H", d, pe + 20)[0]
            magic = struct.unpack_from("<H", d, pe + 24)[0]
            self.base = struct.unpack_from("<Q", d, pe + 24 + 24)[0] if magic == 0x20B else struct.unpack_from("<I", d, pe + 24 + 28)[0]
            sec = pe + 24 + opt
            for i in range(nsec):
                n, vs, va, rs, ro = struct.unpack_from("<8sIIII", d, sec + 40 * i)
                self.secs.append((n.rstrip(b"\0").decode(), self.base + va, ro, min(rs, vs) if vs else rs))
            self.arch = {0x14C: "x86", 0x8664: "x86-64"}.get(self.machine)
        else:
            raise SystemExit("not an ELF or PE file")
        if not self.arch: raise SystemExit(f"unsupported machine type {self.machine:#x}")

    def sec(self, name):
        return next(s for s in self.secs if s[0] == name)

    def off2va(self, off):
        for n, va, o, sz in self.secs:
            if o and o <= off < o + sz: return va + (off - o)

    def va2off(self, va):
        for n, a, o, sz in self.secs:
            if o and a <= va < a + sz: return o + (va - a)

    def find_message(self):
        # Linux wchar_t is 4 bytes, Windows 2
        for enc in ("utf-32-le", "utf-16-le"):
            i = self.d.find(MSG.encode(enc))
            if i >= 0: return self.off2va(i)
        raise SystemExit("message string not found (not a 469e Engine, or already different)")


def sites(img):
    """-> list of (file offset of the raising call, original bytes, replacement bytes)"""
    mva = img.find_message()
    name, tva, toff, tsz = img.sec(".text")
    code = img.d[toff:toff + tsz]
    out = []
    if img.arch == "x86":
        # byte-pattern search (linear disassembly of a whole x86 .text can desync on data-in-code)
        md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32)
        needle = b"\x68" + struct.pack("<I", mva & 0xFFFFFFFF); pos = -1
        while True:
            pos = code.find(needle, pos + 1)
            if pos < 0: break
            for c in md.disasm(code[pos:pos + 40], tva + pos):
                if is_site(img, c):
                    out.append((toff + (c.address - tva), bytes(c.bytes), None)); break
    elif img.arch == "x86-64":
        md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_64)
        md.skipdata = img.fmt == "mach-o"            # (clang's __text has bytes capstone cannot decode: go on past them)
        ins = list(md.disasm(code, tva))
        for k, i in enumerate(ins):
            if not (i.mnemonic == "lea" and "rip" in i.op_str): continue
            tail = i.op_str.split("rip")[1].strip(" ]").replace(" ", "")
            disp = int(tail[1:], 16) * (1 if tail[0] == "+" else -1)
            if i.address + i.size + disp != mva: continue
            for c in ins[k + 1:k + 9]:                               # the Logf call that raises the error
                if is_site(img, c):
                    out.append((toff + (c.address - tva), bytes(c.bytes), None)); break
    elif img.arch == "aarch64":
        md = capstone.Cs(capstone.CS_ARCH_ARM64, capstone.CS_MODE_ARM)
        ins = list(md.disasm(code, tva))
        for k in range(len(ins) - 1):
            a, b = ins[k], ins[k + 1]
            if a.mnemonic == "adrp" and b.mnemonic == "add":
                reg = a.op_str.split(",")[0]
                if b.op_str.startswith(f"{reg}, {reg}, #") and \
                        int(a.op_str.split("#")[1], 16) + int(b.op_str.split("#")[1], 16) == mva:
                    for c in ins[k + 2:k + 8]:
                        if is_site(img, c):
                            out.append((toff + (c.address - tva), bytes(c.bytes), None)); break
    # replacement: a no-op of the same length
    return [(o, orig, nop_for(img, len(orig))) for o, orig, _ in out]


def nop_for(img, n):
    if img.arch == "aarch64": return bytes.fromhex("1f2003d5")
    return {2: b"\x66\x90", 3: b"\x0f\x1f\x00", 5: b"\x0f\x1f\x44\x00\x00", 6: b"\x0f\x1f\x44\x00\x00\x90",
            7: b"\x0f\x1f\x80\x00\x00\x00\x00"}.get(n, b"\x90" * n)


def is_site(img, c):
    """The raising call, or this patch's no-op in its place (an already patched file: the call's bytes are then in .orig)."""
    if c.mnemonic in ("call", "bl"): return True
    return c.mnemonic == "nop" and bytes(c.bytes) == nop_for(img, c.size)


def main(a):
    if not a or a[0].startswith("-"): print(__doc__); return 2
    path = a[0]; whole = open(path, "rb").read()
    slices = macho_slices(whole)
    imgs = [Image(path, whole, b, n, arch) for arch, b, n in slices] if slices else [Image(path, whole)]
    plans = []
    for img in imgs:
        ss = sites(img); states = []
        for o, orig, nop in ss:   # (orig: the bytes found, so a patched site has orig == nop)
            states.append("patched" if orig == nop else "original")
        print(f"{path}: {img.fmt} {img.arch}, {len(ss)} site(s): " + ", ".join(f"{o:#x} {s}" for (o, _, _), s in zip(ss, states)))
        plans.append((img, ss, states))
    if "--check" in a: return 0 if all(ss for _, ss, _ in plans) else 1
    if not all(ss for _, ss, _ in plans): print("no sites found"); return 1
    d = bytearray(whole)
    if "--revert" in a:
        if not os.path.exists(path + ".orig"): print("no " + path + ".orig to revert from"); return 1
        keep = open(path + ".orig", "rb").read()
        if len(keep) != len(whole): print(path + ".orig has another size: refusing"); return 1
        for img, ss, _ in plans:
            for (o, orig, nop) in ss: d[img.slice_base + o:img.slice_base + o + len(orig)] = keep[img.slice_base + o:img.slice_base + o + len(orig)]
    else:
        if all(s == "patched" for _, _, st in plans for s in st): print("already patched"); return 0
        if not os.path.exists(path + ".orig"): shutil.copy2(path, path + ".orig")
        for img, ss, _ in plans:
            for (o, orig, nop) in ss: d[img.slice_base + o:img.slice_base + o + len(nop)] = nop
    open(path, "wb").write(d); print("reverted" if "--revert" in a else "patched"); return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
