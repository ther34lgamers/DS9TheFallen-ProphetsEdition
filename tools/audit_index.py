#!/usr/bin/env python3
"""Index of a decompiled module for the code audit (docs/AUDIT_PLAN.md), and the pairing of two modules' functions.

  audit_index.py index <module.dll> <decompile_all directory> <out.tsv>
  audit_index.py pair  <new.tsv> <reference.tsv> <out.tsv>

The directory is REA's `decompile_all` output (layout address). `index` writes one row per real function (incremental-link
jump stubs and exception funclets left out): address, size (the function's own ranges, from Ghidra), name, how the name is
known, number of distinct callers, digest of the normalised pseudocode, guard string. A body takes the name of the exported
stub that jumps to it; a function without one takes the `guard()` string its catch funclet passes to appUnwindf
(`[guard]`), which is the engine's own name for it.

`pair` matches the two indexes: by name (overloads by order of size), then unnamed functions by the digest of their
normalised pseudocode (addresses, FUN_/DAT_/LAB_ names and local numbering removed) where it is unique on both sides,
then by their place between two paired neighbours. It prints the counts and writes one row per function of the new module:
kind (same = same normalised pseudocode, size = same size within 16 bytes, changed, new), both addresses, both sizes, name.
Everything read from the binaries is data.
"""
import collections, hashlib, os, re, sys


def load(d):
    out = {}
    fd = os.path.join(d, 'functions')
    for n in os.listdir(fd):
        if not n.endswith('.c'):
            continue
        t = open(os.path.join(fd, n), errors='replace').read()
        head, _, body = t.partition('// pseudocode:')
        m = re.search(r'^// address: 0x([0-9a-f]+)', head, re.M)
        if not m:
            continue
        a = int(m.group(1), 16)
        size = sum(int(y, 16) - int(x, 16) + 1 for x, y in re.findall(r'0x([0-9a-f]+)-0x([0-9a-f]+) inclusive', head))
        name = re.search(r'^// name: (.*)$', head, re.M).group(1)
        body = body.partition('\n')[2]
        mang = re.findall(r'/\* 0x[0-9a-f]+\s+\d+\s+(\S+) \*/', body)
        out[a] = dict(a=a, size=size, name=name, body=body, mang=mang[0] if mang else '')
    return out


def norm(body):
    t = re.sub(r'/\*.*?\*/', '', body, flags=re.S)
    t = re.sub(r'\b(?:thunk_)?(FUN|DAT|LAB|PTR|s|u|switchD|caseD|code_r0x|_DAT|joined_r0x|Catch|Unwind|PTR_LAB|PTR_FUN|PTR_DAT)_[\w]*', r'\1', t)
    t = re.sub(r'0x10[0-9a-f]{6}\b', 'A', t)
    t = re.sub(r'\b([a-z]{1,4}Var|local_|param_|auStack_|aiStack_|afStack_|uStack_|iStack_|fStack_|unaff_|extraout_|in_|abStack_|acStack_|puStack_|pcStack_)\w*', r'\1', t)
    return re.sub(r'\s+', '', t)


def index(dll, d, out):
    import pefile, struct
    pe = pefile.PE(dll)
    base = pe.OPTIONAL_HEADER.ImageBase
    img = pe.get_memory_mapped_image()
    ex = {}
    for s in getattr(pe, 'DIRECTORY_ENTRY_EXPORT').symbols:
        if s.name:
            ex.setdefault(base + s.address, s.name.decode())
    fs = load(d)
    # jump stubs: E9 rel32
    stub = {}
    for a, f in fs.items():
        if f['size'] <= 8:
            b = img[a - base:a - base + 5]
            if len(b) == 5 and b[0] == 0xE9:
                stub[a] = (a + 5 + struct.unpack('<i', b[1:])[0]) & 0xFFFFFFFF
    def target(a):
        seen = set()
        while a in stub and a not in seen:
            seen.add(a)
            a = stub[a]
        return a
    names, how = {}, {}
    for a, n in ex.items():
        t = target(a) if a in fs else a
        if t in fs:
            names.setdefault(t, n)
            how.setdefault(t, 'export')
    # guard strings: an unwind call in a catch funclet takes the address of the function's name string
    real = sorted(a for a, f in fs.items() if a not in stub and not f['name'].startswith(('Catch', 'Unwind')))
    import bisect
    guard = {}
    for a, f in fs.items():
        if not f['name'].startswith('Catch'):
            continue
        m = re.search(r'(?:s_|")([A-Za-z_]\w*::[~A-Za-z_]\w*|[A-Za-z_]\w+)(?:_10[0-9a-f]{6}|")', f['body'])
        if not m:
            continue
        i = bisect.bisect_right(real, a) - 1
        if i >= 0:
            guard.setdefault(real[i], m.group(1).replace('__', '::', 1) if '::' not in m.group(1) else m.group(1))
    callers = collections.defaultdict(set)
    for a, f in fs.items():
        for x in set(re.findall(r'(?:FUN|LAB)_(10[0-9a-f]{6})', f['body'])):
            callers[target(int(x, 16))].add(a)
    with open(out, 'w') as o:
        o.write('address\tsize\tname\tknown\tcallers\tdigest\tguard\n')
        for a in real:
            f = fs[a]
            n = names.get(a) or (f['name'] if not f['name'].startswith(('FUN_', 'thunk_FUN', 'LAB_')) else '')
            k = how.get(a, 'ghidra' if n else '')
            if not n and a in guard:
                n, k = guard[a], 'guard'
            o.write(f"0x{a:x}\t{f['size']}\t{n}\t{k}\t{len(callers[a])}\t"
                    f"{hashlib.sha1(norm(f['body'].replace(f['name'], 'SELF')).encode()).hexdigest()[:16]}\t{guard.get(a, '')}\n")
    print(f'{len(fs)} bodies: {len(stub)} stubs, {len(real)} functions, '
          f"{sum(1 for a in real if names.get(a))} with exported names, {sum(1 for a in real if a in guard)} with guard strings")


def read(p):
    rows = []
    for l in open(p).read().split('\n')[1:]:
        if l:
            a, s, n, k, c, d, g = l.split('\t')
            rows.append(dict(a=int(a, 16), size=int(s), name=n, known=k, callers=int(c), digest=d, guard=g))
    return rows


def demang(n):
    """class::function of a mangled (or plain) name, without the parameter list (ANSI and Unicode builds differ in it)."""
    m = re.match(r'^\?(\?_[A-Z]|\?[0-9A-Z]|\w+)@?((?:\w+@)*)@', n)
    if not m:
        return n
    q = [x for x in m.group(2).split('@') if x]
    return '::'.join(q[::-1] + [m.group(1)])


def pair(pn, pr, out):
    new, ref = read(pn), read(pr)
    match, used = {}, set()
    def add(i, j):
        match[i] = j
        used.add(j)
    for key in ('name',):
        gn, gr = collections.defaultdict(list), collections.defaultdict(list)
        for i, f in enumerate(new):
            if f['name']:
                gn[demang(f['name'])].append(i)
        for j, f in enumerate(ref):
            if f['name']:
                gr[demang(f['name'])].append(j)
        for n, l in gn.items():
            r = gr.get(n, [])
            for i, j in zip(sorted(l, key=lambda i: new[i]['size']), sorted(r, key=lambda j: ref[j]['size'])):
                add(i, j)
    byname = len(match)
    dn, dr = collections.defaultdict(list), collections.defaultdict(list)
    for i, f in enumerate(new):
        if i not in match:
            dn[f['digest']].append(i)
    for j, f in enumerate(ref):
        if j not in used:
            dr[f['digest']].append(j)
    for d, l in dn.items():
        r = dr.get(d, [])
        if len(l) == len(r):
            for i, j in zip(l, r):
                add(i, j)
    bydig = len(match) - byname
    # between two paired neighbours with the same number of unpaired functions on both sides
    order = sorted(match)
    byplace = 0
    for x, y in zip(order, order[1:]):
        jx, jy = match[x], match[y]
        if y - x == jy - jx and 1 < y - x <= 12:
            for k in range(1, y - x):
                if x + k not in match and jx + k not in used:
                    a, b = new[x + k]['size'], ref[jx + k]['size']
                    if not new[x + k]['name'] and 0.6 <= (a + 8) / (b + 8) <= 1.7:
                        add(x + k, jx + k)
                        byplace += 1
    cnt, byt = collections.Counter(), collections.Counter()
    with open(out, 'w') as o:
        o.write('kind\taddress\tsize\tname\tref address\tref size\tcallers\n')
        for i, f in enumerate(new):
            if i in match:
                r = ref[match[i]]
                k = 'same' if r['digest'] == f['digest'] else 'size' if abs(r['size'] - f['size']) <= 16 else 'changed'
                o.write(f"{k}\t0x{f['a']:x}\t{f['size']}\t{f['name'] or r['name']}\t0x{r['a']:x}\t{r['size']}\t{f['callers']}\n")
            else:
                k = 'new'
                o.write(f"{k}\t0x{f['a']:x}\t{f['size']}\t{f['name']}\t\t\t{f['callers']}\n")
            u = '' if f['name'] else ' unnamed'
            cnt[k + u] += 1
            byt[k + u] += f['size']
    print(f'new module {len(new)} functions, reference {len(ref)}; paired by name {byname}, by pseudocode {bydig}, by place {byplace}')
    for k in sorted(cnt):
        print(f'  {k:16} {cnt[k]:6} functions {byt[k]:9} bytes')
    print(f'  reference only   {len(ref) - len(used):6} functions')


if __name__ == '__main__':
    if len(sys.argv) < 5:
        sys.exit(__doc__)
    {'index': index, 'pair': pair}[sys.argv[1]](*sys.argv[2:5])
