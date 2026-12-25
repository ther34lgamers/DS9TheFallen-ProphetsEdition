#!/usr/bin/env python3
"""3-way merge of UnrealScript class sources: NAB (ours) + OldUnreal 469 (theirs), base = stock UT.

For each package/class (case-insensitive filename match) uses `git merge-file`:
  merged = merge(ours=NAB, base=UT, theirs=469)
so NAB's own edits and 469's fixes both survive, and genuine overlaps are left as
conflict markers for manual resolution. Output is LF-normalised.

Usage:
  python3 -I tools/merge_scripts.py --nab src/scripts/original --base build/ut-base/ut436 \
      --theirs third_party/oldunreal-469f/sdk-linux --out src/scripts/nab-on-469 \
      --packages Core Engine Fire IpDrv IpServer UWindow UBrowser
Writes <out>/MERGE_REPORT.txt and prints a summary.
"""
import argparse
import os
import subprocess
import sys
import tempfile


def read_lf(path):
    with open(path, encoding="latin-1", newline="") as f:
        return f.read().replace("\r\n", "\n").replace("\r", "\n")


def _norm(block):
    out = []
    for l in block:
        l = l.split("//", 1)[0]
        l = " ".join(l.split())
        if l:
            out.append(l)
    return out


def auto_resolve(text):
    """Resolve diff3 conflict hunks that are only whitespace/comment differences.
    Returns (new_text, remaining_conflicts, auto_resolved)."""
    lines = text.split("\n")
    out, i, remaining, auto = [], 0, 0, 0
    while i < len(lines):
        if lines[i].startswith("<<<<<<< "):
            j = i + 1
            ours = []
            while not lines[j].startswith("||||||| "):
                ours.append(lines[j]); j += 1
            j += 1
            base = []
            while lines[j] != "=======":
                base.append(lines[j]); j += 1
            j += 1
            theirs = []
            while not lines[j].startswith(">>>>>>> "):
                theirs.append(lines[j]); j += 1
            end = j
            no, nb, nt = _norm(ours), _norm(base), _norm(theirs)
            if no == nb:
                out.extend(theirs); auto += 1
            elif nt == nb or no == nt:
                out.extend(ours if nt == nb else theirs); auto += 1
            else:
                out.extend(lines[i:end + 1]); remaining += 1
            i = end + 1
        else:
            out.append(lines[i]); i += 1
    return "\n".join(out), remaining, auto


def classes(root, pkg):
    d = os.path.join(root, pkg, "Classes")
    if not os.path.isdir(d):
        return {}
    return {f[:-3].lower(): os.path.join(d, f) for f in os.listdir(d) if f.endswith(".uc")}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--nab", required=True)
    ap.add_argument("--base", required=True)
    ap.add_argument("--theirs", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--packages", nargs="+", required=True)
    a = ap.parse_args()

    report, totals = [], dict(clean=0, conflicted=0, conflict_hunks=0, nab_only=0, t_only=0,
                              nab_base_only=0, deleted_by_nab=0, both_added=0, trivially_same=0)
    for pkg in a.packages:
        N, B, T = classes(a.nab, pkg), classes(a.base, pkg), classes(a.theirs, pkg)
        outdir = os.path.join(a.out, pkg, "Classes")
        os.makedirs(outdir, exist_ok=True)
        for k in sorted(set(N) | set(B) | set(T)):
            n, b, t = k in N, k in B, k in T
            name = os.path.basename(T[k] if t else (N[k] if n else B[k]))
            dst = os.path.join(outdir, name)
            note = None
            if n and b and t:
                with tempfile.TemporaryDirectory() as td:
                    pn, pb, pt = (os.path.join(td, x) for x in ("ours", "base", "theirs"))
                    for p, src in ((pn, N[k]), (pb, B[k]), (pt, T[k])):
                        with open(p, "w", encoding="latin-1", newline="") as f:
                            f.write(read_lf(src))
                    r = subprocess.run(["git", "merge-file", "-p", "--diff3", "-L", "NAB", "-L", "UT436", "-L", "469",
                                        pn, pb, pt], capture_output=True)
                    text = r.stdout.decode("latin-1")
                    if r.returncode < 0 or r.returncode > 127:
                        raise RuntimeError(f"git merge-file failed on {pkg}/{name}: {r.stderr!r}")
                    hunks = 0
                    if r.returncode:
                        text, hunks, auto = auto_resolve(text)
                        totals["auto_resolved"] = totals.get("auto_resolved", 0) + auto
                if hunks:
                    totals["conflicted"] += 1
                    totals["conflict_hunks"] += hunks
                    note = f"CONFLICT x{hunks}"
                else:
                    totals["clean"] += 1
            elif n and not b and not t:
                text, note = read_lf(N[k]), "NAB-only (kept)"
                totals["nab_only"] += 1
            elif t and not n and not b:
                text, note = read_lf(T[k]), "469-only (kept)"
                totals["t_only"] += 1
            elif n and t and not b:
                text, note = read_lf(N[k]), "added by BOTH NAB and 469 -> took NAB, review"
                totals["both_added"] += 1
            elif n and b and not t:
                text, note = read_lf(N[k]), "removed in 469, NAB still has -> kept NAB"
                totals["nab_base_only"] += 1
            elif b and t and not n:
                text, note = read_lf(T[k]), "deleted by NAB, 469 still has -> kept 469"
                totals["deleted_by_nab"] += 1
            else:  # only in base: both dropped it
                continue
            with open(dst, "w", encoding="latin-1", newline="") as f:
                f.write(text)
            if note:
                report.append(f"{pkg}/{name}: {note}")
    with open(os.path.join(a.out, "MERGE_REPORT.txt"), "w") as f:
        f.write("\n".join(report) + "\n")
    print(totals)
    return 0


if __name__ == "__main__":
    sys.exit(main())
