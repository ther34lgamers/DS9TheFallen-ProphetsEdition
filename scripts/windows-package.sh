#!/usr/bin/env bash
# The Windows version: a folder that runs DS9 The Fallen on 469e's 32-bit Windows engine, made on a PC (Linux) from the
# player's own install and this repository's build. Copy the folder anywhere on a Windows PC and start System\DS9.exe.
#
#   scripts/windows-package.sh [out dir]                 the whole folder (default build/ds9/windows/DS9TheFallen, about 700 MB)
#   scripts/windows-package.sh --engine-only [out dir]   only the part without game content (the release zip:
#                                                                         scripts/windows-release.sh): the engine, the library, DS9.exe
#   scripts/windows-package.sh --payload [out dir]       what the release zip holds (scripts/windows-release.sh): our files only, none
#                                                                         of OldUnreal's (they may not be redistributed): DS9Layout.dll, XOpenGLDrv(EX),
#                                                                         the licenses and the deltas of the changes made to 469e's DLLs and
#                                                                         UnrealTournament.exe (tools/ou_delta.py); "DS9 The Fallen.exe" downloads 469e,
#                                                                         unpacks it, lays these over it and applies the deltas (tools/ou_patch.py)
#   scripts/windows-package.sh --data <dir>              adds the game's part to such a folder (an unzipped release):
#                                                                         needs neither 469e for Windows nor the Windows toolchain
#
# The engine part needs 469e's Windows patch (scripts/fetch-deps.sh without --skip-windows) and the library built for Windows
# (PLATFORM=windows-x86 scripts/build-layout.sh). The game's part needs the 19 packages built (scripts/linux-release.sh builds them with scripts/build-scripts.sh;
# they are left in the build folder) and the game install (DS9_GAME_DIR, default the Wine prefix copy). The folder:
#   System/            469e's Windows engine (OldUnreal's patch: its DLLs, UCC.exe, Editor.u) with Engine.dll and Fire.dll
#                      patched for the game's larger native classes (tools/patch_engine.py, tools/patch_size_asserts.py),
#                      XOpenGLDrv.dll patched for the materials (scripts/build-xopengl.sh; the maps: scripts/materials.sh),
#                      the packages rebuilt for 469e (+ EngineFli.u), DS9Layout.dll (the game's own engine code) and its
#                      class table DS9Layout.txt, DS9.exe (469e's UnrealTournament.exe that also loads DS9Layout.dll:
#                      tools/pe_add_import.py; named so the engine reads DS9.ini; with the game's icon from the
#                      install's DS9.exe, tools/game_icon.py), DS9.ini and User.ini (the game's Default.ini/DefUser.ini with
#                      469e's drivers: WinDrv, XOpenGL, OpenAL; OpenGLDrv leaves out the HUD's MED gauge bar) and the same
#                      as Default.ini and DefUser.ini (the engine makes a missing settings file from them). Without
#                      USERINI= the engine's name for the second is User.ini whatever the executable is called
#   SystemLocalized/   469e's text with the game's localization merged in (scripts/install-localization.sh)
#   Maps/              every map converted for 469e (tools/convert_pkg.py; the Android data folder's are reused when current)
#   Textures/          the converted texture packages of the build
#   Sounds/            the game's sound packages, their IMA ADPCM sounds as Ogg Vorbis (scripts/convert-sounds.sh)
#   Music/ mp3/ int/   the game's own (music packages, MP3 music, dialogue tables), copied as they are
#   Help/              the game's own (its splash, Logo.bmp)
#   CustomMusic/       empty: the player's own MP3s for the title music option
#   Save/              the saved games
#   Licenses/          this project's license and OldUnreal's for the 469e files; README-Windows.txt
# DS9.ini and User.ini are written only when missing (the player's settings are kept on a second run); FRESH_INI=1
# writes them again. A DS9User.ini (the name up to v0.1.6, which the engine did not read) becomes User.ini. Maps already converted (newer than their source and the converter) are kept.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
game="${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}"
engine=1; data=1; payload=0
case "${1:-}" in --payload) data=0; payload=1; shift ;; --engine-only) data=0; shift ;; --data) engine=0; shift; [[ -n "${1:-}" ]] || { echo "--data needs the folder" >&2; exit 2; } ;; esac
out="${1:-$repo/build/ds9/windows/DS9TheFallen}"; sand="$repo/build/ucc469e-ds9"; built="$sand/home/.utpg/System"
patch="$repo/third_party/oldunreal-469e/patch-windows"; lib="$repo/build/native/ds9-win32"
sys="$out/System"; cp="rsync -rt --delete"
if [[ $engine == 1 ]]; then
  [[ -f "$patch/System/UnrealTournament.exe" ]] || { echo "no 469e for Windows at $patch (scripts/fetch-deps.sh without --skip-windows)" >&2; exit 2; }
  [[ -f "$lib/DS9Layout.dll" ]] || { echo "build the library first (PLATFORM=windows-x86 scripts/build-layout.sh)" >&2; exit 2; }
else
  [[ -f "$sys/DS9.exe" && -f "$sys/DS9Layout.dll" ]] || { echo "no engine part in $out (unzip the release's Windows zip there first)" >&2; exit 2; }
fi
if [[ $data == 1 ]]; then
  [[ -f "$built/DS9.u" ]] || { echo "build the packages first (scripts/build-scripts.sh with the full list)" >&2; exit 2; }
  [[ -f "$game/system/Default.ini" ]] || { echo "no DS9 The Fallen install at $game (set DS9_GAME_DIR)" >&2; exit 2; }
fi
mkdir -p "$sys"

if [[ $engine == 1 ]]; then
# 469e's engine: every DLL and the command-line tool, the editor's package (the engine loads it); not the UT content
# packages, the editor or the patch's tools. --payload: none of it (the first start downloads it and applies the deltas of Kit\tools)
if [[ $payload == 0 ]]; then
find "$sys" -maxdepth 1 -type f \( -iname '*.dll' -o -iname '*.exe' -o -iname '*.orig' \) -delete
cp -f "$patch/System"/*.dll "$patch/System/UCC.exe" "$patch/System/Editor.u" "$sys/"
python3 -I "$repo/tools/patch_engine.py" "$sys/Engine.dll" | tail -1
for m in Fire Engine; do python3 -I "$repo/tools/patch_size_asserts.py" "$sys/$m.dll" | tail -1; done
for m in Engine Core; do python3 -I "$repo/tools/patch_truncation.py" "$sys/$m.dll" | head -1; done     # the original's float-to-int truncation
rm -f "$sys"/*.orig
fi
# the patched XOpenGLDrv (tools/patch_xopengl.py; PLATFORM=windows-x86 LIGHT_SETS=1 scripts/build-xopengl.sh): the materials' relief and reflections
xgl="${DS9_XOPENGL:-$repo/build/native/windows-x86-lightsets/XOpenGLDrv.dll}"
if [[ -f "$xgl" ]]; then cp -f "$xgl" "$sys/XOpenGLDrv.dll"; else echo "no patched XOpenGLDrv at $xgl (PLATFORM=windows-x86 LIGHT_SETS=1 scripts/build-xopengl.sh): 469e's own (no materials)" >&2; fi
# XOpenGLDrvEX beside it: XOpenGL with per-pixel lighting (scripts/build-xopenglex.sh 469 windows-x86; docs/RENDERERS.md)
ex="${DS9_XOPENGLEX:-$repo/build/xopenglex/469/windows-x86}"
[[ -f "$ex/XOpenGLDrvEX.dll" ]] || { echo "no $ex/XOpenGLDrvEX.dll (scripts/build-xopenglex.sh 469 windows-x86)" >&2; exit 1; }
cp -f "$ex/XOpenGLDrvEX.dll" "$ex/XOpenGLDrvEX.int" "$ex/XOpenGLDrvEX_Settings.int" "$sys/"
if [[ $payload == 0 ]]; then
python3 -I "$GAME_FOLDER/tools/pe_add_import.py" "$patch/System/UnrealTournament.exe" "$sys/DS9.exe" DS9Layout.dll DS9LayoutAnchor
# the game's own icon in it (from the install's DS9.exe, as the Android app's launcher icon: tools/game_icon.py), else UT's stays
if [[ -f "$game/system/DS9.exe" ]]; then python3 -I "$GAME_FOLDER/tools/game_icon.py" pe "$game/system/DS9.exe" "$sys/DS9.exe"
else echo "no DS9.exe at $game/system (DS9_GAME_DIR): DS9.exe keeps 469e's icon" >&2; fi
fi
cp -f "$lib/DS9Layout.dll" "$sys/"; cp -f "$lib/layout-table.txt" "$sys/DS9Layout.txt"
# 469e's own text (the game's is merged in by the game's part)
if [[ $payload == 0 ]]; then rm -rf "$out/SystemLocalized"; cp -r "$patch/SystemLocalized" "$out/SystemLocalized"; fi
mkdir -p "$out/Licenses"; cp -f "$repo/LICENSE" "$out/Licenses/LICENSE-DS9TheFallen-port.txt"
if [[ $payload == 1 ]]; then cp -f "$repo/third_party/oldunreal-469e/sdk/LICENSE.md" "$out/Licenses/OldUnreal-SDK-LICENSE.md"      # our builds of its source stay under it
else cp -f "$patch/LICENSE.md" "$out/Licenses/OldUnreal-469e-third-party-notices.md"; fi
if [[ $payload == 1 ]]; then      # the deltas (made from the pinned files and our patched copies), and the tools that apply them
  kt="$out/Kit/tools"; mkdir -p "$kt" "$sand/delta"; dd="$sand/delta"
  mk() { python3 -I "$repo/packaging/setup/ou_delta.py" make "$1" "$2" "$3"; }
  cp "$patch/System/Engine.dll" "$dd/Engine.dll"; python3 -I "$repo/tools/patch_engine.py" "$dd/Engine.dll" >/dev/null
  for m in Engine; do python3 -I "$repo/tools/patch_size_asserts.py" "$dd/$m.dll" >/dev/null; done
  python3 -I "$GAME_FOLDER/tools/patch_truncation.py" "$dd/Engine.dll" >/dev/null; mk "$patch/System/Engine.dll" "$dd/Engine.dll" "$kt/Engine.dll.oudelta"
  cp "$patch/System/Fire.dll" "$dd/Fire.dll"; python3 -I "$repo/tools/patch_size_asserts.py" "$dd/Fire.dll" >/dev/null; mk "$patch/System/Fire.dll" "$dd/Fire.dll" "$kt/Fire.dll.oudelta"
  cp "$patch/System/Core.dll" "$dd/Core.dll"; python3 -I "$GAME_FOLDER/tools/patch_truncation.py" "$dd/Core.dll" >/dev/null; mk "$patch/System/Core.dll" "$dd/Core.dll" "$kt/Core.dll.oudelta"
  python3 -I "$GAME_FOLDER/tools/pe_add_import.py" "$patch/System/UnrealTournament.exe" "$dd/DS9.exe" DS9Layout.dll DS9LayoutAnchor >/dev/null
  mk "$patch/System/UnrealTournament.exe" "$dd/DS9.exe" "$kt/DS9.exe.oudelta"
  # the compiler the game's part is built with on the player's PC (tools/ds9_windows_data.py): UCC.exe importing DS9Layout.dll, Editor.dll patched
  python3 -I "$GAME_FOLDER/tools/pe_add_import.py" "$patch/System/UCC.exe" "$dd/DS9UCC.exe" DS9Layout.dll DS9LayoutAnchor >/dev/null
  mk "$patch/System/UCC.exe" "$dd/DS9UCC.exe" "$kt/DS9UCC.exe.oudelta"
  cp "$patch/System/Editor.dll" "$dd/Editor.dll"; python3 -I "$repo/tools/patch_ucc_superclass.py" "$dd/Editor.dll" >/dev/null; rm -f "$dd/Editor.dll.orig"
  mk "$patch/System/Editor.dll" "$dd/Editor.dll" "$kt/Editor.dll.oudelta"
  rm -rf "${dd:?}"
  # what makes the game's part: the Python tools (with the modules they import), the script sources, the materials' list
  python3 -I "$GAME_FOLDER/tools/kit_tools.py" "$GAME_FOLDER/tools" "$repo/tools" -- "$kt" convert_pkg ds9_sounds ds9_ini exec_assets fix_fonts engine_flics split_int \
      uepkg uepkg_assets uepkg_defaults defaults_merge extract_assets merge_int gen_materials gen_hd ui_bitmaps ds9_windows_data
  ks="$out/Kit/src"; mkdir -p "$ks/scripts" "$ks/materials"
  for d in ds9-on-469e original ds9-overrides; do (cd "$GAME_FOLDER/src/scripts" && git ls-files -z -- "$d" | xargs -0 cp --parents -t "$ks/scripts/"); done
  cp -f "$GAME_FOLDER"/src/materials/* "$ks/materials/"
  cp "$GAME_FOLDER/tools/ou_patch.py" "$GAME_FOLDER/tools/game_icon.py" "$repo/packaging/setup/ou_delta.py" "$kt/"
  for f in "$repo/tools/android_icon.py" "$GAME_FOLDER/../nab/tools/android_icon.py"; do [[ -f "$f" ]] && { cp "$f" "$kt/"; break; }; done
fi
cp -f "$GAME_FOLDER/docs/README-Windows.txt" "$out/README-Windows.txt"
commit="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
echo "commit $commit" > "$out/DS9Windows.txt"
echo "engine: $(ls "$sys"/*.dll | wc -l) libraries, DS9.exe, DS9Layout.dll (commit $commit)"
fi
[[ $data == 1 ]] || { echo "engine part in $out (add the game's part with: scripts/windows-package.sh --data <folder>)"; exit 0; }
mkdir -p "$out"/{Maps,Textures,Sounds,Music,mp3,int,Help,CustomMusic,Save}

# packages, settings
cp -f "$built"/*.u "$sys/"
python3 -I "$GAME_FOLDER/tools/ds9_ini.py" "$game/system/Default.ini" "$sys/Default.ini" --client WinDrv.WindowsClient --render XOpenGLDrv.XOpenGLRenderDevice
cp -f "$game/system/DefUser.ini" "$sys/DefUser.ini"; chmod u+w "$sys/DefUser.ini"
[[ -f "$sys/DS9User.ini" && ! -f "$sys/User.ini" ]] && mv "$sys/DS9User.ini" "$sys/User.ini"
for i in DS9:Default User:DefUser; do
  if [[ ! -f "$sys/${i%:*}.ini" || "${FRESH_INI:-0}" == 1 ]]; then cp -f "$sys/${i#*:}.ini" "$sys/${i%:*}.ini"; fi
done
"$GAME_FOLDER/scripts/materials.sh" "$sys" "$game" || echo "materials: failed; the game plays without them" >&2
# the larger textures, when asked for: DS9_HD_PACK=4|2|<folder> (scripts/hd-install.sh: packs already made, with their normal maps)
if [[ -n "${DS9_HD_PACK:-}" ]]; then "$GAME_FOLDER/scripts/hd-install.sh" "$sys" "$DS9_HD_PACK" || echo "hd-install: failed; the game plays with its own textures" >&2; fi
echo "System: $(ls "$sys"/*.u | wc -l) packages, $(ls "$sys"/*.dll | wc -l) libraries"

# localization: the game's merged into 469e's own text (idempotent)
"$GAME_FOLDER/scripts/install-localization.sh" "$game" "$out/SystemLocalized/int" | tail -1

# maps (converted once; kept while newer than the source and the converter; the Android data folder's reused)
conv="$GAME_FOLDER/tools/convert_pkg.py"; cache="$repo/build/ds9/android-data/Maps"; n=0; kept=0
for f in "$game"/maps/*.dsm; do
  b="$(basename "$f")"; d="$out/Maps/$b"
  if [[ -f "$d" && "$d" -nt "$f" && "$d" -nt "$conv" ]]; then kept=$((kept + 1)); continue; fi
  if [[ -f "$cache/$b" && "$cache/$b" -nt "$f" && "$cache/$b" -nt "$conv" ]]; then cp -p "$cache/$b" "$d"; kept=$((kept + 1)); continue; fi
  python3 -I "$conv" "$f" "$d" > /dev/null || { echo "not converted: $b" >&2; rm -f "$d"; continue; }
  n=$((n + 1))
done
for d in "$out"/Maps/*.dsm; do [[ -f "$game/maps/$(basename "$d")" ]] || rm -f "$d"; done
echo "Maps: $n converted, $kept kept"

# textures (converted by the build), sounds (converted), the game's music and dialogue tables
$cp -L "$sand/Textures/" "$out/Textures/"
DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/convert-sounds.sh" | tail -1; $cp "$repo/build/ds9/sounds/" "$out/Sounds/"      # IMA ADPCM -> Ogg Vorbis
[[ -d "$game/music" ]] && $cp "$game/music/" "$out/Music/"
$cp "$game/mp3/" "$out/mp3/"
$cp "$game/int/" "$out/int/"
$cp "$game/help/" "$out/Help/"          # the splash (Help\Logo.bmp; 469e's start-up also takes it as the sign of a game install)

echo "$(du -sh "$out" | cut -f1) in $out ($(cat "$out/DS9Windows.txt" 2>/dev/null)); start System\\DS9.exe"
