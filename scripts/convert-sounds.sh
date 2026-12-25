#!/usr/bin/env bash
# The game's sound packages for 469e: tools/convert_pkg.py rewrites their IMA ADPCM sounds (nearly all of them) as Ogg
# Vorbis decoded to the exact length (tools/ds9_sounds.py; 469e's libsndfile ends every ADPCM sound in noise). A package
# already converted (newer than its source and the converter) is kept. Needs ffmpeg with libvorbis.
#   scripts/convert-sounds.sh [out dir]          default build/ds9/sounds; DS9_GAME_DIR: the install
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
game="${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}"
out="${1:-$repo/build/ds9/sounds}"; conv="$GAME_FOLDER/tools/convert_pkg.py"; n=0; kept=0
[[ -d "$game/sounds" ]] && compgen -G "$game/sounds/*.uax" > /dev/null || { echo "no sound packages in $game/sounds (set DS9_GAME_DIR)" >&2; exit 2; }
command -v ffmpeg > /dev/null || { echo "ffmpeg (with libvorbis) is needed to convert the sounds" >&2; exit 2; }
mkdir -p "$out"
for f in "$game"/sounds/*.uax; do
  d="$out/$(basename "$f")"
  if [[ -f "$d" && "$d" -nt "$f" && "$d" -nt "$conv" && "$d" -nt "$GAME_FOLDER/tools/ds9_sounds.py" ]]; then kept=$((kept + 1)); continue; fi
  python3 -I "$conv" "$f" "$d.tmp" > /dev/null && mv "$d.tmp" "$d" || { echo "not converted: $(basename "$f")" >&2; rm -f "$d.tmp"; continue; }
  n=$((n + 1))
done
for d in "$out"/*.uax; do [[ -f "$game/sounds/$(basename "$d")" ]] || rm -f "$d"; done
echo "Sounds: $n converted, $kept kept ($(du -shL "$out" | cut -f1))"
