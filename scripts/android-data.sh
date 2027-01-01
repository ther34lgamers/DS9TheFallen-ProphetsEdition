#!/usr/bin/env bash
# The data folder of the Android app, made on a PC from the player's own install and this repository's build: the APK carries
# only our own libraries, never game content and nothing of OldUnreal's (the app downloads the engine on the device).
#
#   scripts/android-data.sh [out dir]          default build/ds9/android-data  (about 700 MB)
#   scripts/android-push.sh [out dir]          then copies it to the device (/sdcard/DS9TheFallen)
#
# Needs the 19 packages built (scripts/linux-release.sh builds them with scripts/build-scripts.sh) and the game install
# (DS9_GAME_DIR, default the Wine prefix copy). The folder:
#   System/            the packages rebuilt for 469e (+ EngineFli.u), 469e's Editor.u, DS9.ini and DS9User.ini (the game's
#                      Default.ini/DefUser.ini with 469e's drivers; the app copies them into its private settings once),
#                      the materials (NabNrm_*.u, DS9Materials.txt; scripts/materials.sh)
#   SystemLocalized/   469e's text with the game's localization merged in (scripts/install-localization.sh)
#   Maps/              every map converted for 469e (tools/convert_pkg.py)
#   Textures/          the converted texture packages of the build
#   Sounds/            the game's sound packages, their IMA ADPCM sounds as Ogg Vorbis (scripts/convert-sounds.sh)
#   mp3/ int/          the game's own (MP3 music, dialogue tables), copied as they are
#   CustomMusic/       empty: the player's own MP3s for the title music option
#   DS9Android.txt     format, the commit it was made from, and every file with its size (the app checks the folder with it)
# Idempotent: maps already converted (newer than their source and the converter) are kept.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
game="${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}"
out="${1:-$repo/build/ds9/android-data}"; sand="$repo/build/ucc469e-ds9"; built="$sand/home/.utpg/System"
patch="$repo/third_party/oldunreal-469e/patch-linux-arm64"
FORMAT=1          # raise when the app needs a different folder layout
[[ -f "$built/DS9.u" ]] || { echo "build the packages first (scripts/build-scripts.sh with the full list)" >&2; exit 2; }
[[ -f "$game/system/Default.ini" ]] || { echo "no DS9 The Fallen install at $game (set DS9_GAME_DIR)" >&2; exit 2; }
mkdir -p "$out"/{System,Maps,Textures,Sounds,mp3,int,CustomMusic}
cp="rsync -rt --delete"

# packages, ini templates
$cp --exclude='NabNrm_*' --exclude='NabHD_*' --include='*.u' --exclude='*' "$built/" "$out/System/"
cp -f "$patch/System/Editor.u" "$out/System/"
python3 -I "$GAME_FOLDER/tools/ds9_ini.py" "$game/system/Default.ini" "$out/System/DS9.ini" --render NabGpuDrv.NabGpuRenderDevice
tr -d '\r' < "$game/system/DefUser.ini" > "$out/System/DS9User.ini"
# the larger textures: DS9_HD_PACK=2|4|<folder> (scripts/hd-install.sh: packs already made, with their normal maps; 2 is the
# one for phones, about 180 MB); DS9_HD_PACK=none takes them out again; unset: the folder stays as it is
if [[ -n "${DS9_HD_PACK:-}" && "$DS9_HD_PACK" != none ]]; then "$GAME_FOLDER/scripts/hd-install.sh" "$out/System" "$DS9_HD_PACK"
elif [[ "${DS9_HD_PACK:-}" == none ]]; then "$GAME_FOLDER/scripts/hd-install.sh" "$out/System" none; FORCE=1 "$GAME_FOLDER/scripts/materials.sh" "$out/System" "$game"
elif [[ ! -f "$out/System/DS9HD.txt" ]]; then
  "$GAME_FOLDER/scripts/materials.sh" "$out/System" "$game"          # normal maps and reflections (NabGpuDrv draws them)
fi
echo "System: $(ls "$out/System"/*.u | wc -l) packages"

# localization: 469e's own text plus the game's
rm -rf "$out/SystemLocalized"; cp -r "$patch/SystemLocalized" "$out/SystemLocalized"
"$GAME_FOLDER/scripts/install-localization.sh" "$game" "$out/SystemLocalized/int" | tail -1

# maps (converted once; kept while newer than the source and the converter)
conv="$GAME_FOLDER/tools/convert_pkg.py"; n=0; kept=0
for f in "$game"/maps/*.dsm; do
  d="$out/Maps/$(basename "$f")"
  if [[ -f "$d" && "$d" -nt "$f" && "$d" -nt "$conv" ]]; then kept=$((kept + 1)); continue; fi
  python3 -I "$conv" "$f" "$d" > /dev/null || { echo "not converted: $(basename "$f")" >&2; rm -f "$d"; continue; }
  n=$((n + 1))
done
for d in "$out"/Maps/*.dsm; do [[ -f "$game/maps/$(basename "$d")" ]] || rm -f "$d"; done
echo "Maps: $n converted, $kept kept"

# textures (converted by the build), sounds (converted), the game's music and dialogue tables
$cp -L "$sand/Textures/" "$out/Textures/"
DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/convert-sounds.sh" | tail -1; $cp "$repo/build/ds9/sounds/" "$out/Sounds/"      # IMA ADPCM -> Ogg Vorbis
$cp "$game/mp3/" "$out/mp3/"
$cp "$game/int/" "$out/int/"

# the manifest the app checks the copied folder against
commit="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
( cd "$out"; echo "format $FORMAT"; echo "commit $commit"
  find . -type f ! -name 'DS9Android.txt*' -printf '%s\t%P\n' | LC_ALL=C sort -t$'\t' -k2 ) > "$out/DS9Android.txt.tmp"
mv "$out/DS9Android.txt.tmp" "$out/DS9Android.txt"
echo "$(($(wc -l < "$out/DS9Android.txt") - 2)) files, $(du -sh "$out" | cut -f1) in $out (commit $commit)"
