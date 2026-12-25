#!/usr/bin/env python3
"""Compare two Ghidra function inventories (REA list_procedures Evidence in an exported bundle): which functions of a new build
also exist in a reference build, which changed size, which are new, grouped by C++ class.

  func_inventory_diff.py <bundle.json> <new module path> <reference module path> [--classes N] [--tsv OUT]

Exported names that Ghidra puts on incremental-link `jmp` stubs are moved to the stub's target (the stubs are dropped), so
the paths of both modules must exist locally. Sizes are the distance to the next function start (thunks and externals excluded), so they include alignment padding: a size
difference under ~16 bytes means nothing. Names are Ghidra's demangled names without parameter lists, so overloads share a name;
they are compared as a multiset (sorted sizes). Unnamed functions (FUN_*, and the address-named exception funclets Catch@/Unwind@) cannot be paired by name and are only totalled.
"""
import argparse, collections, json, re


def pe_reader(path):
    """VA -> bytes for a PE file (to follow incremental-link jump stubs)."""
    import struct
    d = open(path, 'rb').read(); pe = struct.unpack_from('<I', d, 0x3C)[0]
    n = struct.unpack_from('<H', d, pe + 6)[0]; opt = pe + 24; base = struct.unpack_from('<I', d, opt + 28)[0]
    so = opt + struct.unpack_from('<H', d, pe + 20)[0]
    secs = [struct.unpack_from('<8sIIII', d, so + 40 * i) for i in range(n)]
    def at(va, k):
        rva = va - base
        for _, vs, sva, rs, ro in secs:
            if sva <= rva < sva + rs: return d[ro + rva - sva:ro + rva - sva + k]
        return b''
    return at


def inventory(bundle, path):
    for r in bundle['records']:
        e = r.get('evidence', r) if isinstance(r, dict) else None
        if isinstance(e, dict) and e.get('operation') == 'list_procedures' and e['subject']['local_path'] == path:
            rows = [x for x in e['normalized_result'] if not x['procedure']['external'] and not x['procedure']['thunk']
                    and x['address'].startswith('0x')]
            rows.sort(key=lambda x: int(x['address'], 16))
            out = []
            for a, b in zip(rows, rows[1:] + [None]):
                start = int(a['address'], 16); size = (int(b['address'], 16) - start) if b else 0
                out.append([a['value'], start, min(size, 1 << 20)])
            # An exported name on a `jmp rel32` stub (MSVC incremental linking) names the body it jumps to.
            import struct
            at = pe_reader(path); by_start = {f[1]: f for f in out}; stubs = []
            for f in out:
                code = at(f[1], 5)
                if f[2] <= 8 and len(code) == 5 and code[0] == 0xE9:
                    tgt = (f[1] + 5 + struct.unpack('<i', code[1:])[0]) & 0xFFFFFFFF
                    body = by_start.get(tgt)
                    if body is not None:
                        if body[0].startswith(('FUN_', 'thunk_FUN_')) or body[0] == f[0]: body[0] = f[0]
                        stubs.append(f)
            out = [f for f in out if f not in stubs]
            return [tuple(f) for f in out]
    raise SystemExit(f'no list_procedures inventory for {path}')


def cls(name):
    m = re.match(r'(?:`[^`]*\'\s*)?([A-Za-z_][\w<>,\s]*)::', name)
    return m.group(1) if m else '(free functions)'


def main():
    ap = argparse.ArgumentParser(); ap.add_argument('bundle'); ap.add_argument('new'); ap.add_argument('ref')
    ap.add_argument('--classes', type=int, default=40); ap.add_argument('--tsv')
    a = ap.parse_args(); b = json.load(open(a.bundle))
    new, ref = inventory(b, a.new), inventory(b, a.ref)
    unnamed = lambda n: n.startswith(('FUN_', 'thunk_FUN_', 'LAB_', 'Catch@', 'Unwind@', 'Catch_All@'))   # funclets are named by address
    def group(inv):
        g = collections.defaultdict(list)
        for n, s, z in inv:
            if not unnamed(n): g[n].append(z)
        return g
    gn, gr = group(new), group(ref)
    stats = collections.defaultdict(lambda: collections.Counter()); rows = []
    for n, sizes in gn.items():
        c = cls(n)
        if n not in gr:
            kind = 'new'
        else:
            rs = sorted(gr[n]); ns = sorted(sizes)
            kind = 'same-size' if len(rs) == len(ns) and all(abs(x - y) <= 16 for x, y in zip(ns, rs)) else 'changed'
        stats[c][kind] += sum(sizes); stats[c][kind + '#'] += len(sizes); rows.append((kind, c, n, sum(sizes)))
    tot = collections.Counter()
    for c in stats.values(): tot.update(c)
    un_new = sum(z for n, s, z in new if unnamed(n)); un_ref = sum(z for n, s, z in ref if unnamed(n))
    print(f"functions: new build {len(new)}, reference {len(ref)}")
    for k in ('same-size', 'changed', 'new'):
        print(f"  named {k:9}: {tot[k + '#']:6} functions, {tot[k] / 1024:8.0f} KB")
    print(f"  unnamed      : new build {sum(1 for n, *_ in new if unnamed(n))} functions {un_new / 1024:.0f} KB; "
          f"reference {sum(1 for n, *_ in ref if unnamed(n))} functions {un_ref / 1024:.0f} KB")
    gone = [n for n in gr if n not in gn]
    print(f"  named in the reference only: {len(gone)} functions, {sum(sum(gr[n]) for n in gone) / 1024:.0f} KB")
    print(f"\nclasses by new + changed code (KB new / changed / same-size; function counts in brackets):")
    order = sorted(stats.items(), key=lambda kv: -(kv[1]['new'] + kv[1]['changed']))
    for c, s in order[:a.classes]:
        print(f"  {c[:40]:40} {s['new'] / 1024:7.1f} [{s['new#']:4}] {s['changed'] / 1024:7.1f} [{s['changed#']:4}] "
              f"{s['same-size'] / 1024:7.1f} [{s['same-size#']:4}]")
    if a.tsv:
        with open(a.tsv, 'w') as f:
            f.write('kind\tclass\tname\tbytes\n')
            for r in sorted(rows): f.write('\t'.join(map(str, r)) + '\n')


if __name__ == '__main__':
    main()
