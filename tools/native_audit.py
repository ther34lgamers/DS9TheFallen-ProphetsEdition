#!/usr/bin/env python3
"""Every native function the game's scripts declare: where the original's body is and who runs it in the port.

  native_audit.py <pairs.tsv of Engine (audit_index.py pair)> <pairs.tsv of Core or -> > table.tsv

Columns: index, class.function, script parameters, the original's body (address, size), how it compares with UT 436
(same / size / changed / new, UT's size), port (implemented / wrapped / stand-in / 469e), the number of script lines that
call it (text count over the game's pristine sources, declarations left out), and 469e's declaration under the same index
(when it names another function: a clash).
"""
import collections, glob, os, re, sys
here = os.path.dirname(os.path.abspath(__file__))
game = os.path.dirname(here)
repo = os.path.dirname(os.path.dirname(game))
sys.path.insert(0, here)
from audit_index import demang

OPS = {}


def strip(t):
    return re.sub(r'//[^\n]*|/\*.*?\*/', ' ', t, flags=re.S)


def natives(root):
    out = []
    for f in sorted(glob.glob(os.path.join(root, '*', 'Classes', '*.uc'))):
        t = strip(open(f, encoding='latin-1').read())
        c = os.path.basename(f)[:-3]
        for m in re.finditer(r'\b(?:native|intrinsic)\s*(?:\(\s*(\d+)\s*\))?([^;{]*?)([A-Za-z_]\w*|[^\w\s(]+)\s*\(([^)]*)\)', t):
            pre = m.group(2).lower()
            if not re.search(r'\b(function|operator|preoperator|postoperator|event)\b', pre):
                continue
            out.append((int(m.group(1)) if m.group(1) else 0, c, m.group(3), ' '.join(m.group(4).split()),
                        f.split(os.sep)[-3], bool(re.search('operator', pre))))
    return out


def main():
    pairs = {}
    for p in sys.argv[1:3]:
        if p == '-':
            continue
        for l in open(p).read().split('\n')[1:]:
            if l:
                k, a, s, n, ra, rs, c = l.split('\t')
                if n:
                    pairs.setdefault(demang(n).lower(), (k, a, s, rs))
                    pairs.setdefault(demang(n).lower().split('::')[-1], (k, a, s, rs))
    src = os.path.join(game, 'src/native/DS9Native')
    txt = ''
    for f in os.listdir(src):
        txt += open(os.path.join(src, f), errors='replace').read() + '\n'
    done = {int(x) for x in re.findall(r'^DS9_\w*IMPLEMENTED\((\d+)', txt, re.M)}
    wrap = {int(x) for x in re.findall(r'GNatives\s*\[(\d+)\]\s*=[^=]', txt)}
    ours = natives(os.path.join(game, 'src/scripts/original'))
    ref = natives(os.path.join(repo, 'build/ut469e-shipped'))
    refi = {n[0]: n for n in ref if n[0]}
    refn = {(n[1].lower(), n[2].lower()) for n in ref}
    body = ''
    for f in glob.glob(os.path.join(game, 'src/scripts/original', '*', 'Classes', '*.uc')):
        body += strip(open(f, encoding='latin-1').read()) + '\n'
    words = collections.Counter(w.lower() for w in re.findall(r'\b([A-Za-z_]\w*)\s*\(', body))
    decl = collections.Counter(n[2].lower() for n in ours)
    print('index\tfunction\tpackage\tparameters\toriginal\tsize\tvs UT436\tUT size\tport\tcalls\t469e')
    tot = collections.Counter()
    for i, c, n, par, pkg, op in sorted(ours):
        b = None
        for pre in 'AU':
            b = b or pairs.get(f'{pre}{c}::exec{n}'.lower())
        b = b or pairs.get('exec' + n.lower()) or ('', '', '', '')
        port = 'implemented' if i in done else 'wrapped' if i in wrap else ''
        r = refi.get(i)
        if not port:
            port = '469e' if (i and r) or (c.lower(), n.lower()) in refn else 'stand-in' if i else 'missing'
        clash = f'{r[1]}.{r[2]}({r[3]})' if i and r and r[2].lower() != n.lower() else ''
        if r and not clash and len([x for x in par.split(',') if x.strip()]) != len([x for x in r[3].split(',') if x.strip()]):
            clash = f'other arity: ({r[3]})'
        calls = words[n.lower()] - decl[n.lower()] if not op else -1
        print('\t'.join(map(str, (i or 'by name', f'{c}.{n}', pkg, par, b[1], b[2], b[0], b[3], port, calls, clash))))
        tot[port, b[0] or 'no body found'] += 1
    for k in sorted(tot):
        print(f'{k[0]:12} {k[1]:14} {tot[k]}', file=sys.stderr)


main()
