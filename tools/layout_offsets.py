#!/usr/bin/env python3
"""Compute per-property memory offsets of every class in a UE1 package (v68/69), modelling UProperty::Link
for the 64-bit OldUnreal 469e engine, and compare two packages.

  layout_offsets.py compare <reference.u> <candidate.u> [ClassName ...]
  layout_offsets.py dump    <pkg.u> <ClassName>

Offsets only need to be a *consistent* function of the declaration sequence, because the question is whether
the candidate places every property that exists in the reference at the same offset (native C++ code uses
fixed offsets). Model (64-bit): Byte 1; Int/Float/Name 4; Bool 4 (consecutive bools share a DWORD, one bit
each); Object/Class/Delegate 8; String 16; dynamic Array 16; Struct = member layout aligned to its widest
member; fixed arrays multiply the element size. Classes start at the parent's PropertiesSize; Object (Core)
is treated as size 0 - both packages share it.
"""
import os, struct, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uepkg

CORE_STRUCTS = {"vector": (12, 4), "rotator": (12, 4), "color": (4, 1), "plane": (16, 4), "coords": (48, 4),
                "scale": (20, 4), "box": (28, 4), "sphere": (16, 4), "guid": (16, 4), "bitmap": (4, 4)}
SIMPLE = {"ByteProperty": (1, 1), "IntProperty": (4, 4), "FloatProperty": (4, 4), "NameProperty": (4, 4),
          "ObjectProperty": (8, 8), "ClassProperty": (8, 8), "StrProperty": (16, 8), "StringProperty": (16, 8),
          "ArrayProperty": (16, 8), "DelegateProperty": (16, 8)}
if os.environ.get("NAB_BITS") == "32":      # 32-bit engine (Windows x86): pointers 4 bytes, FString/TArray 12, delegate 8
    SIMPLE.update({"ObjectProperty": (4, 4), "ClassProperty": (4, 4), "StrProperty": (12, 4), "StringProperty": (12, 4),
                   "ArrayProperty": (12, 4), "DelegateProperty": (8, 4)})


def align(x, a): return (x + a - 1) // a * a


class Layout:
    def __init__(self, path):
        self.p = uepkg.Package(path)
        p = self.p
        self.kids = {}                                  # owner export idx -> children in declaration order
        raw = {}
        for i, ex in enumerate(p.exports):
            o = ex["package"]
            if o > 0: raw.setdefault(o - 1, []).append(i)
        for owner, ch in raw.items():
            nxt = {}
            for i in ch:
                ex = p.exports[i]
                if ex["size"] <= 0: nxt[i] = None; continue
                r = uepkg.Reader(p.data, ex["offset"])
                try: r.ci(); r.ci(); ref = r.ci()
                except Exception: ref = 0
                nxt[i] = ref - 1 if ref > 0 else None
            targets = {v for v in nxt.values() if v is not None}
            order, seen = [], set()
            for h in [i for i in ch if i not in targets]:
                cur = h
                while cur is not None and cur in nxt and cur not in seen:
                    seen.add(cur); order.append(cur); cur = nxt[cur]
            self.kids[owner] = order
        self.classes = {}                               # name -> export idx
        for i, ex in enumerate(p.exports):
            if p.class_name_of(ex["cls"]) == "Class": self.classes[ex["name"]] = i
        self._size = {}

    def prop_info(self, i):
        """(kind, array_dim, bool?, struct export idx or core name) of a property export"""
        p = self.p; ex = p.exports[i]; kind = p.class_name_of(ex["cls"])
        r = uepkg.Reader(p.data, ex["offset"]); r.ci(); r.ci(); r.ci()
        dim = r.i32() & 0xFFFF; flags = r.u32(); r.ci()
        if flags & 0x20: r.u16()
        ref = None
        if kind in ("ByteProperty", "ObjectProperty", "StructProperty", "ClassProperty", "ArrayProperty"): ref = r.ci()
        return kind, max(dim, 1), ref

    def struct_layout(self, ref):
        """(size, align) of a struct given as a package reference"""
        p = self.p
        if ref < 0:
            name = p.imports[-ref - 1]["name"].lower()
            return CORE_STRUCTS.get(name, (16, 4))
        if ref == 0: return (4, 4)
        if ref in self._size: return self._size[ref]
        self._size[ref] = (4, 4)                        # recursion guard
        size, al, _ = self.layout_children(ref - 1, 0)
        self._size[ref] = (align(size, al), al)
        return self._size[ref]

    def layout_children(self, owner, base):
        p = self.p; off = base; maxal = 1; res = {}; prev_bool = None
        for i in self.kids.get(owner, []):
            kind = p.class_name_of(p.exports[i]["cls"])
            if not kind.endswith("Property"): continue
            k, dim, ref = self.prop_info(i)
            if k == "BoolProperty":
                if prev_bool and prev_bool[1] < 32 and dim == 1 and prev_bool[2] == 1:
                    res[p.exports[i]["name"].lower()] = (prev_bool[0], k); prev_bool = (prev_bool[0], prev_bool[1] + 1, 1)
                else:
                    off = align(off, 4); res[p.exports[i]["name"].lower()] = (off, k)
                    prev_bool = (off, 1, 1 if dim == 1 else 0); off += 4 * dim
                maxal = max(maxal, 4); continue
            prev_bool = None
            if k == "StructProperty": size, al = self.struct_layout(ref)
            else: size, al = SIMPLE.get(k, (4, 4))
            off = align(off, al); res[p.exports[i]["name"].lower()] = (off, k); off += size * dim; maxal = max(maxal, al)
        return off, maxal, res

    def class_chain(self, name):
        """superclass name or None, from the class export's super reference"""
        p = self.p; ex = p.exports[self.classes[name]]; s = ex["super"]
        if s > 0: return p.exports[s - 1]["name"]
        if s < 0: return "#" + p.imports[-s - 1]["name"]
        return None

    def offsets(self, name, memo=None):
        memo = {} if memo is None else memo
        if name in memo: return memo[name]
        if name not in self.classes: memo[name] = (0, {}); return memo[name]
        sup = self.class_chain(name)
        base, inherited = (0, {})
        if sup and not sup.startswith("#"): base, inherited = self.offsets(sup, memo)
        end, al, own = self.layout_children(self.classes[name], align(base, 1))
        merged = dict(inherited); merged.update({k: v for k, v in own.items()})
        memo[name] = (align(end, 8 if os.environ.get('NAB_BITS') != '32' else 4) if own else base, merged)
        return memo[name]


def main(a):
    if len(a) >= 4 and a[1] == "dump":
        L = Layout(a[2]); size, props = L.offsets(a[3])
        for n, (o, k) in sorted(props.items(), key=lambda x: x[1][0]): print(f"{o:6}  {k:16} {n}")
        print("size", size)
    elif len(a) >= 4 and a[1] == "compare":
        A, B = Layout(a[2]), Layout(a[3]); only = {x.lower() for x in a[4:]}; bad = same = 0; ma, mb = {}, {}
        for c in sorted(A.classes, key=str.lower):
            if only and c.lower() not in only: continue
            if c not in B.classes: print(f"{c:26} missing in candidate"); continue
            _, pa = A.offsets(c, ma); _, pb = B.offsets(c, mb)
            diff = [(n, pa[n][0], pb[n][0]) for n in pa if n in pb and pa[n][0] != pb[n][0]]
            gone = [n for n in pa if n not in pb]
            if diff or gone:
                bad += 1
                print(f"{c:26} {len(diff)} shifted, {len(gone)} missing; first: {diff[:3]} {gone[:3]}")
            else: same += 1
        print(f"classes with identical offsets: {same}   with differences: {bad}")
    else:
        print(__doc__); return 2


if __name__ == "__main__":
    sys.exit(main(sys.argv))
