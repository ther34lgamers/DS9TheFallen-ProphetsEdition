#!/usr/bin/env python3
"""The game's localized text, laid out the way 469e reads it.

    python3 -I tools/split_int.py <game dir> <scripts dir> <out dir>

The original reads every class's localized variables from one file, <game>\\int\\Classes.int ([ClassName] sections for
classes of all packages), and a map's from <game>\\int\\<Map>.int. 469e reads [ClassName] from <Package>.int. Here each
section of Classes.int goes to <Package>.int of the package whose sources hold that class (the merged base first, then the
game's own sources); the map files and the other .int files of <game>\\int are copied. Feed <out dir> to
tools/merge_int.py with the run's SystemLocalized\\int.
"""
import os, re, sys
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))   # (both layouts)
from merge_int import read


def class_packages(scripts):
    where = {}
    for tree in ('ds9-on-469e', 'ds9-overrides', 'original'):
        root = os.path.join(scripts, tree)
        if not os.path.isdir(root): continue
        for pkg in sorted(os.listdir(root)):
            d = os.path.join(root, pkg, 'Classes')
            if not os.path.isdir(d): continue
            for f in os.listdir(d):
                if f.lower().endswith('.uc'): where.setdefault(f[:-3].lower(), pkg)
    return where


def main(game, scripts, out):
    os.makedirs(out, exist_ok=True); where = class_packages(scripts)
    src = os.path.join(game, 'int'); per = {}; unknown = []
    text, _ = read(os.path.join(src, 'Classes.int'))
    sec = None
    for line in text.replace('\r\n', '\n').split('\n'):
        m = re.match(r'^\[(.+)\]\s*$', line)
        if m:
            sec = m.group(1); pkg = where.get(sec.lower())
            if pkg is None: unknown.append(sec)
            cur = per.setdefault(pkg, []) if pkg else None
            if cur is not None: cur.append(line)
            continue
        if sec and where.get(sec.lower()) and line.strip(): per[where[sec.lower()]].append(line)
    for pkg, lines in per.items():
        open(os.path.join(out, pkg + '.int'), 'w', encoding='latin-1', newline='').write('\r\n'.join(lines) + '\r\n')
    copied = 0
    for f in sorted(os.listdir(src)):
        if f.lower().endswith('.int') and f.lower() != 'classes.int':
            open(os.path.join(out, f), 'wb').write(open(os.path.join(src, f), 'rb').read()); copied += 1
    print(f'Classes.int: {sum(1 for l in sum(per.values(), []) if l.startswith("["))} sections into {len(per)} packages'
          f'{", no package for " + ", ".join(unknown) if unknown else ""}; {copied} other files')


if __name__ == '__main__':
    if len(sys.argv) != 4: raise SystemExit(__doc__)
    main(*sys.argv[1:])
