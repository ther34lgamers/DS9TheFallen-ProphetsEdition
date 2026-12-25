#!/usr/bin/env python3
"""Compare the ordered class-level `var` list of every class: merged tree vs reference (469e).
Reports: MISSING (in reference, absent in merged), EXTRA (only in merged; fine only if appended at
the very end), ORDER (common vars in a different relative order).
Usage: var_order.py <merged_root> <reference_root> [Pkg ...]"""
import os, re, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from check_symbols import strip

def var_list(path):
    t = strip(open(path, encoding="latin-1").read().replace("\r\n", "\n"))
    # drop struct/enum bodies so their members are not counted as class vars
    out, depth, buf, i = [], 0, [], 0
    names = []
    for m in re.finditer(r"\bvar\b\s*(?:\([^)]*\))?([^;]*);", t):
        # skip vars declared inside a brace block (struct members, function locals use 'local')
        depth = t.count("{", 0, m.start()) - t.count("}", 0, m.start())
        if depth != 0: continue
        body = re.sub(r"<[^>]*>", "", m.group(1)); body = re.sub(r"\b(enum|struct)\b[^{]*\{[^}]*\}", " ", body)
        for part in body.split(","):
            toks = re.findall(r"[A-Za-z_]\w*", part.split("[")[0])
            if toks: names.append(toks[-1].lower())
    return names

def main():
    mroot, rroot = sys.argv[1], sys.argv[2]
    pk = sys.argv[3:] or sorted(os.listdir(mroot))
    bad = 0
    for pkg in pk:
        md, rd = os.path.join(mroot, pkg, "Classes"), os.path.join(rroot, pkg, "Classes")
        rmap = {f.lower(): f for f in os.listdir(rd)}
        for f in sorted(os.listdir(md)):
            if not f.endswith(".uc") or f.lower() not in rmap: continue
            a, b = var_list(os.path.join(rd, rmap[f.lower()])), var_list(os.path.join(md, f))
            miss = [x for x in a if x not in b]; extra = [x for x in b if x not in a]
            common_a = [x for x in a if x in b]; common_b = [x for x in b if x in a]
            order = common_a != common_b
            # extras are acceptable only as a tail
            tail_ok = not extra or b[len(b) - len(extra):] == extra
            if miss or order or not tail_ok:
                bad += 1
                print(f"{pkg}/{f}: " + (f"MISSING {miss} " if miss else "") + (f"EXTRA-not-at-end {extra} " if extra and not tail_ok else "") + ("ORDER " if order else ""))
    print("classes needing attention:", bad)
if __name__ == "__main__":
    main()
