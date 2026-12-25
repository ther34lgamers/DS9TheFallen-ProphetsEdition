#!/usr/bin/env python3
"""Make a copy of a 32-bit Windows executable that also imports one function of another DLL (PE32).

  pe_add_import.py <in.exe> <out.exe> <Dll.dll> <Function>

The Windows build of DS9 The Fallen: DS9.exe is 469e's UnrealTournament.exe importing DS9Layout.dll!DS9LayoutAnchor, so the
loader maps the library (after Core.dll and Engine.dll, which it imports) before the game's main thread starts: the
library's constructors patch the engine before anything is loaded, as LD_PRELOAD does on Linux. The executable's own
code is not touched: a new section holds a copy of the import directory with one more entry. The bound-import table
(stale once the directory moves) and an Authenticode signature (no longer valid) are dropped.
"""
import struct, sys


def align(v, a): return (v + a - 1) // a * a


def main(src, dst, dll, func):
    d = bytearray(open(src, 'rb').read())
    pe = struct.unpack_from('<I', d, 0x3C)[0]
    if d[pe:pe + 4] != b'PE\0\0': raise SystemExit('not a PE file')
    machine, nsec = struct.unpack_from('<HH', d, pe + 4); optsz = struct.unpack_from('<H', d, pe + 20)[0]
    opt = pe + 24
    if struct.unpack_from('<H', d, opt)[0] != 0x10B: raise SystemExit('PE32 only (32-bit)')
    salign, falign = struct.unpack_from('<II', d, opt + 32)
    ndirs = struct.unpack_from('<I', d, opt + 92)[0]; dirs = opt + 96
    def dirent(i): return struct.unpack_from('<II', d, dirs + 8 * i)
    def setdir(i, rva, size): struct.pack_into('<II', d, dirs + 8 * i, rva, size)
    sect = opt + optsz
    secs = [struct.unpack_from('<8sIIIIIIHHI', d, sect + 40 * i) for i in range(nsec)]
    def rva2off(rva):
        for s in secs:
            va, rsz, roff = s[2], s[3], s[4]
            if va <= rva < va + max(s[1], rsz): return rva - va + roff
        raise SystemExit('RVA %#x outside the sections' % rva)
    first_raw = min(s[4] for s in secs if s[4])
    hdr_end = sect + 40 * (nsec + 1)
    if hdr_end > first_raw or any(d[sect + 40 * nsec:hdr_end]): raise SystemExit('no room for another section header')
    # the certificate (file offset, at the end): dropped, the section goes where it was
    cert_off, cert_size = dirent(4) if ndirs > 4 else (0, 0)
    if cert_off: del d[cert_off:]; setdir(4, 0, 0)
    imp_rva, imp_size = dirent(1)
    descs = []; o = rva2off(imp_rva)
    while True:
        e = bytes(d[o:o + 20]); o += 20
        if e == b'\0' * 20: break
        name = d[rva2off(struct.unpack_from('<I', e, 12)[0]):]; name = bytes(name[:name.index(0)]).decode()
        if name.lower() == dll.lower(): raise SystemExit(f'{src} already imports {dll}')
        descs.append(e)
    # the new section: descriptors (old + new + terminator), the new lookup and address tables, hint/name, dll name
    last = secs[-1]; va = align(last[2] + max(last[1], last[3]), salign)
    n = len(descs) + 2; body = bytearray(20 * n)
    ilt = len(body); body += b'\0' * 8
    iat = len(body); body += b'\0' * 8
    hint = len(body); body += b'\0\0' + func.encode() + b'\0'
    if len(body) % 2: body += b'\0'
    name = len(body); body += dll.encode() + b'\0'
    for i, e in enumerate(descs): body[20 * i:20 * i + 20] = e
    struct.pack_into('<IIIII', body, 20 * len(descs), va + ilt, 0, 0, va + name, va + iat)
    struct.pack_into('<I', body, ilt, va + hint); struct.pack_into('<I', body, iat, va + hint)
    raw = align(len(body), falign); body += b'\0' * (raw - len(body))
    roff = align(len(d), falign); d += b'\0' * (roff - len(d)); d += body
    struct.pack_into('<8sIIIIIIHHI', d, sect + 40 * nsec, b'.ds9imp', len(body), va, raw, roff, 0, 0, 0, 0,
                     0x40 | 0x40000000 | 0x80000000)          # initialized data, read, write (the loader fills the table)
    struct.pack_into('<H', d, pe + 6, nsec + 1)
    struct.pack_into('<I', d, opt + 56, align(va + len(body), salign))      # SizeOfImage
    setdir(1, va, 20 * n)
    if ndirs > 11: setdir(11, 0, 0)                                          # bound imports
    struct.pack_into('<I', d, opt + 64, 0)                                   # checksum (not checked for executables)
    open(dst, 'wb').write(d)
    print(f'{dst}: imports {dll}!{func} ({len(descs)} other DLLs)')


if __name__ == '__main__':
    if len(sys.argv) != 5: raise SystemExit(__doc__)
    main(*sys.argv[1:])
