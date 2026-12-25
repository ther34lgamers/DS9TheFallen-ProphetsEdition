#!/usr/bin/env python3
"""Compare the compiled UnrealScript of two builds of the same packages, function by function, token by token.

  bytecode_diff.py <original System dir> <port System dir> <Pkg> [Pkg ...] [--show]

Reads every Function and State export of <Pkg>.u in both folders (UT-lineage bytecode, packages v68/69; 32- and 64-bit
builds: object references count 4 or 8 bytes towards ScriptSize, both are tried) into tokens with object and name
references resolved to names, jump offsets dropped, constant conversions folded (469e's UCC folds `float(40)` to 40.0)
and the padding before a state's label table removed. Prints per package how many functions are identical; --show
prints each differing function as expressions (natives 144-185 as operators: `/` integer, `/.` float division).

Written for the audit of 2026-12-02 (docs/AUDIT.md, "the script packages against the original's bytecode"): it found
where 469e's compiler picks another operator than the game's compiler did for the same source. Output is data from the
game's packages.
"""
import os, sys, struct, difflib
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', '..', 'tools'))
import uepkg
class BC:
    def __init__(s,pkg,data,pos,ptr):
        s.p=pkg; s.d=data; s.i=pos; s.ptr=ptr; s.mem=0; s.out=[]
    def b(s): v=s.d[s.i]; s.i+=1; s.mem+=1; return v
    def w(s): v=struct.unpack_from('<H',s.d,s.i)[0]; s.i+=2; s.mem+=2; return v
    def dw(s): v=struct.unpack_from('<i',s.d,s.i)[0]; s.i+=4; s.mem+=4; return v
    def f(s): v=struct.unpack_from('<f',s.d,s.i)[0]; s.i+=4; s.mem+=4; return v
    def ci(s):
        r=uepkg.Reader(s.d,s.i); v=r.ci(); s.i=r.p; return v
    def obj(s):
        v=s.ci(); s.mem+=s.ptr
        if v==0: return 'none'
        return (s.p.imports[-v-1]['name'] if v<0 else s.p.exports[v-1]['name']).lower()
    def name(s):
        v=s.ci(); s.mem+=4; return s.p.names[v].lower()
    def expr(s):
        op=s.b(); o=s.out
        if op in (0,1,2,0x29): o.append(f'v{op}:{s.obj()}')
        elif op==4: o.append('ret'); s.expr()
        elif op==5: o.append(f'switch{s.b()}'); s.expr()
        elif op==6: s.w(); o.append('jmp')
        elif op==7: s.w(); o.append('jif'); s.expr()
        elif op==8: o.append('stop')
        elif op==9: o.append(f'assert'); s.w(); s.expr()
        elif op==0xA:
            n=s.w(); o.append('case')
            if n!=0xFFFF: s.expr()
        elif op==0xB: o.append('nothing')
        elif op==0xC:
            o.append('labels')
            while True:
                n=s.name(); s.dw()
                o.append('L:'+n)
                if n=='none': break
        elif op==0xD: o.append('goto'); s.expr()
        elif op==0xE: o.append('eat'); s.expr()
        elif op==0xF: o.append('let'); s.expr(); s.expr()
        elif op==0x10: o.append('dynel'); s.expr(); s.expr()
        elif op==0x11: o.append('new'); s.expr(); s.expr(); s.expr(); s.expr()
        elif op==0x12: o.append('classctx'); s.expr(); s.w(); s.b(); s.expr()
        elif op==0x13: o.append('metacast:'+s.obj()); s.expr()
        elif op==0x14: o.append('letbool'); s.expr(); s.expr()
        elif op==0x16: o.append(')')
        elif op==0x17: o.append('self')
        elif op==0x18: o.append('skip'); s.w(); s.expr()
        elif op==0x19: o.append('ctx'); s.expr(); s.w(); s.b(); s.expr()
        elif op==0x1A: o.append('arr'); s.expr(); s.expr()
        elif op in (0x1B,0x1C,0x38):
            o.append(('vcall:'+s.name()) if op!=0x1C else ('fcall:'+s.obj())) if op!=0x38 else o.append('gcall:'+s.name())
            s.params()
        elif op==0x1D: o.append(f'int:{s.dw()}')
        elif op==0x1E: o.append(f'float:{s.f():.6g}')
        elif op==0x1F:
            e=s.d.index(b'\0',s.i); t=s.d[s.i:e].decode('latin-1'); s.mem+=e+1-s.i; s.i=e+1; o.append('str:'+t)
        elif op==0x20: o.append('objc:'+s.obj())
        elif op==0x21: o.append('name:'+s.name())
        elif op==0x22: o.append(f'rot:{s.dw()},{s.dw()},{s.dw()}')
        elif op==0x23: o.append(f'vec:{s.f():.6g},{s.f():.6g},{s.f():.6g}')
        elif op==0x24: o.append(f'byte:{s.b()}')
        elif op==0x25: o.append('int:0')
        elif op==0x26: o.append('int:1')
        elif op==0x27: o.append('true')
        elif op==0x28: o.append('false')
        elif op==0x2A: o.append('noobj')
        elif op==0x2C: o.append(f'int:{s.b()}')
        elif op==0x2D: o.append('boolvar'); s.expr()
        elif op==0x2E: o.append('cast:'+s.obj()); s.expr()
        elif op==0x2F: o.append('iter'); s.expr(); s.w()
        elif op==0x30: o.append('iterpop')
        elif op==0x31: o.append('iternext')
        elif op in (0x32,0x33): o.append(f'scmp{op}:'+s.obj()); s.expr(); s.expr()
        elif op==0x34:
            t=[]
            while True:
                c=s.w()
                if c==0: break
                t.append(chr(c))
            o.append('ustr:'+''.join(t))
        elif op==0x36: o.append('member:'+s.obj()); s.expr()
        elif 0x39<=op<0x60: o.append(f'conv{op:x}'); s.expr()
        elif 0x60<=op<0x70: n=(op-0x60)*256+s.b(); o.append(f'nat{n}'); s.params()
        elif op>=0x70: o.append(f'nat{op}'); s.params()
        else: raise ValueError(f'op {op:#x} at {s.i-1}')
        return op
    def params(s):
        while True:
            if s.expr()==0x16: break
def func_tokens(pkg,ex,ptr):
    d=pkg.data; r=uepkg.Reader(d,ex['offset'])
    if ex['flags'] & 0x02000000:
        node=r.ci(); r.ci(); r.p+=8; r.p+=4
        if node: r.ci()
    while pkg.names[r.ci()]!='None': raise ValueError('props')
    r.ci(); r.ci()                     # SuperField, Next
    r.ci(); r.ci(); r.ci()             # ScriptText, Children, FriendlyName
    r.i32(); r.i32(); size=r.i32()
    bc=BC(pkg,d,r.p,ptr)
    while bc.mem<size: bc.expr()
    if bc.mem!=size: raise ValueError(f'mem {bc.mem} != {size}')
    return bc.out
def fold(t):
    out=[]; i=0
    conv={'conv3f':('int','float'),'conv3a':('byte','int'),'conv3c':('byte','float'),'conv3d':('int','byte'),'conv43':('float','byte'),'conv44':('float','int')}
    while i<len(t):
        x=t[i]
        if x in conv and i+1<len(t) and t[i+1].startswith(conv[x][0]+':'):
            v=float(t[i+1].split(':',1)[1]); tgt=conv[x][1]
            out.append(f'{tgt}:{int(v) if tgt!="float" else f"{v:.6g}"}' ); i+=2; continue
        if x.startswith('float:'): x='float:'+f'{float(x[6:]):.6g}'
        out.append(x); i+=1
    # padding: 'nothing' runs before the label table or at the end
    j=len(out)
    k=out.index('labels') if 'labels' in out else len(out)
    a=k
    while a>0 and out[a-1]=='nothing': a-=1
    out=out[:a]+out[k:]
    while out and out[-1]=='nothing': out.pop()
    return out
def all_funcs(path):
    p=uepkg.Package(path); out={}; err={}
    for ex in p.exports:
        if p.class_name_of(ex['cls']) not in ('Function','State') or ex['size']<=0: continue
        k=(p.outer_path(ex).lower(),ex['name'].lower())
        res=None
        for ptr in (4,8):
            try: res=func_tokens(p,ex,ptr); break
            except Exception as e: last=e
        if res is None: err[k]=str(last)
        else: out[k]=fold(res)
    return out,err
OPN={144:'*',145:'/',146:'+',147:'-',150:'<',151:'>',152:'<=',153:'>=',154:'==',155:'!=',171:'*.',172:'/.',174:'+.',175:'-.',176:'<.',177:'>.',178:'<=.',179:'>=.',180:'==.',181:'!=.',169:'-.u',143:'-u',173:'%.',
     158:'*=',159:'/=',161:'+=',162:'-=',182:'*=.',183:'/=.',184:'+=.',185:'-=.',132:'&&',130:'||',129:'!',148:'%',149:'abs?'}
CONV={0x39:'vec',0x3a:'int',0x3b:'bool',0x3c:'float',0x3d:'byte',0x3e:'bool',0x3f:'float',0x40:'byte',0x41:'int',0x42:'float',0x43:'byte',0x44:'int',0x45:'bool',0x46:'obj?',0x47:'bool',0x48:'bool',0x49:'byte',0x4a:'int',0x4b:'bool',0x4c:'float',0x4d:'str2v',0x4e:'str2r',0x52:'str',0x53:'str',0x54:'str',0x55:'str',0x56:'str',0x57:'str',0x58:'str',0x59:'str',0x5a:'str',0x5b:'rot2v',0x5c:'str'}
def render(toks):
    it=iter(toks); out=[]
    def ex():
        t=next(it)
        if t==')': return ')'
        if t.startswith('nat'):
            n=int(t[3:]); a=[]
            while True:
                x=ex()
                if x==')': break
                a.append(x)
            if n in OPN and len(a)==2: return f'({a[0]} {OPN[n]} {a[1]})'
            if n in OPN and len(a)==1: return f'{OPN[n]}{a[0]}'
            return f'nat{n}({", ".join(a)})'
        if t.startswith(('vcall:','fcall:','gcall:')):
            a=[]
            while True:
                x=ex()
                if x==')': break
                a.append(x)
            return f'{t.split(":",1)[1]}({", ".join(a)})'
        if t.startswith('conv'): return f'{CONV.get(int(t[4:],16),t)}<{ex()}>'
        if t in ('let','letbool'): a=ex(); b=ex(); return f'{a} = {b}'
        if t=='ctx': a=ex(); b=ex(); return f'{a}.{b}'
        if t.startswith('member:'): return f'{ex()}.{t[7:]}'
        if t=='arr': a=ex(); b=ex(); return f'{b}[{a}]'
        if t in ('jif',): return f'IFNOT {ex()}'
        if t=='ret': return f'RETURN {ex()}'
        if t=='boolvar': return ex()
        if t.startswith(('cast:','metacast:')): return f'{t}({ex()})'
        if t=='skip': return ex()
        if t.startswith('v'): return t.split(':',1)[1]
        return t
    try:
        while True: out.append(ex())
    except StopIteration: pass
    return out
if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if not a.startswith('--')]; show = '--show' in sys.argv
    if len(args) < 3: sys.exit(__doc__)
    O, P = args[0], args[1]
    for pk in args[2:]:
        a, ea = all_funcs(os.path.join(O, pk + '.u')); b, eb = all_funcs(os.path.join(P, pk + '.u'))
        diff = [k for k in a if k in b and a[k] != b[k]]
        print(f'{pk}: {len(a)} functions and states ({len(ea)} unreadable), port {len(b)} ({len(eb)} unreadable); '
              f'identical {sum(1 for k in a if k in b and a[k] == b[k])}, differ {len(diff)}, missing in port {len([k for k in a if k not in b])}')
        if show:
            for k in diff:
                print(f'=== {k[0]}.{k[1]}')
                for l in difflib.unified_diff(render(a[k]), render(b[k]), n=0, lineterm=''):
                    if not l.startswith(('---', '+++', '@@')): print('  ', l)
