#!/usr/bin/env python3
"""Copy the Python tools the Kit runs, and every module they import, into one folder (the Kit's flat layout: scripts/linux-package.sh, scripts/windows-package.sh).

  kit_tools.py <tool folder>... -- <destination> <module>...

The imports are followed through all the tool folders (the game's tools, then the shared ones); the standard library and optional modules (NumPy)
are not found there and left alone. The data files the tools read beside themselves (c3d_schema.json) are copied too.
"""
import ast, os, shutil, sys

a = sys.argv[1:]; i = a.index("--")
dirs, dst, todo, seen = a[:i], a[i + 1], list(a[i + 2:]), set()
os.makedirs(dst, exist_ok=True)
while todo:
    m = todo.pop()
    if m in seen: continue
    path = next((os.path.join(d, m + ".py") for d in dirs if os.path.isfile(os.path.join(d, m + ".py"))), None)
    if not path: continue
    seen.add(m); shutil.copy2(path, dst)
    for n in ast.walk(ast.parse(open(path, encoding="utf-8").read())):
        if isinstance(n, ast.Import): todo += [x.name.split(".")[0] for x in n.names]
        elif isinstance(n, ast.ImportFrom) and n.module and not n.level: todo.append(n.module.split(".")[0])
for d in dirs:
    for f in os.listdir(d):
        if f.endswith(".json"): shutil.copy2(os.path.join(d, f), dst)
print(f"kit: {len(seen)} Python tools")
