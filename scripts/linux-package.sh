#!/usr/bin/env bash
# The Linux version: a folder that runs DS9 The Fallen on 469e's 64-bit Linux engine (x86-64). Unlike the Windows folder, the
# release carries the means to make the game's part on the player's own PC (the "Kit"), so a Linux player needs no repository:
# DS9TheFallen.sh makes it on the first start from the player's install.
#
#   scripts/linux-package.sh [out dir]                 the whole folder from this repository's build (engine and
#                                                                       game part; default build/ds9/linux/DS9TheFallen, about 750 MB)
#   scripts/linux-package.sh --engine-only [out dir]   the part without game content, with the Kit: what the release
#                                                                       zip and AppImage hold (scripts/linux-release.sh)
#   scripts/linux-package.sh --payload [out dir]       what the release zip and AppImage hold (scripts/linux-release.sh): our files
#                                                                       only, none of OldUnreal's (they may not be redistributed): DS9Layout.so,
#                                                                       XOpenGLDrv(EX), the launcher, the Kit and the deltas of the changes made to
#                                                                       469e's Engine.so, Fire.so and Editor.so (tools/ou_delta.py). The first start
#                                                                       downloads 469e, unpacks it, lays these over it and runs tools/ou_patch.py
#   scripts/linux-package.sh --mac-kit <dir>           only the Kit, without 469e's Linux engine and the library: the Mac
#                                                                       app's (scripts/package-macos.sh); <dir>/Kit
#   DS9_MAC_APP=<app>/Contents ... --data --build <user folder>        the same on macOS, run by the Mac app's launcher from a copy of its
#                                                                       Kit (desktop/macos/launch.sh): the game's part goes
#                                                                       into ~/Library/Application Support/DS9 The Fallen, which 469e's
#                                                                       engine reads before the app's own folders; UCC is the app's
#                                                                       (build-scripts.sh), the renderer XOpenGLDrvEX (docs/MACOS.md)
#   scripts/linux-package.sh --data [--build] <dir>    adds the game's part to such a folder. --build first builds the 19
#                                                                       packages from the game's install (the launcher runs the Kit's copy
#                                                                       of this script that way); without it the last build is used
#
# The engine part needs 469e for Linux (scripts/fetch-deps.sh) and the library (scripts/build-layout.sh; the release uses the
# sysroot build, DS9_LIB_DIR=build/native/ds9-release). The game's part needs the game install (DS9_GAME_DIR, default the Wine
# prefix copy; the folder with system/, maps/, textures/, sounds/, mp3/, int/), python3, and ffmpeg with libvorbis (the sounds).
# The folder:
#   DS9TheFallen.sh, "DS9 The Fallen.desktop"   the launcher (src/desktop/linux): makes the game's part when it is missing or was
#                      made by another version, then starts the engine with the library preloaded
#   DS9TheFallen.png, DS9TheFallen.bmp   the game's icon from the install's DS9.exe (as the Android app's launcher icon; made when the
#                      folder is, tools/game_icon.py): the .desktop file's and the AppImage's icon, and the window's
#   System64/          469e's Linux engine (ut-bin-amd64, ucc-bin-amd64, its modules) with Engine.so and Fire.so patched for the
#                      game's larger native classes (tools/patch_engine.py, tools/patch_size_asserts.py), XOpenGLDrv.so patched for
#                      the materials (scripts/build-xopengl.sh), and DS9Layout.so (the
#                      game's own engine code, src/native; preloaded by the launcher). The engine's log goes here too.
#   System/            DS9Layout.txt (the library's class table), 469e's Editor.u; the game's part adds the 19 packages rebuilt for
#                      469e (+ EngineFli.u), DS9.ini and DS9User.ini (the game's Default.ini/DefUser.ini with 469e's drivers:
#                      SDLDrv, XOpenGL, OpenAL; written only when missing), the materials (NabNrm_*.u, DS9Materials.txt: materials.sh) and DS9Data.txt (what made it, from which install);
#                      the larger textures when the install has a made pack in HDTextures/ (DS9HD.txt, NabHD_*.u and their normal maps)
#   SystemLocalized/   (game part) 469e's text with the game's localization merged in (scripts/install-localization.sh)
#   Maps/ Textures/ Sounds/   (game part) converted as for Android and Windows (tools/convert_pkg.py, scripts/convert-sounds.sh)
#   Music/ mp3/ int/   (game part) the game's own, copied as they are
#   CustomMusic/ Save/ (game part) the player's own MP3s for the title music option; the saved games
#   Kit/               (--engine-only) a copy of what making the game's part takes, in the release repository's flat layout so
#                      the scripts run unchanged there: scripts/ (this script, build-scripts.sh, convert-sounds.sh,
#                      install-localization.sh), tools/ (the Python they run, with every module those import), src/scripts/
#                      (the game's script sources as rebuilt for 469e), third_party/oldunreal-469e/patch-linux-amd64 (469e's
#                      engine and the packages the build needs; Fire.so and Editor.so already patched, as build-scripts.sh would,
#                      so the player's PC needs no binutils: DS9_PREPATCHED=1), build/native/ds9 (the library), KIT.txt
#   Licenses/, README-Linux.txt, DS9Linux.txt (version and commit; the game's part must have been made by the same version)
# --data writes DS9.ini/DS9User.ini only when missing (the player's settings are kept); FRESH_INI=1 writes them again. Maps
# already converted (newer than their source and the converter) are kept. Run from a Kit, --build removes the build's work
# folders afterwards (about 600 MB; KEEP_BUILD=1 keeps them).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
game="${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}"
engine=1; data=1; kit=0; build=0; mackit=0; payload=0
case "${1:-}" in
  --engine-only) data=0; kit=1; shift ;;
  --payload) data=0; kit=1; payload=1; shift ;;
  --mac-kit) engine=0; data=0; kit=1; mackit=1; shift; [[ -n "${1:-}" ]] || { echo "--mac-kit needs the folder" >&2; exit 2; } ;;
  --data) engine=0; shift; [[ "${1:-}" == --build ]] && { build=1; shift; }; [[ -n "${1:-}" ]] || { echo "--data needs the folder" >&2; exit 2; } ;;
esac
out="${1:-$repo/build/ds9/linux/DS9TheFallen}"; [[ "$out" == /* ]] || out="$PWD/$out"      # (the Kit step changes folder: a relative name failed there)
sand="$repo/build/ucc469e-ds9"; built="$sand/home/.utpg/System"
mac="${DS9_MAC_APP:-}"; [[ -n "$mac" ]] && built="$sand/home/Library/Application Support/DS9 The Fallen/System"
patch="$repo/third_party/oldunreal-469e/patch-linux-amd64"; lib="${DS9_LIB_DIR:-$repo/build/native/ds9}"
in_kit=0; [[ -f "$repo/KIT.txt" ]] && in_kit=1          # this script is the Kit's copy, inside a release folder
sys="$out/System"; bin="$out/System64"
step() { echo "== $*"; }                                 # the launcher shows these lines as the progress text
if [[ $engine == 1 ]]; then
  [[ -x "$patch/System64/ut-bin-amd64" ]] || { echo "no 469e for Linux at $patch (scripts/fetch-deps.sh)" >&2; exit 2; }
  [[ -f "$lib/DS9Layout.so" ]] || { echo "build the library first (scripts/build-layout.sh)" >&2; exit 2; }
elif [[ $mackit == 1 ]]; then
  [[ -f "$lib/layout-table.txt" ]] || { echo "no $lib/layout-table.txt (scripts/build-layout.sh)" >&2; exit 2; }
elif [[ -n "$mac" ]]; then
  [[ -x "$mac/MacOS/UCC" && -f "$mac/MacOS/DS9Layout.dylib" ]] || { echo "no DS9 engine in $mac (the Mac app's Contents)" >&2; exit 2; }
else
  [[ -x "$bin/ut-bin-amd64" && -f "$bin/DS9Layout.so" ]] || { echo "no engine part in $out (a Linux release folder, or linux-package.sh --engine-only)" >&2; exit 2; }
fi
if [[ $data == 1 ]]; then
  [[ -f "$game/system/Default.ini" ]] || { echo "no DS9 The Fallen install at $game (set DS9_GAME_DIR: the folder with system, maps, textures, sounds)" >&2; exit 2; }
  command -v python3 > /dev/null || { echo "python3 is needed to make the game's part" >&2; exit 2; }
fi
[[ $mackit == 1 ]] || mkdir -p "$sys"; [[ -n "$mac" || $mackit == 1 ]] || mkdir -p "$bin"

# ------------------------------------------------------------------ the engine part
if [[ $engine == 1 ]]; then
step "engine"
# 469e's Linux engine: its modules, executables and bundled libraries (not the ut-bin/ucc-bin aliases, not its ini templates,
# not the UT content packages); Engine.so and Fire.so patched for the game's larger native classes. --payload: none of it (the first
# start downloads it and applies the deltas of the Kit)
if [[ $payload == 0 ]]; then
find "$bin" -maxdepth 1 \( -type f -o -type l \) \( -name '*.so*' -o -name '*-bin*' -o -name '*.orig' \) -delete; rm -rf "$bin/Fonts"
for f in "$patch/System64"/*; do
  [[ -L "$f" || "$f" == *.ini ]] && continue
  cp -rf "$f" "$bin/"
done
python3 -I "$repo/tools/patch_engine.py" "$bin/Engine.so" | tail -1
for m in Fire Engine; do python3 -I "$repo/tools/patch_size_asserts.py" "$bin/$m.so" | tail -1; done
python3 -I "$repo/tools/patch_truncation.py" "$bin/Engine.so" | head -1         # the original's float-to-int truncation
fi
# the patched XOpenGLDrv (tools/patch_xopengl.py; LIGHT_SETS=1 scripts/build-xopengl.sh): draws the materials' relief and reflections
xgl="${DS9_XOPENGL:-$repo/build/native/linux-amd64-lightsets/XOpenGLDrv.so}"
if [[ -f "$xgl" ]]; then cp -f "$xgl" "$bin/XOpenGLDrv.so"; else echo "no patched XOpenGLDrv at $xgl (LIGHT_SETS=1 scripts/build-xopengl.sh): 469e's own (no materials)" >&2; fi
# XOpenGLDrvEX beside it: XOpenGL with per-pixel lighting (scripts/build-xopenglex.sh 469 linux-amd64; docs/RENDERERS.md), its texts in System
ex="${DS9_XOPENGLEX:-$repo/build/xopenglex/469/linux-amd64}"
[[ -f "$ex/XOpenGLDrvEX.so" ]] || { echo "no $ex/XOpenGLDrvEX.so (SYSROOT=build/sysroot-release-linux-amd64 NAB_STATIC_CXX=1 scripts/build-xopenglex.sh 469 linux-amd64)" >&2; exit 1; }
cp -f "$ex/XOpenGLDrvEX.so" "$bin/"; cp -f "$ex/XOpenGLDrvEX.int" "$ex/XOpenGLDrvEX_Settings.int" "$sys/"
cp -f "$lib/DS9Layout.so" "$bin/"; cp -f "$lib/layout-table.txt" "$sys/DS9Layout.txt"
if [[ $payload == 0 ]]; then rm -f "$bin"/*.orig; chmod 755 "$bin"/*-bin-*; cp -f "$patch/System/Editor.u" "$sys/"; fi
cp -f "$GAME_FOLDER/src/desktop/linux/DS9TheFallen.sh" "$GAME_FOLDER/src/desktop/linux/DS9 The Fallen.desktop" "$out/"
chmod 755 "$out/DS9TheFallen.sh" "$out/DS9 The Fallen.desktop"
cp -f "$GAME_FOLDER/docs/README-Linux.txt" "$out/README-Linux.txt"
# the game's icon, from the install's DS9.exe as the Android app's launcher icon (tools/game_icon.py): DS9TheFallen.png for the
# .desktop file and the AppImage, DS9TheFallen.bmp for the window (the library sets it: DS9_WINDOW_ICON)
if [[ -f "$game/system/DS9.exe" ]]; then
  python3 -I "$GAME_FOLDER/tools/game_icon.py" png "$game/system/DS9.exe" "$out/DS9TheFallen.png"
  python3 -I "$GAME_FOLDER/tools/game_icon.py" bmp "$game/system/DS9.exe" "$out/DS9TheFallen.bmp"
else echo "no DS9.exe at $game/system (DS9_GAME_DIR): the folder gets no icon" >&2; fi
mkdir -p "$out/Licenses"; cp -f "$repo/LICENSE" "$out/Licenses/LICENSE-DS9TheFallen-port.txt"
if [[ $payload == 1 ]]; then cp -f "$repo/third_party/oldunreal-469e/sdk/LICENSE.md" "$out/Licenses/OldUnreal-SDK-LICENSE.md"      # our builds of its source stay under it
else cp -f "$patch/LICENSE.md" "$out/Licenses/OldUnreal-469e-third-party-notices.md"; fi
version="${DS9_VERSION:-$(git -C "$repo" describe --tags --always --dirty 2>/dev/null || echo unknown)}"
commit="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
printf 'version %s\ncommit %s\n' "$version" "$commit" > "$out/DS9Linux.txt"
echo "engine: $(ls "$bin"/*.so | wc -l) modules, DS9Layout.so ($version)"
fi

# ------------------------------------------------------------------ the Kit (the release: makes the game's part on the player's PC)
if [[ $kit == 1 ]]; then
step "kit"
k="$out/Kit"; rm -rf "$k"; mkdir -p "$k/scripts" "$k/tools" "$k/src/scripts" "$k/build/native/ds9"
for s in linux-package.sh build-scripts.sh convert-sounds.sh install-localization.sh materials.sh hd.sh; do cp "$GAME_FOLDER/scripts/$s" "$k/scripts/"; done
# the Python the scripts run, and every module those import (found by following the imports through both tool folders), and the
# tools' data files
python3 -I "$GAME_FOLDER/tools/kit_tools.py" "$GAME_FOLDER/tools" "$repo/tools" -- "$k/tools" convert_pkg ds9_sounds ds9_ini exec_assets fix_fonts engine_flics split_int \
    uepkg uepkg_assets uepkg_defaults defaults_merge extract_assets merge_int gen_materials gen_hd ui_bitmaps
# the game's script sources as the build uses them (only what git tracks: the repository's own files)
for d in ds9-on-469e original ds9-overrides; do
  (cd "$GAME_FOLDER/src/scripts" && git ls-files -z -- "$d" | xargs -0 cp --parents -t "$k/src/scripts/")
done
# 469e: the engine and the packages the build loads or rebuilds (UT's own content is not needed), with Fire.so and Editor.so
# patched here (build-scripts.sh skips that with DS9_PREPATCHED=1: the player's PC needs no objdump)
mkdir -p "$k/src/materials"; cp -f "$GAME_FOLDER"/src/materials/* "$k/src/materials/"
if [[ $mackit == 1 ]]; then      # (the Mac app has 469e, its UCC already patched, and the library)
  cp -f "$lib/layout-table.txt" "$k/build/native/ds9/"; cp -f "$repo/LICENSE" "$k/LICENSE"
  printf 'The tools that make the game part of DS9 The Fallen for macOS from your own install (commit %s)\n' "$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)" > "$k/KIT.txt"
  echo "kit: $(du -sh "$k" | cut -f1)"; exit 0
fi
if [[ $payload == 1 ]]; then
  # no OldUnreal file: the first start makes Kit/third_party/oldunreal-469e/patch-linux-amd64 from the download (tools/ou_patch.py) and
  # applies these deltas, each made here from the pinned file and our patched copy of it
  mkdir -p "$k/ou" "$sand/delta"; dd="$sand/delta"
  mk() { python3 -I "$repo/packaging/setup/ou_delta.py" make "$1" "$2" "$3"; }
  cp "$patch/System64/Engine.so" "$dd/Engine.so.orig"; cp "$dd/Engine.so.orig" "$dd/Engine.so"
  python3 -I "$repo/tools/patch_engine.py" "$dd/Engine.so" >/dev/null; python3 -I "$repo/tools/patch_size_asserts.py" "$dd/Engine.so" >/dev/null
  python3 -I "$repo/tools/patch_truncation.py" "$dd/Engine.so" >/dev/null; rm -f "$dd/Engine.so.orig.orig" "$dd/Engine.so.orig"
  mk "$patch/System64/Engine.so" "$dd/Engine.so" "$k/ou/Engine.so.oudelta"
  cp "$patch/System64/Fire.so" "$dd/Fire.so"; python3 -I "$repo/tools/patch_size_asserts.py" "$dd/Fire.so" >/dev/null
  mk "$patch/System64/Fire.so" "$dd/Fire.so" "$k/ou/Fire.so.oudelta"
  cp "$patch/System64/Editor.so" "$dd/Editor.so"; python3 -I "$repo/tools/patch_ucc_superclass.py" "$dd/Editor.so" >/dev/null
  mk "$patch/System64/Editor.so" "$dd/Editor.so" "$k/ou/Editor.so.oudelta"
  rm -rf "${dd:?}"
  cp "$GAME_FOLDER/tools/ou_patch.py" "$repo/packaging/setup/ou_delta.py" "$k/ou/"
else
kp="$k/third_party/oldunreal-469e/patch-linux-amd64"; mkdir -p "$kp/System" "$kp/System64"
for f in "$patch/System64"/*; do [[ -L "$f" ]] || cp -rf "$f" "$kp/System64/"; done
for n in Core Engine Editor Fire IpDrv UWindow UBrowser UMenu; do cp -f "$patch/System/$n.u" "$kp/System/"; done
cp -f "$patch/System"/*.int "$kp/System/" 2>/dev/null || true
cp -r "$patch/SystemLocalized" "$kp/"
python3 -I "$repo/tools/patch_size_asserts.py" "$kp/System64/Fire.so" | tail -1
python3 -I "$repo/tools/patch_ucc_superclass.py" "$kp/System64/Editor.so" | tail -1
rm -f "$kp/System64"/*.orig; chmod 755 "$kp/System64"/*-bin-*
fi
cp -f "$lib/DS9Layout.so" "$lib/layout-table.txt" "$k/build/native/ds9/"
cp -f "$repo/LICENSE" "$k/LICENSE"
printf 'The tools that make the game part of DS9 The Fallen for Linux from your own install (%s)\n' "$(cat "$out/DS9Linux.txt" | head -1)" > "$k/KIT.txt"
echo "kit: $(du -sh "$k" | cut -f1)"
fi
[[ $data == 1 ]] || { echo "engine part in $out"; exit 0; }

# ------------------------------------------------------------------ the game's part
# the sounds go through ffmpeg as raw PCM to Ogg Vorbis (tools/ds9_sounds.py); a sound it cannot convert stays IMA ADPCM, which
# ends in noise in 469e, and the converters only count it, so an ffmpeg without the s16le input or libvorbis stops here
ogg="$(head -c 4410 /dev/zero | ffmpeg -v error -f s16le -ar 22050 -ac 1 -i - -c:a libvorbis -f ogg - 2> /dev/null | head -c 4)" || true
if [[ "$ogg" != OggS ]]; then      # (whole: with pipefail a reader that stops early fails the pipe)
  echo "ffmpeg ($(command -v ffmpeg || echo none)) cannot encode Ogg Vorbis from raw PCM (it needs the s16le input and libvorbis)" >&2; exit 2
fi
if [[ $build == 1 ]]; then
  # the 19 packages, rebuilt for 469e from the sources and the game's own packages (as README.md "Build (Linux x86-64)")
  S="$GAME_FOLDER/src/scripts/ds9-on-469e"; base="Core Engine Fire IpDrv UWindow UBrowser UMenu"
  pre=0; [[ $in_kit == 1 ]] && pre=1
  step "building the game's script packages (1 of 2)"
  DS9_LAYOUT=1 DS9_PREPATCHED=$pre DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/build-scripts.sh" "$S" $base
  step "building the game's script packages (2 of 2)"
  DS9_LAYOUT=1 DS9_PREPATCHED=$pre DS9_KEEP="$base" DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/build-scripts.sh" "$S" \
    $base Shared PLYR EXPLO DS9 LOCKNKEY ARD BAJ CARD FED JER SR3 PAWNAI
fi
missing=""; for p in Core Engine EngineFli Fire IpDrv UWindow UBrowser UMenu Shared PLYR EXPLO DS9 LOCKNKEY ARD BAJ CARD FED JER SR3 PAWNAI; do
  [[ -f "$built/$p.u" ]] || missing+=" $p"; done
[[ -z "$missing" ]] || { echo "the build did not make:$missing (see ${sand#$repo/}/make.log)" >&2; exit 1; }
mkdir -p "$out"/{Maps,Textures,Sounds,Music,mp3,int,CustomMusic,Save}

step "packages and settings"
cp -f "$built"/*.u "$sys/"
if [[ ! -f "$sys/DS9.ini" || "${FRESH_INI:-0}" == 1 ]]; then
  # XOpenGL by default: 469e's OpenGLDrv leaves out the HUD's MED gauge bar (a FLIC texture, DS9Flic.h), XOpenGL and Vulkan draw it
  # (macOS: the XOpenGLDrvEX module; the app's built-in XOpenGLDrv takes ~150 ms a frame with the materials)
  render=XOpenGLDrv.XOpenGLRenderDevice; [[ -n "$mac" ]] && render=XOpenGLDrvEX.XOpenGLRenderDevice
  python3 -I "$GAME_FOLDER/tools/ds9_ini.py" "$game/system/Default.ini" "$sys/DS9.ini" --render "$render"
  tr -d '\r' < "$game/system/DefUser.ini" > "$sys/DS9User.ini"
fi

step "text"
# 469e's own text (written anew: in the AppImage's view the old files are links into the read-only image), the game's merged in
loc="$patch/SystemLocalized"; [[ -n "$mac" ]] && loc="$mac/MacOS/SystemLocalized"
rm -rf "$out/SystemLocalized"; cp -rL "$loc" "$out/SystemLocalized"
"$GAME_FOLDER/scripts/install-localization.sh" "$game" "$out/SystemLocalized/int" | tail -1

step "maps"
conv="$GAME_FOLDER/tools/convert_pkg.py"; n=0; kept=0
for f in "$game"/maps/*.dsm; do
  b="$(basename "$f")"; d="$out/Maps/$b"
  if [[ -f "$d" && "$d" -nt "$f" && "$d" -nt "$conv" ]]; then kept=$((kept + 1)); continue; fi
  python3 -I "$conv" "$f" "$d" > /dev/null || { echo "not converted: $b" >&2; rm -f "$d"; continue; }
  n=$((n + 1))
done
for d in "$out"/Maps/*.dsm; do [[ -f "$d" && ! -f "$game/maps/$(basename "$d")" ]] && rm -f "$d"; done
echo "Maps: $n converted, $kept kept"

step "textures, sounds, music"
copy() { rm -rf "$2"; cp -rL "$1" "$2"; }               # (no rsync on the player's PC)
copy "$sand/Textures" "$out/Textures"; rm -f "$out/Textures/.converted"
DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/convert-sounds.sh" | tail -1; copy "$repo/build/ds9/sounds" "$out/Sounds"   # IMA ADPCM -> Ogg Vorbis
[[ -d "$game/music" ]] && copy "$game/music" "$out/Music"
copy "$game/mp3" "$out/mp3"; copy "$game/int" "$out/int"

step "materials"
"$GAME_FOLDER/scripts/materials.sh" "$sys" "$game" || echo "materials: failed; the game plays without them" >&2
# the larger textures (scripts/hd.sh): only when asked for (DS9_HD_BUILD=1): with an upscaler the whole game takes an hour or two
# on an integrated GPU. Its own settings: DS9_HD_SIZE, DS9_UPSCALER, DS9_HD_DOWNLOAD (see the script).
if [[ "${DS9_HD_BUILD:-0}" == 1 ]]; then step "larger textures"; "$GAME_FOLDER/scripts/hd.sh" "$sys" "$game" || echo "hd: failed; the game plays with its own textures" >&2
# or a pack already made, in HDTextures/ of the install (DS9HD.txt, NabHD_*.u, and the normal maps made from them: DS9Materials.txt,
# NabNrm_*.u; what scripts/hd-install.sh puts into a System folder; the full packages of scripts/make-full-packages.sh have one)
elif [[ -f "$game/HDTextures/DS9HD.txt" ]]; then
  step "larger textures"; hdp="$game/HDTextures"
  rm -f "$sys"/NabHD_*.u "$sys/DS9HD.txt"; cp -f "$hdp"/NabHD_*.u "$hdp/DS9HD.txt" "$sys/"
  if [[ -f "$hdp/DS9Materials.txt" ]]; then rm -f "$sys"/NabNrm_*.u "$sys/DS9Materials.txt"; cp -f "$hdp"/NabNrm_*.u "$hdp/DS9Materials.txt" "$sys/"; fi
  echo "larger textures: $(ls "$sys"/NabHD_*.u | wc -l) packages from $hdp"
fi

vfile="$out/DS9Linux.txt"; [[ -n "$mac" ]] && vfile="$mac/Resources/DS9Mac.txt"
version="$(sed -n 's/^version //p' "$vfile" 2>/dev/null || true)"
printf 'version %s\ninstall %s\nmade %s\n' "${version:-unknown}" "$game" "$(date -u +%Y-%m-%dT%H:%MZ)" > "$sys/DS9Data.txt"
if [[ $in_kit == 1 && $build == 1 && "${KEEP_BUILD:-0}" != 1 ]]; then rm -rf "$sand" "$repo/build/ds9"; fi
echo "$(du -sh "$out" | cut -f1) in $out ($version)$([[ -n "$mac" ]] || echo "; start DS9TheFallen.sh")"
