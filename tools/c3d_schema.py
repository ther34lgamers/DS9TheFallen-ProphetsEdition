#!/usr/bin/env python3
"""Infer the layout of The Fallen's C3D mesh data from the game's own serializer, run in the emulator.

The C3D serializer (Engine.dll FUN_1049aad0, reached from UMesh::Serialize) frames every record with FArchive::TagStart /
TagEnd, naming the record's C++ type. serialize_check.Runner records those calls with every read, so one run gives, for each mesh,
a tree of typed records. This tool turns all the trees into one field list per type and checks that every instance agrees:

  struct T       fields in order: scalar(n bytes), string, struct(U), array(U), tarray(U)
  array(U)       three ints (count, count again, allocation grain), then `count` elements of type U: records, or plain 4-byte
                 values for the builtin types (`.H` int, `.M` float, `.J` long), which carry no per-element tags
  tarray(U)      a template array C3DTARRAY<U>: one int (1 in every instance seen), then array(U)
  string         C3DSTRING: a 16-bit length, then that many bytes

  c3d_schema.py <system dir> <package>... [--out schema.json] [--limit N]

Prints the schema and every disagreement (type, field position, the two shapes seen); writes the schema as JSON for
tools/c3d.py. Needs `unicorn` and `pefile`.
"""
import argparse, collections, json, os, re, struct, sys
here = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, here); sys.path.insert(0, os.path.join(here, '..', '..', '..', 'tools'))
import uepkg
from serialize_check import Runner

MESH_CLASSES = ('Mesh', 'LodMesh')


def clean(t):
    """Readable type name from an MSVC decorated type_info name: '.?AVC3DBONE@@' -> 'C3DBONE', '.H' -> 'int'."""
    t = {'.H': 'int', '.M': 'float', '.J': 'long', '.I': 'uint', '.N': 'double'}.get(t, t)
    m = re.fullmatch(r'\.\?A[VU](\w+)@@', t)
    if m: return m.group(1)
    m = re.fullmatch(r'\.\?A[VU]\?\$(\w+)@([A-Z])@@', t)          # template with one builtin argument, e.g. C3DTARRAY<int>
    if m: return f"{m.group(1)}<{ {'H': 'int', 'M': 'float', 'J': 'long', 'I': 'uint'}.get(m.group(2), m.group(2))}>"
    return t


class Node:
    __slots__ = ('type', 'items', 'pos')
    def __init__(self, typ, pos): self.type, self.items, self.pos = typ, [], pos


def c3d_trees(trace, data):
    """The top-level tagged records of one export's trace, as Node trees; reads are (size, bytes)."""
    roots, stack = [], []
    for pos, n, kind, caller, tags in trace:
        if kind.startswith('tag+:'):
            node = Node(clean(kind[5:]), pos)
            (stack[-1].items if stack else roots).append(node); stack.append(node)
        elif kind == 'tag-':
            stack.pop()
        elif stack:
            if kind == 'bytes': stack[-1].items.append((n, data[pos:pos + n]))
            else: stack[-1].items.append((n, kind))               # names/objects would show here (none seen in C3D data)
    return roots


BUILTIN = {'int': 4, 'float': 4, 'long': 4, 'uint': 4}


def classify(node):
    """('string',) | ('array', count, elem) | ('tarray', count, elem) | ('struct',) for one node.

    array:  three ints (count, count, grain), then `count` elements: records of the node's own type, or plain 4-byte values when
            the node's type is a builtin ('int', 'float', ...)
    tarray: a template array C3DTARRAY<T>: one int (1 in every instance seen), then an array of T"""
    it = node.items
    if node.type == 'C3DSTRING' and len(it) == 2 and it[0][0] == 2 and isinstance(it[0][1], bytes):
        return ('string',)
    plain = lambda xs: all(isinstance(x, tuple) and x[0] == 4 and isinstance(x[1], bytes) for x in xs)
    m = re.fullmatch(r'(\w+)<(\w+)>', node.type)
    if m and len(it) >= 4 and plain(it[:4]):
        count = struct.unpack('<i', it[1][1])[0]
        if count == len(it) - 4 and plain(it[4:]): return ('tarray', count, m.group(2))
    if len(it) >= 3 and plain(it[:3]):
        count = struct.unpack('<i', it[0][1])[0]; rest = it[3:]
        if count == len(rest):
            if node.type in BUILTIN and plain(rest): return ('array', count, node.type)
            if all(isinstance(x, Node) and x.type == node.type for x in rest): return ('array', count, node.type)
    return ('struct',)


class Schema:
    def __init__(self):
        self.types = {}                    # type -> list of field descriptors (tuples)
        self.instances = collections.Counter()
        self.conflicts = []
        self.ambiguous = collections.Counter()
        self.tentative = set()             # types known only from empty arrays (three 4-byte fields assumed)

    def field_of(self, child):
        if isinstance(child, tuple): return ('scalar', child[0])
        kind = classify(child)
        if kind[0] == 'string': return ('string',)
        if kind[0] == 'tarray': return ('tarray', kind[2])
        if kind[0] == 'array':
            for el in child.items[3:]:
                if isinstance(el, Node): self.learn(el)
            if kind[1] == 0 and child.type not in BUILTIN:
                self.learn_empty(child)
                return ('array?', kind[2])                # empty: could also be a 12-byte struct whose first value is 0
            return ('array', kind[2])
        self.learn(child)
        return ('struct', child.type)

    def learn_empty(self, node):
        """An empty array node may really be a struct of three 4-byte fields: remember that shape, so the type stays known."""
        if node.type not in self.types: self.types[node.type] = [('scalar', 4)] * 3; self.tentative.add(node.type)

    def learn(self, node):
        fields = [self.field_of(c) for c in node.items]
        self.instances[node.type] += 1
        known = self.types.get(node.type)
        if known is None or node.type in self.tentative:
            self.types[node.type] = fields; self.tentative.discard(node.type); return
        if known == fields: return
        merged = self.merge(node.type, known, fields)
        if merged is not None: self.types[node.type] = merged

    def merge(self, typ, a, b):
        """Two shapes of one type. The only accepted difference: an empty array (three ints: count 0) where the other shape has
        array/scalars of the same type, or a struct of three ints, at the same place."""
        if len(a) != len(b):
            ea, eb = self.expand_empty(a), self.expand_empty(b)
            if ea == eb: return a
            self.conflicts.append((typ, a, b)); return None
        out = []
        for i, (x, y) in enumerate(zip(a, b)):
            if x == y: out.append(x); continue
            if x[1] == y[1] and 'array?' in (x[0], y[0]) and {x[0], y[0]} <= {'array?', 'array', 'struct'}:
                out.append(y if x[0] == 'array?' else x); self.ambiguous[(typ, i)] += 1; continue   # the definite one decides
            self.conflicts.append((typ, a, b)); return None
        return out

    @staticmethod
    def expand_empty(fields):
        return fields


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('system'); ap.add_argument('packages', nargs='+')
    ap.add_argument('--out'); ap.add_argument('--limit', type=int, default=0)
    a = ap.parse_args()
    run = Runner(a.system); sch = Schema(); meshes = 0; tops = collections.Counter()
    for pkg in a.packages:
        p = uepkg.Package(pkg)
        for ex in p.exports:
            if p.class_name_of(ex['cls']) not in MESH_CLASSES or ex['size'] == 0: continue
            status, used, trace = run.export(p, ex)
            if status != 'OK': print(f"skip {ex['name']}: {status}"); continue
            for root in c3d_trees(trace, p.data):
                tops[root.type] += 1; sch.learn(root)
            meshes += 1
            if a.limit and meshes >= a.limit: break
        if a.limit and meshes >= a.limit: break
    print(f"{meshes} meshes; top-level records: {dict(tops)}; {len(sch.types)} types")
    for t, fields in sch.types.items():
        print(f"  {t} ({sch.instances[t]} instances): " + ', '.join(f[0] if len(f) == 1 else f"{f[0]}:{f[1]}" for f in fields))
    for (t, i), n in sch.ambiguous.items(): print(f"  note: {t} field {i}: {n} instances where an empty array and a 12-byte struct look alike")
    open_types = sorted(f[1] for fs in sch.types.values() for f in fs if f[0] == 'array?')
    if open_types: print('  only ever empty (element layout unknown):', ', '.join(sorted(set(open_types))))
    for t, x, y in sch.conflicts[:20]:
        print(f"CONFLICT {t}:\n   {x}\n   {y}")
    print(f"{len(sch.conflicts)} conflicts")
    if a.out:
        json.dump({'types': sch.types, 'instances': sch.instances, 'meshes': meshes}, open(a.out, 'w'), indent=1)
    return 1 if sch.conflicts else 0


if __name__ == '__main__':
    sys.exit(main())
