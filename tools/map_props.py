#!/usr/bin/env python3
"""Which properties the game's maps and class defaults set: a census for the code audit.

  map_props.py build <game folder> <out.pickle>      reads every map's objects and every class's defaults
  map_props.py show <pickle> <property regex>...     per property: classes, number of maps and objects, the values
  map_props.py class <pickle> <class>                how many objects of a class each map holds

Everything read is data.
"""
import collections, glob, os, pickle, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../../tools'))
import uepkg, uepkg_defaults as ud

SKIP = {'Model', 'Polys', 'Level', 'Texture', 'Palette', 'Sound', 'Music', 'Class', 'C3DMESHSTATE', 'Function', 'State', 'TextBuffer',
        'Package', 'LodMesh', 'Mesh', 'Font', 'Struct', 'Enum', 'Const'}


class Any:
    def __contains__(self, x):
        return True


def tagged(p, e):
    r = uepkg.Reader(p.data, e['offset'])
    if e['flags'] & 0x02000000:          # state frame
        node = r.ci()
        r.ci()
        r.p += 8 + 4
        if node:
            r.ci()
    out = []
    end = e['offset'] + e['size']
    while r.p < end:
        ni = r.ci()
        if not 0 <= ni < len(p.names):
            return None
        n = p.names[ni]
        if n == 'None':
            return out
        info = r.u8()
        typ, code, arr = info & 15, (info >> 4) & 7, bool(info & 0x80)
        if not 1 <= typ <= 15:
            return None
        pr = ud.Prop()
        pr.name, pr.type, pr.struct, pr.index, pr.boolval = n, ud.T[typ], None, 0, None
        if typ == 10:
            pr.struct = p.names[r.ci()]
        size = {0: 1, 1: 2, 2: 4, 3: 12, 4: 16}.get(code)
        if size is None:
            size = r.u8() if code == 5 else r.u16() if code == 6 else r.u32()
        if arr and typ != 3:
            b = r.u8()
            if b < 0x80:
                pr.index = b
            elif b & 0xC0 == 0x80:
                pr.index = ((b & 0x3F) << 8) | r.u8()
            else:
                pr.index = ((b & 0x3F) << 24) | (r.u8() << 16) | (r.u8() << 8) | r.u8()
        if typ == 3:
            size, pr.boolval = 0, arr
        pr.raw = p.data[r.p:r.p + size]
        r.p += size
        ud.decode_value(p, pr)
        out.append(pr)
    return None


def build(game, out):
    sets = collections.defaultdict(list)      # property -> [(where, class, object, value)]
    objs = collections.Counter()
    bad = collections.Counter()
    for d, pat in (('maps', '*.dsm'),):
        for f in sorted(glob.glob(os.path.join(game, d, pat))):
            p = uepkg.Package(f)
            m = os.path.splitext(os.path.basename(f))[0]
            for e in p.exports:
                c = p.class_name_of(e['cls'])
                if c in SKIP or e['size'] <= 0:
                    continue
                objs[m, c] += 1
                t = tagged(p, e)
                if t is None:
                    bad[c] += 1
                    continue
                for pr in t:
                    sets[pr.name.lower()].append((m, c, e['name'], pr.value if not isinstance(pr.value, tuple) else repr(pr.value)[:60]))
    for f in sorted(glob.glob(os.path.join(game, 'system', '*.u'))):
        try:
            for c, props in ud.defaults(f, extra_dirs=[os.path.join(game, 'system')]).items():
                for pr in (props[0] if isinstance(props, tuple) else props):
                    sets[pr.name.lower()].append(('default', c, '', pr.value if not isinstance(pr.value, tuple) else repr(pr.value)[:60]))
        except Exception as x:
            print('defaults of', os.path.basename(f), 'failed:', repr(x)[:100], file=sys.stderr)
    pickle.dump(dict(sets=dict(sets), objs=objs), open(out, 'wb'))
    print(len({m for m, c in objs}), 'maps,', sum(objs.values()), 'objects,', sum(map(len, sets.values())), 'values,', sum(bad.values()), 'objects not read', dict(bad.most_common(8)))


def main():
    if sys.argv[1] == 'build':
        return build(sys.argv[2], sys.argv[3])
    d = pickle.load(open(sys.argv[2], 'rb'))
    if sys.argv[1] == 'class':
        for (m, c), n in sorted(d['objs'].items()):
            if re.fullmatch(sys.argv[3], c, re.I):
                print(m, c, n)
        return
    for q in sys.argv[3:]:
        for k in sorted(d['sets']):
            if not re.fullmatch(q, k, re.I):
                continue
            l = d['sets'][k]
            maps = {x[0] for x in l if x[0] != 'default'}
            cl = collections.Counter(x[1] for x in l if x[0] != 'default')
            vals = collections.Counter(str(x[3]) for x in l if x[0] != 'default')
            df = [(x[1], x[3]) for x in l if x[0] == 'default']
            print(f'{k}: {len(maps)} maps, {sum(cl.values())} objects', dict(cl.most_common(5)), 'values', dict(vals.most_common(6)),
                  'defaults', len(df), df[:6])


main()
