#!/usr/bin/env python3
"""Compare per-class *declaration order* of properties between two compiled packages.

Declaration order is what fixes native memory layout, and it is stored as the `Next` chain of the
class's fields (properties, functions, states, structs, enums, consts), NOT the package export
order. For each class we take its child exports (outer == class), read each child's `Next`
reference (third compact index: None, SuperField, Next), find the head (the child
nobody points to) and walk the chain; then keep only *Property entries.

Usage: layout_diff.py <reference.u> <candidate.u> [ClassName ...]
Reports classes whose property sequence differs:
  APPEND  candidate = reference + extra properties at the end
  MIDDLE  anything else (missing / inserted / reordered / retyped)  -> layout-unsafe for native classes
"""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import uepkg


def class_props(path):
    p = uepkg.Package(path)
    kids = {}                       # class export idx -> [child export idx]
    for i, ex in enumerate(p.exports):
        o = ex["package"]
        if o > 0 and p.class_name_of(p.exports[o - 1]["cls"]) == "Class":
            kids.setdefault(o - 1, []).append(i)
    result = {}
    for ci, ch in kids.items():
        nxt = {}
        for i in ch:
            ex = p.exports[i]
            if ex["size"] <= 0:
                nxt[i] = None; continue
            r = uepkg.Reader(p.data, ex["offset"])
            try:
                r.ci()                      # "None" terminator of the tagged-property block
                r.ci()                      # UField::SuperField
                ref = r.ci()                # UField::Next
            except Exception:
                ref = 0
            nxt[i] = ref - 1 if ref > 0 else None
        targets = {v for v in nxt.values() if v is not None}
        heads = [i for i in ch if i not in targets]
        order, seen = [], set()
        for h in heads:
            cur = h
            while cur is not None and cur in nxt and cur not in seen:
                seen.add(cur); order.append(cur); cur = nxt[cur]
        props = [(p.exports[i]["name"].lower(), p.class_name_of(p.exports[i]["cls"]))
                 for i in order if p.class_name_of(p.exports[i]["cls"]).endswith("Property")]
        result[p.exports[ci]["name"]] = props
    return result


def main():
    a, b = class_props(sys.argv[1]), class_props(sys.argv[2])
    only = {x.lower() for x in sys.argv[3:]}
    bad = same = 0
    for c in sorted(set(a) | set(b), key=str.lower):
        if only and c.lower() not in only:
            continue
        x, y = a.get(c, []), b.get(c, [])
        if x == y:
            same += 1; continue
        if c not in a:
            print(f"{c:28} NEW class ({len(y)} props)"); continue
        if c not in b:
            print(f"{c:28} MISSING class"); continue
        if y[:len(x)] == x:
            print(f"{c:28} APPEND  +{len(y)-len(x)}: {[n for n,_ in y[len(x):]][:6]}"); continue
        bad += 1
        sx, sy = set(x), set(y)
        print(f"{c:28} MIDDLE  missing={[n for n,_ in x if (n,_) not in sy][:6]} added={[n for n,_ in y if (n,_) not in sx][:6]}")
    print(f"identical: {same}   MIDDLE differences: {bad}")


if __name__ == "__main__":
    main()
