#!/usr/bin/env python3
"""First frame of a FliTexture of a game package as an 8-bit PCX (a still for an #exec TEXTURE IMPORT that 469e cannot do).

    python3 -I tools/flic_still.py <game package> <texture name> <out.pcx>

The texture's FLIC data follows its stock UTexture part (convert_pkg.py `stock_texture_end`): float Length, float Rate,
ushort frames, width, height, x, int size, then the frames (src/native/DS9Native/DS9Flic.h decodes them the same way:
chunks COLOR_256 4, DELTA_FLC 7, DELTA_FLI 12, BYTE_RUN 15, COPY 16). Only the first frame is decoded here.
"""
import os, struct, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg
from convert_pkg import stock_texture_end


def flic_blob(p, name):
    for ex in p.exports:
        if ex['name'].lower() == name.lower() and p.class_name_of(ex['cls']) == 'FliTexture':
            end = stock_texture_end(p, ex)
            return bytes(p.data[end:ex['offset'] + ex['size']])
    return None


def first_frame(blob):
    frames, w, h = struct.unpack_from('<HHH', blob, 8); size = struct.unpack_from('<i', blob, 16)[0]
    data = blob[20:20 + size]; pix = bytearray(w * h); pal = [(0, 0, 0)] * 256
    fsize = struct.unpack_from('<i', data, 0)[0]
    if struct.unpack_from('<H', data, 4)[0] != 0xF1FA: raise ValueError('no frame chunk')
    chunks = struct.unpack_from('<H', data, 6)[0]; c = 16
    for _ in range(chunks):
        if c + 6 > len(data): break
        csize, ctype = struct.unpack_from('<iH', data, c); q = c + 6; qe = min(c + csize, len(data))
        if ctype == 4:                                   # COLOR_256 (packet count as a signed byte, as the original)
            packets = struct.unpack_from('<b', data, q)[0]; q += 2; i = 0
            for _ in range(max(packets, 0)):
                i += struct.unpack_from('<b', data, q)[0]; n = data[q + 1] or 256; q += 2
                for _ in range(n):
                    if 0 <= i < 256 and q + 3 <= qe: pal[i] = tuple(data[q:q + 3])
                    i += 1; q += 3
        elif ctype == 15:                                # BYTE_RUN
            for y in range(h):
                x = 0; packets = struct.unpack_from('<b', data, q)[0]; q += 1
                for _ in range(max(packets, 0)):
                    n = struct.unpack_from('<b', data, q)[0]; q += 1
                    if n < 0:
                        for k in range(-n):
                            if x < w: pix[y * w + x] = data[q]
                            x += 1; q += 1
                    else:
                        v = data[q]; q += 1
                        for k in range(n):
                            if x < w: pix[y * w + x] = v
                            x += 1
        elif ctype == 16:                                # COPY
            pix[:] = data[q:q + w * h].ljust(w * h, b'\0')
        if csize <= 0: break
        c += csize
    return w, h, bytes(pix), pal


def write_pcx(path, w, h, pix, pal):
    hdr = struct.pack('<BBBBHHHHHH', 10, 5, 1, 8, 0, 0, w - 1, h - 1, 72, 72) + bytes(48) + struct.pack('<BBHH', 0, 1, w + (w & 1), 1) + bytes(58)
    body = bytearray()
    bpl = w + (w & 1)
    for y in range(h):
        row = pix[y * w:(y + 1) * w] + (b'\0' if w & 1 else b''); x = 0
        while x < bpl:
            v = row[x]; n = 1
            while x + n < bpl and row[x + n] == v and n < 63: n += 1
            if n > 1 or v >= 0xC0: body += bytes((0xC0 | n, v))
            else: body.append(v)
            x += n
    open(path, 'wb').write(hdr + body + b'\x0c' + b''.join(bytes(c) for c in pal))


def still(gamepkg, name, out):
    p = gamepkg if isinstance(gamepkg, uepkg.Package) else uepkg.Package(gamepkg)
    blob = flic_blob(p, name)
    if not blob: return False
    w, h, pix, pal = first_frame(blob); write_pcx(out, w, h, pix, pal)
    return True


if __name__ == '__main__':
    if len(sys.argv) != 4: raise SystemExit(__doc__)
    if not still(sys.argv[1], sys.argv[2], sys.argv[3]): raise SystemExit(f'{sys.argv[2]}: no FliTexture with FLIC data in {sys.argv[1]}')
