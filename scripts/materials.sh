#!/usr/bin/env bash
# The materials layer's game part: normal maps and reflection values made from the player's own install (tools/gen_materials.py)
# into a System folder. Called by linux-package.sh, windows-package.sh and android-data.sh.
#   scripts/materials.sh <System folder> [install]     (install: default DS9_GAME_DIR or the Wine prefix copy)
#   -> NabNrm_<texture package>.u (about 130 MB; about 280 MB when made from the larger textures by scripts/hd.sh) and DS9Materials.txt there
# Made anew only when older than the generator or its list (FORCE=1: always). Needs python3 with NumPy, SciPy and Pillow; without
# them it says so and does nothing (the game then plays without materials).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sys="${1:?usage: materials.sh <System folder> [install]}"
game="${2:-${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}}"
gen="$GAME_FOLDER/tools/gen_materials.py"; list="$GAME_FOLDER/src/materials/ds9-materials.txt"; t="$sys/DS9Materials.txt"
if [[ "${FORCE:-0}" != 1 && -f "$t" && "$t" -nt "$gen" && "$t" -nt "$list" ]] && ls "$sys"/NabNrm_*.u > /dev/null 2>&1; then
  echo "materials: kept ($(grep -c = "$t") normal maps)"; exit 0
fi
if ! python3 -c 'import numpy, scipy.ndimage, PIL.Image' 2> /dev/null; then
  echo "materials: not made, python3 lacks NumPy, SciPy or Pillow (Debian/Ubuntu: python3-numpy python3-scipy python3-pil; Fedora: python3-numpy python3-scipy python3-pillow; Arch: python-numpy python-scipy python-pillow). The game plays without them."
  exit 0
fi
tmp="$(mktemp -d "$sys/.materials.XXXXXX")"; trap 'rm -rf "$tmp"' EXIT
# from the larger pictures, when scripts/hd.sh has just made them (it calls this with its work folder): the relief then follows them
hd="${DS9_HD_WORK_FOR_MATERIALS:-}"; [[ -n "$hd" && -f "$hd/index.json" ]] || hd=""
python3 -I "$gen" generate --game "$game" --out "$tmp" ${hd:+--hd "$hd"} | tail -1 | sed "s# -> .*##; s#^#materials: #"
rm -f "$sys"/NabNrm_*.u "$t"; mv "$tmp"/NabNrm_*.u "$sys/"; mv "$tmp/DS9Materials.txt" "$t"
