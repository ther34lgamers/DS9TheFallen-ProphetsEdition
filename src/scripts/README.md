# Star Trek: Deep Space Nine: The Fallen scripts

`original/` holds the **pristine** UnrealScript exported from the 20 packages in `system/` of a stock install (`tools/uepkg.py export-scripts`, byte for byte as stored, CRLF preserved): 1,428 classes. Do not edit; changes go in sibling directories so diffs against `original/` show exactly what was changed.

    for f in "$DS9_GAME_DIR"/system/*.u; do python3 -I tools/uepkg.py export-scripts "$f" src/scripts/original; done

As with every UE1 package, the text has no `defaultproperties` blocks: those are regenerated from class data (`tools/uepkg_defaults.py`).

Research use only (see docs/PORTING_PLAN.md). The sources are the works of The Collective, Simon & Schuster Interactive and Epic Games.

`ds9-on-469e/` is the base (Core, Engine, Fire, IpDrv) merged onto OldUnreal 469e; see its `DECISIONS.md`. `ds9-overrides/<Pkg>/Classes/` holds whole files that replace the pristine ones when a package is built from `original/` for 469e (edits are marked `DS9-on-469e`). Everything else is built straight from `original/` (`scripts/build-scripts.sh`).
