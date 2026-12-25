#!/usr/bin/env python3
"""Static check: does a tree of UnrealScript sources declare every Engine/Core member that NAB's
compiled packages import?  No compiler needed.

For each import path `<Pkg>.<Class>.<Member>[...]` found in NAB packages (System/*.u + Maps/*.nrf),
checks that <Class> exists in <srcroot>/<Pkg>/Classes and declares <Member> (var, function/event,
state, struct, enum, const).  Asset-style imports (textures, sounds, meshes, `Pkg.Group.Obj`) and
natives with no script declaration (Core.Class etc.) are reported separately / skipped.

Usage: check_symbols.py <srcroot> <Pkg> [<Pkg>...] [--maps N]
  Another game: set PKG_GLOBS to colon-separated globs (first: script packages; the rest: maps, limited by --maps).
  e.g. check_symbols.py src/scripts/original Engine Core        (self-test: should be ~0 missing)
       check_symbols.py build/merge-ours Engine Core
"""
import collections, glob, os, re, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__))))
import uepkg

GAME = os.path.expanduser(os.environ.get("NAB_GAME_DIR", "~/Games/Nerf Arena Blast"))


def strip(t):
    """Remove // and /* */ comments with a small scanner that respects "strings" and 'names'."""
    out, i, n = [], 0, len(t)
    while i < n:
        c = t[i]
        if c == "/" and i + 1 < n and t[i + 1] == "/":
            j = t.find("\n", i)
            i = n if j < 0 else j
        elif c == "/" and i + 1 < n and t[i + 1] == "*":
            j = t.find("*/", i + 2)
            i = n if j < 0 else j + 2
            out.append(" ")
        elif c in "\"'":
            j = i + 1
            while j < n and t[j] != c and t[j] != "\n":
                j += 2 if t[j] == "\\" else 1
            out.append(t[i:j + 1]); i = j + 1
        else:
            out.append(c); i += 1
    return "".join(out)


def declared(text):
    t = strip(text)
    names = set()
    for m in re.finditer(r"\bvar\b\s*(?:\([^)]*\))?([^;]*);", t):
        body = m.group(1)
        body = re.sub(r"<[^>]*>", "", body)        # array<...>
        body = re.sub(r"\benum\b[^{]*\{[^}]*\}", " ", body)
        for part in body.split(","):
            toks = re.findall(r"[A-Za-z_]\w*", part.split("[")[0])
            if toks:
                names.add(toks[-1].lower())
    for m in re.finditer(r"\b(?:function|event|delegate|operator|preoperator|postoperator)\b[^;{(]*?\b([A-Za-z_]\w*)\s*\(", t):
        names.add(m.group(1).lower())
    for m in re.finditer(r"\bstate\b\s*(?:\(\s*\))?\s+([A-Za-z_]\w*)", t, re.I):
        names.add(m.group(1).lower())
    for kw in ("enum", "struct", "const"):
        for m in re.finditer(r"\b%s\b\s+(?:\w+\s+)*?([A-Za-z_]\w*)\s*(?:[={\n]|extends\b)" % kw, t, re.I):
            names.add(m.group(1).lower())
    for m in re.finditer(r"\benum\b\s+\w+\s*\{([^}]*)\}", t):          # enum values
        for v in m.group(1).split(","):
            names.add(v.strip().split("=")[0].strip().lower())
    return names


def load_tree(root, pkg):
    d = os.path.join(root, pkg, "Classes")
    out = {}
    if os.path.isdir(d):
        for f in os.listdir(d):
            if f.endswith(".uc"):
                with open(os.path.join(d, f), encoding="latin-1") as fh:
                    out[f[:-3].lower()] = declared(fh.read())
    return out


def imp_path(p, i):
    parts, ref = [], i
    while True:
        im = p.imports[ref]
        parts.append(im["name"])
        if im["package"] == 0:
            break
        ref = -im["package"] - 1
    return list(reversed(parts))


def main():
    args = [a for a in sys.argv[1:]]
    nmaps = 10**6
    if "--maps" in args:
        k = args.index("--maps"); nmaps = int(args[k + 1]); del args[k:k + 2]
    root, pkgs = args[0], args[1:]
    trees = {p.lower(): load_tree(root, p) for p in pkgs}
    if os.environ.get("PKG_GLOBS"):          # another game: PKG_GLOBS="<dir>/system/*.u:<dir>/maps/*.dsm"
        globs = os.environ["PKG_GLOBS"].split(":")
        files = sorted(glob.glob(globs[0])) + [f for g in globs[1:] for f in sorted(glob.glob(g))[:nmaps]]
    else:
        files = sorted(glob.glob(GAME + "/System/*.u")) + sorted(glob.glob(GAME + "/Maps/*.nrf"))[:nmaps]
    if not files:
        sys.exit("no packages found (set NAB_GAME_DIR, or PKG_GLOBS for another game)")
    seen, missing, cls_missing, who = set(), collections.Counter(), collections.Counter(), collections.defaultdict(set)
    assets = 0
    for f in files:
        try:
            p = uepkg.Package(f)
        except Exception:
            continue
        for i, im in enumerate(p.imports):
            path = imp_path(p, i)
            if path[0].lower() not in trees or len(path) < 2:
                continue
            tree = trees[path[0].lower()]
            cname = path[1].lower()
            key = ".".join(path)
            if key.lower() in seen:
                continue
            seen.add(key.lower())
            if im["class_name"] in ("Texture", "Sound", "Palette", "LodMesh", "Mesh", "Music", "Package", "FireTexture") or (len(path) == 2 and im["class_name"] == "Package"):
                assets += 1
                continue
            if cname not in tree:
                if len(path) == 2:
                    cls_missing[key] += 1; who[key].add(os.path.basename(f))
                continue
            if len(path) >= 3 and path[2].lower() not in tree[cname]:
                missing[(key, im["class_name"])] += 1; who[(key, im["class_name"])].add(os.path.basename(f))
    print(f"scanned {len(files)} packages; distinct Engine/Core import paths checked: {len(seen)} (asset-style skipped: {assets})")
    print(f"MISSING members: {len(missing)}   MISSING classes: {len(cls_missing)}")
    for (k, c), n in sorted(missing.items(), key=lambda kv: kv[0][0].lower()):
        print(f"  member {c:15} {k}   e.g. {sorted(who[(k, c)])[0]}")
    for k in sorted(cls_missing):
        print(f"  class  {k}   e.g. {sorted(who[k])[0]}")


if __name__ == "__main__":
    main()
