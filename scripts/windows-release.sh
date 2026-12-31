#!/usr/bin/env bash
# The Windows release zip for a tag: our files only (scripts/windows-package.sh --payload): DS9Layout.dll, XOpenGLDrv(EX), the licenses,
# README-Windows.txt, the deltas of the changes made to 469e's DLLs and UnrealTournament.exe, and "DS9 The Fallen.exe" (src/
# desktop/windows/launcher.c + packaging/setup/ousetup.c), which downloads OldUnreal's 469e patch at the first start (it may not be
# redistributed), unpacks it beside itself, lays payload\ over it and applies the deltas with python.org's embeddable Python (Kit\python).
# No game content: the launcher makes the game's part from the player's own copy at the first start (tools/ds9_windows_data.py, Kit\python).
#   scripts/windows-release.sh <tag>      -> build/release/DS9TheFallen-<tag>-windows-x86.zip
# Builds the library first (PLATFORM=windows-x86 scripts/build-layout.sh) and checks the zip: the library in it is the one just built, no
# game file (*.u, maps, sounds) and no OldUnreal file (scripts/check-no-oldunreal.sh) is in it.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
tag="${1:?usage: windows-release.sh <tag>}"
command -v clang-cl >/dev/null || export PATH="$repo/build/tools/clang-cl-bin:$PATH"
PLATFORM=windows-x86 "$GAME_FOLDER/scripts/build-layout.sh" | tail -1
PLATFORM=windows-x86 LIGHT_SETS=1 "$repo/scripts/build-xopengl.sh" | tail -1
"$repo/scripts/build-xopenglex.sh" 469 windows-x86 | tail -1      # XOpenGL with per-pixel lighting, beside it
stage="$(mktemp -d)"; trap 'rm -rf "$stage"' EXIT
dir="$stage/DS9TheFallen"; pay="$dir/payload"
"$GAME_FOLDER/scripts/windows-package.sh" --payload "$pay" | tail -2
# the launcher: clang-cl + lld-link + the xwin CRT/SDK, 32-bit, with the setup library of packaging/setup
command -v clang-cl >/dev/null || export PATH="$repo/build/tools/clang-cl-bin:$PATH"
xw="${XWIN_DIR:-$repo/build/tools/xwin-splat}"; gen="$stage/launcher-gen"; mkdir -p "$gen"
python3 -I "$repo/packaging/setup/gen-manifest-h.py" "$repo/packaging/setup/oldunreal.manifest" "$gen/ou-manifest.h"
. "$repo/scripts/lib-paths.sh"
inc=(/imsvc "$xw/crt/include" /imsvc "$xw/sdk/include/ucrt" /imsvc "$xw/sdk/include/um" /imsvc "$xw/sdk/include/shared")
commit="$(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)"
for o in launcher ousetup; do
  s="$GAME_FOLDER/src/desktop/windows/launcher.c"; [[ $o == ousetup ]] && s="$repo/packaging/setup/ousetup.c"
  clang-cl --target=i686-pc-windows-msvc /c /TC /O1 /MT /W3 "${strip_paths_cl[@]}" /DWIN32 "/DPORT_ID=L\"$tag $commit\"" /I"$repo/packaging/setup" /I"$gen" "${inc[@]}" "/Fo$gen/$o.obj" "$s" 2>&1 | grep -E "error" || true
done
"$repo/build/tools/lld/lld-link" /nologo /machine:x86 /subsystem:windows "/out:$dir/DS9 The Fallen.exe" /libpath:"$xw/crt/lib/x86" /libpath:"$xw/sdk/lib/ucrt/x86" \
  /libpath:"$xw/sdk/lib/um/x86" "$gen/launcher.obj" "$gen/ousetup.obj" user32.lib kernel32.lib gdi32.lib shell32.lib ole32.lib comctl32.lib winhttp.lib bcrypt.lib
# the Kit: python.org's embeddable Python (64-bit: the game's part is made with NumPy and SciPy, which have no 32-bit Windows wheels; the
# engine and the game stay 32-bit), those wheels, and ffmpeg (built here, LGPL, with its source tarballs) for the sounds
dl="$repo/build/dl/ds9-windows"; mkdir -p "$dl" "$dir/Kit/python"
dget() { read -r url sum <<< "$1"; f="$dl/$(basename "$url")"; [[ -f "$f" ]] || { curl -sSfL -o "$f.part" "$url"; mv "$f.part" "$f"; }
  echo "$sum  $f" | sha256sum -c --quiet - || { echo "checksum mismatch: $f (delete it and run again)" >&2; exit 1; }; }
dget "https://www.python.org/ftp/python/3.14.4/python-3.14.4-embed-amd64.zip cda80a9b1e75c0f1b4f9872ca1b417f0d19bce32facc811aea9180e70fad5fb9"
wheels=(
  "https://files.pythonhosted.org/packages/cp314/n/numpy/numpy-2.3.5-cp314-cp314-win_amd64.whl e6a0bc88393d65807d751a614207b7129a310ca4fe76a74e5c7da5fa5671417e"
  "https://files.pythonhosted.org/packages/cp314/s/scipy/scipy-1.16.3-cp314-cp314-win_amd64.whl e5d42a9472e7579e473879a1990327830493a7047506d58d73fc429b84c1d49d"
  "https://files.pythonhosted.org/packages/cp314/p/pillow/pillow-12.1.1-cp314-cp314-win_amd64.whl 50480dcd74fa63b8e78235957d302d98d98d82ccbfac4c7e12108ba9ecbdba15"
)
for w in "${wheels[@]}"; do dget "$w"; done
( cd "$dir/Kit/python" && unzip -q "$dl/python-3.14.4-embed-amd64.zip" )
sp="$dir/Kit/python/Lib/site-packages"; mkdir -p "$sp"
for w in "${wheels[@]}"; do read -r url sum <<< "$w"; ( cd "$sp" && unzip -q -o "$dl/$(basename "$url")" ); done
printf 'python314.zip\r\n.\r\nLib\\site-packages\r\n' > "$(ls "$dir/Kit/python"/python*._pth)"
[[ -f "$repo/build/ds9/ffmpeg/windows-x64/ffmpeg.exe" ]] || "$GAME_FOLDER/scripts/build-ffmpeg-windows.sh" x64 | tail -1
cp -a "$repo/build/ds9/ffmpeg/windows-x64" "$dir/Kit/ffmpeg"
cp "$pay/README-Windows.txt" "$dir/README.txt"
cp "$repo/recomplauncher.json" "$dir/recomplauncher.json"      # RecompLauncher's Easy Setup, settings and cloud saves
# checks
cmp -s "$pay/System/DS9Layout.dll" "$repo/build/native/ds9-win32/DS9Layout.dll" || { echo "DS9Layout.dll differs from the build" >&2; exit 1; }
cmp -s "$pay/System/XOpenGLDrv.dll" "$repo/build/native/windows-x86-lightsets/XOpenGLDrv.dll" || { echo "XOpenGLDrv.dll is not the patched build" >&2; exit 1; }
bad="$(cd "$dir" && find . -type f \( -iname '*.u' -o -iname '*.dsm' -o -iname '*.uax' -o -iname '*.utx' -o -iname '*.mp3' \) | head -5)"
[[ -z "$bad" ]] || { echo "game content in the zip: $bad" >&2; exit 1; }
"$repo/scripts/check-no-oldunreal.sh" "$dir"
out="$repo/build/release/DS9TheFallen-$tag-windows-x86.zip"; mkdir -p "$(dirname "$out")"; rm -f "${out:?}"
(cd "$stage" && zip -qr -X "$out" DS9TheFallen)
echo "$(du -h "$out" | cut -f1)  $out  ($(unzip -l "$out" | tail -1 | awk '{print $2}') files)"
