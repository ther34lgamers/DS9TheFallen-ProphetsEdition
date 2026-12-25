#!/usr/bin/env python3
"""auto-empty <dir>: NAB side blank -> take 469 (see auto_empty).
List / show diff3 conflict hunks in merged .uc files.
  conflicts.py list <dir>               -> per-hunk sizes
  conflicts.py show <file> [n ...]      -> print hunk(s) (1-based) as ours / base / theirs
  conflicts.py take <file> <n> ours|theirs|both|base   -> resolve hunk n in place (n counts remaining hunks, 1-based)
"""
import os, sys, re
def parse(text):
    lines=text.split("\n"); segs=[]; i=0; buf=[]
    while i<len(lines):
        if lines[i].startswith("<<<<<<< "):
            segs.append(("t","\n".join(buf))) if False else None
            j=i+1; o=[]
            while not lines[j].startswith("||||||| "): o.append(lines[j]); j+=1
            j+=1; b=[]
            while lines[j]!="=======": b.append(lines[j]); j+=1
            j+=1; t=[]
            while not lines[j].startswith(">>>>>>> "): t.append(lines[j]); j+=1
            segs.append(("c",buf,o,b,t)); buf=[]; i=j+1
        else: buf.append(lines[i]); i+=1
    segs.append(("e",buf)); return segs
def hunks(text):
    return [s for s in parse(text) if s[0]=="c"]
def main(a):
    if a[1]=="list":
        for root,_,fs in os.walk(a[2]):
            for f in sorted(fs):
                p=os.path.join(root,f); h=hunks(open(p,encoding="latin-1",newline="").read())
                if h: print(f"{os.path.relpath(p,a[2])}: "+" ".join(f"[{len(x[2])}/{len(x[3])}/{len(x[4])}]" for x in h))
    elif a[1]=="show":
        t=open(a[2],encoding="latin-1",newline="").read(); h=hunks(t)
        for n in (map(int,a[3:]) if len(a)>3 else range(1,len(h)+1)):
            x=h[n-1]; print(f"=== hunk {n}/{len(h)}"); 
            for tag,blk in (("NAB",x[2]),("UT436",x[3]),("469",x[4])): print(f"--- {tag}"); print("\n".join(blk))
    elif a[1]=="take":
        p=a[2]; n=int(a[3]); how=a[4]
        t=open(p,encoding="latin-1",newline="").read(); lines=t.split("\n"); k=0; i=0; out=[]
        while i<len(lines):
            if lines[i].startswith("<<<<<<< "):
                k+=1; j=i+1; o=[]
                while not lines[j].startswith("||||||| "): o.append(lines[j]); j+=1
                j+=1; b=[]
                while lines[j]!="=======": b.append(lines[j]); j+=1
                j+=1; tt=[]
                while not lines[j].startswith(">>>>>>> "): tt.append(lines[j]); j+=1
                if k==n: out.extend({"ours":o,"theirs":tt,"both":o+tt,"base":b}[how])
                else: out.extend(lines[i:j+1])
                i=j+1
            else: out.append(lines[i]); i+=1
        open(p,"w",encoding="latin-1",newline="").write("\n".join(out))
def auto_empty(root):
    """Resolve every hunk whose NAB side is blank to the 469 side (NAB's older base lacks that code)."""
    n = 0
    for r, _, fs in os.walk(root):
        for f in sorted(fs):
            if not f.endswith(".uc"): continue
            p = os.path.join(r, f); t = open(p, encoding="latin-1", newline="").read()
            if "<<<<<<< " not in t: continue
            lines = t.split("\n"); out = []; i = 0
            while i < len(lines):
                if lines[i].startswith("<<<<<<< "):
                    j = i + 1; o = []
                    while not lines[j].startswith("||||||| "): o.append(lines[j]); j += 1
                    j += 1; b = []
                    while lines[j] != "=======": b.append(lines[j]); j += 1
                    j += 1; tt = []
                    while not lines[j].startswith(">>>>>>> "): tt.append(lines[j]); j += 1
                    if not any(x.strip() for x in o):
                        out.extend(tt); n += 1
                    else:
                        out.extend(lines[i:j + 1])
                    i = j + 1
                else:
                    out.append(lines[i]); i += 1
            open(p, "w", encoding="latin-1", newline="").write("\n".join(out))
    print("auto-resolved (NAB side empty -> 469):", n)

def _n(block):
    out = []
    for l in block:
        l = " ".join(l.split("//", 1)[0].split())
        if l: out.append(l)
    return out

def auto_subset(root):
    """Resolve hunks where every (normalised) NAB line already exists in the UT436 base side:
    NAB authored nothing new there (older base), so take 469."""
    n = 0
    for r, _, fs in os.walk(root):
        for f in sorted(fs):
            if not f.endswith(".uc"): continue
            p = os.path.join(r, f); t = open(p, encoding="latin-1", newline="").read()
            if "<<<<<<< " not in t: continue
            lines = t.split("\n"); out = []; i = 0
            while i < len(lines):
                if lines[i].startswith("<<<<<<< "):
                    j = i + 1; o = []
                    while not lines[j].startswith("||||||| "): o.append(lines[j]); j += 1
                    j += 1; b = []
                    while lines[j] != "=======": b.append(lines[j]); j += 1
                    j += 1; tt = []
                    while not lines[j].startswith(">>>>>>> "): tt.append(lines[j]); j += 1
                    if set(_n(o)) <= set(_n(b)):
                        out.extend(tt); n += 1
                    else:
                        out.extend(lines[i:j + 1])
                    i = j + 1
                else:
                    out.append(lines[i]); i += 1
            open(p, "w", encoding="latin-1", newline="").write("\n".join(out))
    print("auto-resolved (NAB lines all present in UT436 base -> 469):", n)

def put(path, n):
    """Replace remaining hunk n with the text on stdin (no trailing newline needed)."""
    repl = sys.stdin.read().rstrip("\n").split("\n")
    t = open(path, encoding="latin-1", newline="").read(); crlf = "\r\n" in t
    lines = t.replace("\r\n", "\n").split("\n"); out = []; i = 0; k = 0
    while i < len(lines):
        if lines[i].startswith("<<<<<<< "):
            k += 1; j = i
            while not lines[j].startswith(">>>>>>> "): j += 1
            out.extend(repl if k == n else lines[i:j + 1]); i = j + 1
        else:
            out.append(lines[i]); i += 1
    open(path, "w", encoding="latin-1", newline="").write(("\r\n" if crlf else "\n").join(out))

if len(sys.argv) > 1 and sys.argv[1] == "put":
    put(sys.argv[2], int(sys.argv[3]))
elif len(sys.argv) > 1 and sys.argv[1] == "auto-subset":
    auto_subset(sys.argv[2])
elif len(sys.argv) > 1 and sys.argv[1] == "auto-empty":
    auto_empty(sys.argv[2])
else:
    main(sys.argv)
