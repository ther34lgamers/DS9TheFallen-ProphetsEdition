#!/usr/bin/env bash
# Larger textures that are already made (scripts/hd-remote.sh or tools/gen_hd.py: build/ds9/hd/recipe/hd4 and hd2) put into a
# System folder, with the materials' normal maps made from them. For the Windows folder and the Android data folder; players
# make theirs with scripts/hd.sh.
#   scripts/hd-install.sh <System folder> [pack] [materials]
#     pack: a folder with DS9HD.txt and NabHD_*.u, or 4 / 2 for build/ds9/hd/recipe/hd4 / hd2 (default 4); none takes them out
#     materials: the folder of their normal maps (default build/ds9/materials-hd; left as they are when it is not there)
# Called by windows-package.sh and android-data.sh when DS9_HD_PACK is set (the same values).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"; repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
sys="${1:?usage: hd-install.sh <System folder> [pack] [materials]}"; pack="${2:-4}"; mats="${3:-$repo/build/ds9/materials-hd}"
[[ -d "$sys" ]] || { echo "hd-install: no folder $sys" >&2; exit 2; }
if [[ "$pack" == none ]]; then rm -f "$sys"/NabHD_*.u "$sys/DS9HD.txt"; echo "hd-install: taken out of $sys"; exit 0; fi
[[ "$pack" == 4 || "$pack" == 2 ]] && pack="$repo/build/ds9/hd/recipe/hd$pack"
[[ -f "$pack/DS9HD.txt" ]] || { echo "hd-install: no pack at $pack (scripts/hd-remote.sh makes them)" >&2; exit 2; }
rsync -rt --delete --include='NabHD_*.u' --include='DS9HD.txt' --exclude='*' "$pack/" "$sys/"
if [[ -f "$mats/DS9Materials.txt" ]]; then rsync -rt --delete --include='NabNrm_*.u' --include='DS9Materials.txt' --exclude='*' "$mats/" "$sys/"
else echo "hd-install: no normal maps at $mats: the folder's own stay" >&2; fi
echo "hd-install: $(grep -c "^[^#].*=" "$sys/DS9HD.txt") larger textures, $(du -ch "$sys"/NabHD_*.u | tail -1 | cut -f1); normal maps $(du -ch "$sys"/NabNrm_*.u 2>/dev/null | tail -1 | cut -f1) in $sys"
