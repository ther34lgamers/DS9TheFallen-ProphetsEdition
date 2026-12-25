#!/usr/bin/env python3
"""Cross references of one of the game's modules, for the code audit.

  audit_xref.py build  <module.dll> <index.tsv of audit_index.py> <out.pickle>
  audit_xref.py callers <pickle> <address | name part>...      who calls it (jump stubs followed), also by address taken
  audit_xref.py callees <pickle> <address | name part>...      what it calls, imports named, vtable calls as [+offset]
  audit_xref.py string <pickle> <regex>                        functions that use a matching string
  audit_xref.py field  <pickle> <hex offset> [reads|writes]    functions with an instruction on [reg + offset]
  audit_xref.py show   <pickle> <decompile directory> <address | name part>...   the pseudocode, header trimmed

Linear disassembly of each function's range. Everything read is data.
"""
import bisect, collections, os, pickle, re, struct, sys


def build(dll, tsv, out):
    import pefile, capstone
    pe = pefile.PE(dll)
    base = pe.OPTIONAL_HEADER.ImageBase
    img = pe.get_memory_mapped_image()
    imps = {}
    for d in pe.DIRECTORY_ENTRY_IMPORT:
        for i in d.imports:
            imps[i.address] = (d.dll.decode().split('.')[0] + '!' + (i.name or b'#%d' % (i.ordinal or 0)).decode())
    ex = collections.defaultdict(list)
    for s in pe.DIRECTORY_ENTRY_EXPORT.symbols:
        if s.name:
            ex[base + s.address].append(s.name.decode())
    funcs = {}
    for l in open(tsv).read().split('\n')[1:]:
        if l:
            a, size, n, *_ = l.split('\t')
            funcs[int(a, 16)] = (n or 'FUN_' + a[2:], int(size))
    end = base + len(img)
    md = capstone.Cs(capstone.CS_ARCH_X86, capstone.CS_MODE_32)
    md.detail = False
    def stub(a):
        for _ in range(6):
            o = a - base
            if 0 <= o < len(img) - 5 and img[o] == 0xE9:
                a = (a + 5 + struct.unpack('<i', img[o + 1:o + 5])[0]) & 0xFFFFFFFF
            else:
                break
        return a
    def cstr(a):
        o = a - base
        if not (0 < o < len(img)):
            return None
        e = img.find(b'\0', o, o + 300)
        s = img[o:e] if e > o else b''
        if len(s) >= 3 and all(32 <= c < 127 or c in (9, 10, 13) for c in s):
            return s.decode()
        return None
    starts = sorted(funcs)
    calls, refs, strings, fields = collections.defaultdict(list), collections.defaultdict(list), collections.defaultdict(list), collections.defaultdict(list)
    callees = collections.defaultdict(list)
    for k, a in enumerate(starts):
        # the gap to the next function holds the rest of a body Ghidra split off (catch blocks, jump tables): the own size is used
        n = funcs[a][1]
        for i in md.disasm(img[a - base:a - base + n], a):
            op = i.op_str
            if i.mnemonic in ('call', 'jmp') and op.startswith('0x'):
                t = stub(int(op, 16))
                if not (a <= t < a + n):
                    calls[t].append(i.address)
                    callees[a].append((i.address, t))
            elif i.mnemonic == 'call':
                m = re.search(r'\[(0x[0-9a-f]+)\]', op)
                if m and int(m.group(1), 16) in imps:
                    callees[a].append((i.address, imps[int(m.group(1), 16)]))
                else:
                    callees[a].append((i.address, op))
            for x in re.findall(r'0x([0-9a-f]{7,8})\b', op):
                v = int(x, 16)
                if base <= v < end and i.mnemonic not in ('call', 'jmp') and not i.mnemonic.startswith('j'):
                    t = stub(v)
                    if t in funcs:
                        refs[t].append(i.address)
                    else:
                        s = cstr(v)
                        if s:
                            strings[s].append(i.address)
                        refs[v].append(i.address)
                        if v in imps:
                            refs[imps[v]].append(i.address)
            m = re.search(r'\[(?:e\w\w)(?: \+ e\w\w(?:\*\d)?)? \+ (0x[0-9a-f]+|\d)\]', op)
            if m and 'ebp' not in op and 'esp' not in op:
                dst = op.split(',')[0]
                w = ('[' in dst and (i.mnemonic.startswith(('mov', 'fst', 'or', 'and', 'add', 'sub', 'inc', 'dec', 'fist'))))
                fields[int(m.group(1), 0)].append((i.address, 'w' if w else 'r', f'{i.mnemonic} {op}'))
    pickle.dump(dict(base=base, funcs=funcs, starts=starts, calls=dict(calls), refs=dict(refs), strings=dict(strings),
                     fields=dict(fields), callees=dict(callees), exports=dict(ex)), open(out, 'wb'))
    print(len(funcs), 'functions,', sum(map(len, calls.values())), 'calls,', len(strings), 'strings')


class X:
    def __init__(self, p):
        self.__dict__.update(pickle.load(open(p, 'rb')))

    def at(self, va):
        i = bisect.bisect_right(self.starts, va) - 1
        return self.starts[i] if i >= 0 else 0

    def name(self, a):
        return f'0x{a:x} {self.funcs[a][0]} ({self.funcs[a][1]})' if a in self.funcs else (hex(a) if isinstance(a, int) else a)

    def find(self, q):
        if re.fullmatch(r'(0x)?[0-9a-fA-F]{8}', q):
            a = int(q, 16)
            return [a] if a in self.funcs else [self.at(a)]
        return [a for a in self.starts if re.search(q, self.funcs[a][0])]


def main():
    c = sys.argv[1]
    if c == 'build':
        return build(*sys.argv[2:5])
    x = X(sys.argv[2])
    if c == 'callers':
        for q in sys.argv[3:]:
            for a in x.find(q):
                print(x.name(a))
                for s in sorted(set(x.calls.get(a, []))):
                    print(f'    {s:x} in', x.name(x.at(s)))
                for s in sorted(set(x.refs.get(a, []))):
                    print(f'    {s:x} (address taken) in', x.name(x.at(s)))
    elif c == 'callees':
        for q in sys.argv[3:]:
            for a in x.find(q):
                print(x.name(a))
                for s, t in x.callees.get(a, []):
                    print(f'    {s:x}', x.name(t) if isinstance(t, int) else t)
    elif c == 'string':
        for s in sorted(x.strings):
            if re.search(sys.argv[3], s):
                print(repr(s), '; '.join(sorted({x.name(x.at(v)) for v in x.strings[s]})))
    elif c == 'field':
        want = {'reads': 'r', 'writes': 'w'}.get(sys.argv[4] if len(sys.argv) > 4 else '', 'rw')
        g = collections.defaultdict(list)
        for va, rw, t in x.fields.get(int(sys.argv[3], 16), []):
            if rw in want:
                g[x.at(va)].append(f'{va:x} {rw} {t}')
        for a in sorted(g):
            print(x.name(a))
            for t in g[a][:6]:
                print('    ' + t)
    elif c == 'show':
        for q in sys.argv[4:]:
            for a in x.find(q):
                t = open(os.path.join(sys.argv[3], 'functions', f'0x{a:08x}.c'), errors='replace').read()
                print('//', x.name(a))
                print(t.partition('// pseudocode:')[2].partition('\n')[2].strip() + '\n')
    else:
        sys.exit(__doc__)


if __name__ == '__main__':
    main()
