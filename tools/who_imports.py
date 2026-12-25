#!/usr/bin/env python3
"""Which of the game's compiled packages import a member of a base-package class (so it must keep existing under that name).

  who_imports.py <system dir> <Class> [Member ...]      e.g. who_imports.py "$DS9" Console TimeDemo
Lists every imported member of the class (kind, name, importing packages), or only the members named.
"""
import os, sys, collections
here = os.path.dirname(os.path.abspath(__file__)); sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))   # (both layouts)
import uepkg

BASE = {'core', 'engine', 'fire', 'ipdrv', 'uwindow', 'ubrowser'}


def main():
    system, cls = sys.argv[1], sys.argv[2].lower(); want = {m.lower() for m in sys.argv[3:]}
    hits = collections.defaultdict(set)
    for f in sorted(os.listdir(system)) + [os.path.join('..', 'maps', x) for x in sorted(os.listdir(os.path.join(system, '..', 'maps')))] if '--maps' in sys.argv else sorted(os.listdir(system)):
        if not f.lower().endswith(('.u', '.dsm')) or os.path.splitext(os.path.basename(f))[0].lower() in BASE: continue
        p = uepkg.Package(os.path.join(system, f))
        for im in p.imports:
            o = im['package']
            if not (isinstance(o, int) and o < 0): continue
            outer = p.imports[-o - 1]
            if outer['name'].lower() == cls and (not want or im['name'].lower() in want):
                hits[(im['class_name'], im['name'])].add(os.path.basename(f))
    for (kind, name), pk in sorted(hits.items()): print(f'{kind:16} {name:32} {" ".join(sorted(pk))}')
    if not hits: print('not imported by any game package')


if __name__ == '__main__':
    main()
