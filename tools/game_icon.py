#!/usr/bin/env python3
"""The game's own icon for the PC versions, taken from the player's DS9.exe as the Android app's launcher icon is (android_icon.py;
the icon is the game's artwork, so it is made at build time and never committed).

  game_icon.py png <DS9.exe> <out.png> [--size 256]    the largest image of DS9.exe's first icon group (32x32, 8-bit), scaled up
                                                        with nearest-neighbour (crisp pixels): the Linux release's DS9TheFallen.png
                                                        (the .desktop file's and the AppImage's icon)
  game_icon.py bmp <DS9.exe> <out.bmp>                  the same image unscaled, as a BMP: SDL's window icon on Linux (the library
                                                        loads it, DS9_WINDOW_ICON)
  game_icon.py pe <DS9.exe> <target.exe>                puts DS9.exe's icon images into another executable (the Windows version's
                                                        DS9.exe, made from 469e's UnrealTournament.exe): each RT_ICON image of the
                                                        target is overwritten in place by the game's image with the same id. 469e's
                                                        executable has the same icon group as the game's (group 128: 32x32 at 4 and
                                                        8 bits, ids 1 and 2), so the sizes match and the resource tables stay as they
                                                        are; any other layout is refused. Explorer, the taskbar and the window
                                                        (WinDrv loads the exe's icon) then show the game's icon.
"""
import os, struct, sys

here = os.path.dirname(os.path.abspath(__file__))
for d in (here, os.path.join(here, "..", "..", "nab", "tools")):          # android_icon.py: the flat release repo's tools/, or NAB's
    if os.path.isfile(os.path.join(d, "android_icon.py")): sys.path.insert(0, d); break
import android_icon as A

RT_ICON, RT_GROUP_ICON = 3, 14


def icon_offsets(data):
    """{(type, name): (file offset, size)} of a PE file's resources (first language of each), as android_icon.pe_resources reads them."""
    pe = struct.unpack_from("<I", data, 0x3C)[0]
    nsec, optsize = struct.unpack_from("<H", data, pe + 6)[0], struct.unpack_from("<H", data, pe + 20)[0]
    opt = pe + 24; magic = struct.unpack_from("<H", data, opt)[0]
    rsrc_rva = struct.unpack_from("<I", data, opt + (112 if magic == 0x20B else 96) + 2 * 8)[0]
    secs = [struct.unpack_from("<8sIIII", data, opt + optsize + 40 * i) for i in range(nsec)]
    def off(rva):
        for _, vsize, va, rawsize, raw in secs:
            if va <= rva < va + max(vsize, rawsize): return rva - va + raw
        raise ValueError(f"rva {rva:#x} outside the sections")
    base = off(rsrc_rva); out = {}
    def entries(d):
        named, ids = struct.unpack_from("<HH", data, base + d + 12)
        for i in range(named + ids):
            name, target = struct.unpack_from("<II", data, base + d + 16 + 8 * i)
            yield (name & 0x7FFFFFFF if not name & 0x80000000 else ("str", name & 0x7FFFFFFF)), target
    for t, tdir in entries(0):
        for n, ndir in entries(tdir & 0x7FFFFFFF):
            _, leaf = next(entries(ndir & 0x7FFFFFFF))
            rva, size = struct.unpack_from("<II", data, base + leaf)
            out[(t, n)] = (off(rva), size)
    return out


def main(a):
    if len(a) < 3 or a[0] not in ("png", "bmp", "pe"): print(__doc__); return 2
    mode, exe, out = a[0], a[1], a[2]
    if mode in ("png", "bmp"):
        im, bits = A.largest_icon(exe)
        if mode == "png":
            size = int(a[a.index("--size") + 1]) if "--size" in a else 256
            im.resize((size, size), A.Image.NEAREST).save(out)
        else:
            im.save(out)                                                    # (Pillow writes 32-bit BMPs with alpha; SDL reads them)
        print(f"icon: {im.size[0]}x{im.size[1]} {bits}-bit image of {os.path.basename(exe)} -> {out}")
        return 0
    src, dst = open(exe, "rb").read(), bytearray(open(out, "rb").read())
    s, d = A.pe_resources(src), A.pe_resources(bytes(dst))
    if s.get(RT_GROUP_ICON) != d.get(RT_GROUP_ICON):
        print(f"the icon groups differ ({os.path.basename(exe)}: {sorted(s.get(RT_GROUP_ICON, {}))}, {os.path.basename(out)}: "
              f"{sorted(d.get(RT_GROUP_ICON, {}))} or their images' sizes): not patched", file=sys.stderr); return 1
    offs = icon_offsets(bytes(dst)); n = 0
    for iid, img in s[RT_ICON].items():
        o, size = offs[(RT_ICON, iid)]
        if size != len(img): print(f"icon image {iid}: {len(img)} bytes, the target's {size}: not patched", file=sys.stderr); return 1
        dst[o:o + size] = img; n += 1
    open(out, "wb").write(dst)
    print(f"{os.path.basename(out)}: {n} icon images from {os.path.basename(exe)}")
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv[1:]))
