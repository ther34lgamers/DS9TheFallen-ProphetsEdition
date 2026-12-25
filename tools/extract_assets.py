#!/usr/bin/env python3
"""Recreate the asset files that `#exec ... import` lines in UnrealScript sources refer to, by
exporting the corresponding objects from the *shipped compiled package* with UCC (batchexport).

  extract_assets.py --tree <build tree> --pkgs Engine UWindow UBrowser
where <build tree> looks like  <tree>/System64/ucc-bin-amd64, <tree>/System/<pkg>.u (shipped),
<tree>/<Pkg>/Classes/*.uc (sources to compile), <tree>/home (sandbox HOME).

For every `#exec Texture Import File=X Name=N [Group=G]` it exports N from <pkg>.u (pcx and bmp,
whichever the File extension needs) and copies it to <tree>/<Pkg>/<X>. `Font Import` and other
import kinds are listed as unresolved (reported, not guessed).

Another UCC (469e's Mac app's, scripts/build-scripts.sh): --ucc <path in the tree> (default
System64/ucc-bin-amd64), --profile <its folder in the sandbox HOME> (default .utpg), --env NAME=VALUE for UCC only
(DYLD_INSERT_LIBRARIES: given to Python itself, it would load the library into Python too).
"""
import argparse, os, re, shutil, subprocess, sys

def execs(src_dir):
    out = []
    for f in sorted(os.listdir(src_dir)):
        if not f.endswith(".uc"):
            continue
        for ln, line in enumerate(open(os.path.join(src_dir, f), encoding="latin-1"), 1):
            if line.lstrip().lower().startswith("#exec"):
                out.append((f, ln, line.strip()))
    return out

def kv(line):
    d = {}
    for m in re.finditer(r'(\w+)=("[^"]*"|\S+)', line):
        d[m.group(1).lower()] = m.group(2).strip('"')
    return d

def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--tree", required=True)
    ap.add_argument("--pkgs", nargs="+", required=True)
    ap.add_argument("--ucc", default="System64/ucc-bin-amd64")
    ap.add_argument("--profile", default=".utpg")
    ap.add_argument("--env", action="append", default=[], metavar="NAME=VALUE")
    a = ap.parse_args()
    tree = os.path.abspath(a.tree)
    home = os.path.join(tree, "home")
    env = dict(os.environ, HOME=home)
    env.update(e.split("=", 1) for e in a.env)
    ucc = os.path.join(tree, a.ucc)
    unresolved, made = [], 0
    for pkg in a.pkgs:
        src = os.path.join(tree, pkg, "Classes")
        need = []
        for f, ln, line in execs(src):
            low = line.lower()
            m = re.match(r"#exec\s+(texture|font)\s+import", low)
            if m:
                d = kv(line)
                if "file" in d:
                    fpath = d["file"].replace("\\", "/")
                    name = d.get("name") or os.path.splitext(os.path.basename(fpath))[0]
                    need.append((fpath, name, d.get("group"), m.group(1)))
                    continue
            unresolved.append(f"{pkg}/{f}:{ln}: {line}")
        exts = sorted({os.path.splitext(n[0])[1].lower().lstrip(".") for n in need})
        for ext in exts:
            subprocess.run([ucc if os.name == "nt" else "./" + os.path.basename(ucc), "batchexport", pkg + ".u", "Texture", ext,
                            os.path.join(home, a.profile, "export", pkg, "Textures")],
                           cwd=os.path.dirname(ucc), env=env, timeout=120,
                           stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
        exp = os.path.join(home, a.profile, "export", pkg, "Textures")
        index = {}
        for root, _, fs in os.walk(exp):
            for fn in fs:
                index[fn.lower()] = os.path.join(root, fn)
        for file, name, group, kind in need:
            ext = os.path.splitext(file)[1]
            keys = []
            if kind == "font":
                keys.append(f"{name}.Texture0{ext}")
            if group:
                keys.append(f"{group}.{name}{ext}")
            keys.append(f"{name}{ext}")
            hit = next((index[k.lower()] for k in keys if k.lower() in index), None)
            if not hit and kind == "font":   # page textures are numbered globally: <Font>.Texture<N>.<ext>
                pre = f"{name}.texture".lower()
                cands = sorted(k for k in index if k.startswith(pre) and k.endswith(ext.lower()))
                hit = index[cands[0]] if cands else None
            if not hit:
                unresolved.append(f"{pkg}: texture {name} -> {file}: not found among exports")
                continue
            dst = os.path.join(tree, pkg, file)
            os.makedirs(os.path.dirname(dst), exist_ok=True)
            shutil.copyfile(hit, dst)
            made += 1
    print(f"asset files created: {made}")
    for u in unresolved:
        print("UNRESOLVED", u)

if __name__ == "__main__":
    sys.exit(main())
