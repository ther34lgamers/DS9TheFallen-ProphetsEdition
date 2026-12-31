#!/usr/bin/env bash
# DS9 The Fallen for macOS: OldUnreal's 469e app (universal: Apple silicon and Intel) with DS9's engine code, XOpenGLDrvEX (the
# default renderer), the Kit that makes the game's part from the player's own DS9 The Fallen at the first start, and the
# Python and ffmpeg the Kit runs, without any of DS9's files. Starts on Linux (the Kit, as the Linux package's), then runs on
# the Mac over SSH (scripts/macos/remote.sh, MAC_HOST) and the package comes back (docs/MACOS.md).
#
#   scripts/package-macos.sh <tag> [--no-build]
#   -> build/macos/ds9/release/<tag>/DS9TheFallen-<tag>-macos.dmg and its .sha256, and DS9TheFallen-<tag>-macos-universal.zip: the same
#      app with recomplauncher.json beside it, as RecompLauncher installs a Mac app
#
# The disk image holds README.txt, a link to Applications and "DS9 The Fallen.app": 469e's app from OldUnreal's
# disk image (third_party/oldunreal-469e/dl, scripts/fetch-deps.sh --macos; SHA-256 of the image and of its executable
# checked) with:
#   Contents/MacOS/UnrealTournament, UCC  patched by scripts/build-layout.sh PLATFORM=macos (DS9's engine
#                                      changes, 469e's Intel MP3 fix, the settings folder ~/Library/Application Support/DS9 The
#                                      Fallen, the hooks; UCC: the script compiler for DS9's packages); their SHA-256 checked
#   Contents/MacOS/DS9Boot.dylib       makes the hooks live and loads DS9Layout.dylib (the executables need it inserted)
#   Contents/MacOS/DS9Layout.dylib     DS9's engine code (DS9Native)
#   Contents/MacOS/System/XOpenGLDrvEX.dylib, .int, _Settings.int   XOpenGL with per-pixel lighting (the default renderer:
#                                      the app's own XOpenGL takes ~150 ms a frame with DS9's materials)
#   Contents/MacOS/Launcher            the app's executable (tools/macos/launcher.c): runs Contents/Resources/launch.sh
#   Contents/Resources/launch.sh       desktop/macos/launch.sh: finds the install, runs the Kit, starts the engine
#   Contents/Resources/Kit/            the Linux Kit's scripts and tools (linux-package.sh --mac-kit), the layout table
#   Contents/Resources/python/         Python 3.14 with NumPy, SciPy (what the materials use) and Pillow: python-build-standalone's
#                                      builds and the wheels from PyPI, joined into one universal tree (scripts/macos/package.sh)
#   Contents/Resources/ffmpeg/         ffmpeg and ffprobe for the sounds (scripts/build-ffmpeg-macos.sh: LGPL, with
#                                      its sources)
#   Contents/Resources/DS9Mac.txt      tag and commit (the launcher makes the game's part again when it changes)
#   Contents/Info.plist                CFBundleExecutable Launcher, identifier org.realgamers.ds9fallen (the Android app's), version <tag>
# signed ad hoc (codesign -s -): players open it once with System Settings > Privacy & Security > Open Anyway (README.txt).
# Not in it: the software and Vulkan renderers, the HD textures.
#
# --no-build takes build/macos/ds9 (exe/, DS9Boot.dylib, DS9Layout.dylib) and build/macos/xopenglex/469/XOpenGLDrvEX.dylib as
# they are. The packager checks: nothing but the files named above is added to or changed in OldUnreal's app; the native
# files are universal; the app verifies.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
tag=""; build=1
for a in "$@"; do
  case "$a" in
    --no-build) build=0 ;;
    -h|--help) sed -n '2,/^set -euo/p' "$0" | sed '$d; s/^# \{0,1\}//'; exit 0 ;;
    -*) echo "unknown option $a" >&2; exit 2 ;;
    *) [[ -z "$tag" ]] || { echo "one tag only" >&2; exit 2; }; tag="$a" ;;
  esac
done
[[ -n "$tag" ]] || { echo "usage: $0 <tag> [--no-build]" >&2; exit 2; }
dmg=third_party/oldunreal-469e/dl/OldUnreal-UTPatch469e-macOS.dmg
DMG_SHA=b6b3a1f462e4b702df0eecf90d663ef1f847cc36aadca1ec6dd35278d091fa0d
EXE_SHA=49cdda6f3f25955906ff6b9a542d3b65afd8fd8d26a6273c0c47702b4f98b9ae
# the executables after build-layout.sh (it starts from the same image's)
OUR_SHA=(UnrealTournament:35ac0a261916d41ab54f0ed53d9aaa577d682b53745c8a0311dd760592ef72d8 UCC:589ff9890de0a17b70bb71d983fe6cf7d1d710bfce65d11117abcf5bf03bf6d5)
PY_TAG=20261210; PY_VER=3.14.11
pys=("cpython-$PY_VER+$PY_TAG-aarch64-apple-darwin-install_only_stripped.tar.gz 4c7cca8b18841a8eff308650f91a5655ec32671a09e8a15551f388aefc93f85e"
     "cpython-$PY_VER+$PY_TAG-x86_64-apple-darwin-install_only_stripped.tar.gz d1c2536b981cf825890ee90c5bcaedfd372fd459524c967d6527b9bb4622a9cd")
# PyPI's wheels (arm64: the Accelerate builds, macOS 14 or newer; older Macs play without the materials: materials.sh skips them)
whls=("arm64 numpy==2.5.5 macosx_14_0_arm64 numpy-2.5.5-cp314-cp314-macosx_14_0_arm64.whl 229743571f901a082f031f511dc4f926b4b4a714075d98b1ff2af62d836365ac"
      "arm64 scipy==1.18.1 macosx_14_0_arm64 scipy-1.18.1-cp314-cp314-macosx_14_0_arm64.whl 011413b7426b75012840e35649e00fe0a2c3bae89fed433876e3a99251572efc"
      "arm64 pillow==13.0.0 macosx_11_0_arm64 pillow-13.0.0-cp314-cp314-macosx_11_0_arm64.whl d9b0a2bee3f3e03e9f29057aedb807dbf1e1d96ee1b9d0f422d9db6c8583271d"
      "x86_64 numpy==2.5.5 macosx_10_15_x86_64 numpy-2.5.5-cp314-cp314-macosx_10_15_x86_64.whl ab3ff087826c49d07953d0219eb00663ce5b1a0ef0a6b757e1ac041b09387428"
      "x86_64 scipy==1.18.1 macosx_10_15_x86_64 scipy-1.18.1-cp314-cp314-macosx_10_15_x86_64.whl 83de5453a7799afc9048b4616bd085cef126e36412f0ea2f6370c36a2a3a51e7"
      "x86_64 pillow==13.0.0 macosx_10_15_x86_64 pillow-13.0.0-cp314-cp314-macosx_10_15_x86_64.whl 49c12af515073e9bf511e4ef736743bf70d531a643668722279314b937742ba4")
WH=build/dl/python-wheels-macos; prep=build/macos-prep/ds9
# the game's icon: the Android app's launcher icon, made from the player's DS9.exe (tools/android_payload.py;
# game art: git-ignored, never committed)
ICON=android/app/src/ds9-res/mipmap-xxxhdpi/ic_launcher.png
# (build-release.sh makes it only with --android: made here from the install's DS9.exe (DS9_GAME_DIR, default the Wine prefix copy) when it is missing)
if [[ ! -f "$repo/$ICON" ]]; then
  ds9exe="${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}/system/DS9.exe"
  if [[ -f "$ds9exe" ]]; then
    python3 -I "$repo/tools/android_icon.py" --exe "$ds9exe" --out "$repo/android/app/src/ds9-res" > /dev/null
  fi
fi
inputs=(build/xopenglex/469/linux-amd64/XOpenGLDrvEX.int build/xopenglex/469/linux-amd64/XOpenGLDrvEX_Settings.int "$ICON" "$dmg")
for p in "${pys[@]}"; do inputs+=("build/dl/python-macos/${p%% *}"); done
for w in "${whls[@]}"; do read -r arch _ _ n _ <<< "$w"; inputs+=("$WH/$arch/$n"); done

if [[ $(uname) != Darwin ]]; then
  cd "$repo"
  mkdir -p build/dl/python-macos "$WH/arm64" "$WH/x86_64"
  for p in "${pys[@]}"; do
    read -r n sum <<< "$p"; f="build/dl/python-macos/$n"
    [[ -f "$f" ]] || { curl -sSfL -o "$f.part" "https://github.com/astral-sh/python-build-standalone/releases/download/$PY_TAG/${n//+/%2B}"; mv "$f.part" "$f"; }
    echo "$sum  $f" | sha256sum -c --quiet - || { echo "checksum mismatch: $f (delete it and run again)" >&2; exit 1; }
  done
  for w in "${whls[@]}"; do
    read -r arch spec plat n sum <<< "$w"; f="$WH/$arch/$n"
    [[ -f "$f" ]] || python3 -m pip download -q --no-deps --only-binary=:all: --python-version 3.14 --platform "$plat" -d "$WH/$arch" "$spec"
    echo "$sum  $f" | sha256sum -c --quiet - || { echo "checksum mismatch: $f (delete it and run again)" >&2; exit 1; }
  done
  for f in "${inputs[@]}"; do
    [[ -f "$f" ]] || { echo "no $f (scripts/build-xopenglex.sh 469 linux-amd64, scripts/fetch-deps.sh --macos; the icon: tools/android_payload.py)" >&2; exit 2; }
  done
  for f in ffmpeg-8.0.1.tar.xz libogg-1.3.6.tar.xz libvorbis-1.3.7.tar.xz; do
    [[ -f "build/dl/ffmpeg-windows/$f" || -x build/macos/khg/ffmpeg/ffmpeg ]] || { echo "no build/dl/ffmpeg-windows/$f (scripts/build-ffmpeg-macos.sh fetches it)" >&2; exit 2; }
  done
  # the layout table the Kit carries (build-layout.sh's plain Linux build; build-release.sh builds its own into other folders)
  [[ -f build/native/ds9/layout-table.txt ]] || "$GAME_FOLDER/scripts/build-layout.sh" > /dev/null
  # the engine's patched executables and the generated inputs of the libraries (made here; the libraries on the Mac, over SSH)
  [[ -f build/macos/ds9/DS9Natives.inc ]] || PLATFORM=macos "$GAME_FOLDER/scripts/build-layout.sh" | grep -E '^built|^hooks|rror'
  # the Kit (made here: it takes the script sources git tracks)
  rm -rf "$prep"; "$GAME_FOLDER/scripts/linux-package.sh" --mac-kit "$prep" | grep -v '^== '
  commit="$(git rev-parse --short HEAD)"; [[ -z "$(git status --porcelain)" ]] || commit+="+changes"
  exec env MAC_SYNC="${inputs[*]} $prep build/dl/ffmpeg-windows" MAC_ENV="UEM_COMMIT=$commit" \
    "$repo/scripts/macos/remote.sh" scripts/package-macos.sh "$@"
fi

cd "$repo"; source scripts/macos/package.sh
for f in "${inputs[@]}" "$prep/Kit/scripts/linux-package.sh" "$prep/Kit/build/native/ds9/layout-table.txt"; do [[ -f "$f" ]] || { echo "no $f" >&2; exit 2; }; done
if [[ $build == 1 ]]; then
  PLATFORM=macos scripts/build-layout.sh | grep -E '^built|^hooks|rror'
  EX=1 PLATFORM=macos scripts/build-xopengl.sh | grep -E '^built|rror'
fi
[[ -x build/macos/khg/ffmpeg/ffmpeg ]] || scripts/build-ffmpeg-macos.sh | tail -2
d=build/macos/ds9; xgl=build/macos/xopenglex/469/XOpenGLDrvEX.dylib
for f in "$d/DS9Boot.dylib" "$d/DS9Layout.dylib" "$xgl"; do
  [[ -f "$f" ]] || { echo "no $f" >&2; exit 2; }
  [[ "$(lipo -archs "$f")" == "x86_64 arm64" ]] || { echo "$f: $(lipo -archs "$f"), not x86_64 + arm64" >&2; exit 2; }
done
for e in "${OUR_SHA[@]}"; do
  [[ "$(shasum -a 256 "$d/exe/${e%%:*}" | cut -d' ' -f1)" == "${e#*:}" ]] || { echo "$d/exe/${e%%:*}: not the executable this script knows (build-layout.sh changed? update OUR_SHA)" >&2; exit 2; }
done
commit="${UEM_COMMIT:-unknown}"

out="build/macos/ds9/release/$tag"; stage="build/macos/ds9/stage-$tag"; top="$stage/DS9TheFallen"
rm -rf "$stage"; mkdir -p "$out" "$top"
app="$top/DS9 The Fallen.app"; C="$app/Contents"; S="$C/MacOS/System"
mac_app_from_dmg "$dmg" "$DMG_SHA" UnrealTournament.app Contents/MacOS/UnrealTournament "$EXE_SHA" "$app"
mac_snapshot "$app" "$stage/stock"

install -m 755 "$d/exe/UnrealTournament" "$d/exe/UCC" "$d/DS9Boot.dylib" "$d/DS9Layout.dylib" "$C/MacOS/"
install -m 755 "$xgl" "$S/"
install -m 644 build/xopenglex/469/linux-amd64/XOpenGLDrvEX.int build/xopenglex/469/linux-amd64/XOpenGLDrvEX_Settings.int "$S/"
cp -R "$prep/Kit" "$C/Resources/Kit"
find "$C/Resources/Kit" -name '__pycache__' -prune -exec rm -rf {} +
# the Kit's Python: the standard library and the materials' modules (of SciPy, what scipy.ndimage needs)
ds9_trim() {
  ( cd "$1/scipy" && for x in *; do
      case "$x" in __init__.py|_lib|linalg|ndimage|special|_external|_cyutility*|__config__.py|version.py|_distributor_init.py) ;;
                   *) [[ -d "$x" ]] && rm -rf "$x" ;; esac
    done )
}
mac_python "build/dl/python-macos/${pys[0]%% *}" "build/dl/python-macos/${pys[1]%% *}" "$C/Resources/python" "$WH" ds9_trim
cp -R build/macos/khg/ffmpeg "$C/Resources/ffmpeg"

mac_launcher "$app"
install -m 755 desktop/macos/launch.sh "$C/Resources/launch.sh"
printf 'version %s\ncommit %s\n' "$tag" "$commit" > "$C/Resources/DS9Mac.txt"
mac_plist "$app" org.realgamers.ds9fallen "DS9 The Fallen" "$tag"
mac_icon "$app" "$ICON"

M=./Contents/MacOS; MS=./Contents/MacOS/System
kitfiles="$(cd "$app" && find ./Contents/Resources/Kit ./Contents/Resources/python ./Contents/Resources/ffmpeg \( -type f -o -type l \) | tr '\n' ' ')"
mac_check_changes "$app" "$stage/stock" \
  "$M/Launcher $M/DS9Boot.dylib $M/DS9Layout.dylib $MS/XOpenGLDrvEX.dylib $MS/XOpenGLDrvEX.int $MS/XOpenGLDrvEX_Settings.int ./Contents/Resources/DS9Mac.txt ./Contents/Resources/launch.sh ./Contents/Resources/AppIcon.icns $kitfiles" \
  "./Contents/Info.plist $M/UnrealTournament $M/UCC"
codesign --force -s - --identifier org.realgamers.ds9fallen.ucc "$C/MacOS/UCC"
codesign --force -s - --identifier org.realgamers.ds9fallen.engine "$C/MacOS/UnrealTournament"
# (the .int files too: in Contents/MacOS everything is taken for code, as NAB's package does)
mac_sign "$app" "$C/MacOS/DS9Boot.dylib" "$C/MacOS/DS9Layout.dylib" "$S/XOpenGLDrvEX.dylib" "$S/XOpenGLDrvEX.int" "$S/XOpenGLDrvEX_Settings.int"
# (only now: run from inside an app with an invalid signature, macOS kills them and shows an "is damaged" dialog)
"$C/Resources/python/bin/python3" -I -B -c 'import sys, numpy, scipy.ndimage, PIL.Image; print("python", sys.version.split()[0], "numpy", numpy.__version__)'
"$C/Resources/ffmpeg/ffmpeg" -hide_banner -version | head -1
codesign --verify --deep --strict "$app"

cat > "$top/README.txt" <<EOF
DS9 The Fallen for macOS ($tag), on OldUnreal's Unreal Tournament 469e engine
================================================================================

The same game as DS9 The Fallen for Linux, Windows and Android, for Apple silicon and Intel Macs, macOS 11 or newer. It has no files of the game: you need your own DS9 The Fallen (the CD or
GOG version), installed on a PC and copied from there.

Installation
  1. Drag "DS9 The Fallen.app" to Applications (or anywhere).
  2. The first time, macOS says it cannot check the app for malicious software (it is not signed by a registered Apple
     developer). Open System Settings > Privacy & Security, scroll down to the message about "DS9 The Fallen" and click
     "Open Anyway". Later starts open normally.
  3. At the first start the app sets up the game's engine, once, in a window that shows each step and the progress: it
     downloads OldUnreal's Unreal Tournament patch 469e for macOS from github.com/OldUnreal (about 94 MB) and checks it against its
     checksum (this disk image carries none of OldUnreal's files: they may not be redistributed), installs it with this
     app's files into ~/Library/Application Support/DS9 The Fallen Engine and deletes the download. It needs an internet connection,
     once; a newer version of this app adds its own files again without a new download.
  4. Then the app asks for your DS9 The Fallen folder: the one with system, maps, textures, sounds, int and
     mp3. It is not asked when that folder is beside the app, named "DS9 The Fallen". The folder is only read.
  4. The first start then makes the game's part from that folder, which takes a few minutes (about 750 MB): the game's
     scripts rebuilt for 469e, the maps, textures and sounds converted, the materials made (with the Python and ffmpeg inside
     the app; nothing else needs to be installed). A notification says when it is done.

Playing
  The renderer is XOpenGL with per-pixel lighting and DS9's materials (relief and reflections);
  the materials need macOS 14 or newer on Apple silicon (older versions play without them).

Where things are
  Settings (DS9.ini, DS9User.ini), saves, logs and the game's part: ~/Library/Application Support/DS9 The Fallen (the log of
  the first start: System/DS9Data.log).
  To choose another game folder: open -a "DS9 The Fallen" --args --choose-game-dir
  To make the game's part again: open -a "DS9 The Fallen" --args --remake-data

Inside the app: Python $PY_VER (python-build-standalone, PSF license) with NumPy, SciPy (BSD) and Pillow (MIT-CMU), and
FFmpeg 8.0.1 (LGPL 2.1; its sources and how it was built are in Contents/Resources/ffmpeg).

Built from commit $commit of the port source. OldUnreal's 469e: https://www.oldunreal.com
EOF

# OldUnreal's files out: the image carries the setup app, which makes this app at the first start (scripts/macos/package.sh)
mac_ou_wrap "$app" "DS9 The Fallen Engine" "Unreal Tournament patch 469e"
# RecompLauncher's zip, before mac_dmg adds the link to Applications. Checked as the launcher gets it: unpacked without extended
# attributes, the app verifies and its setup makes the engine in RECOMPLAUNCHER_DATA and nowhere else
zip_out="$repo/$out/DS9TheFallen-$tag-macos-universal.zip"; rm -f "$zip_out"
cp recomplauncher.json "$top/"; (cd "$top" && zip -qryX "$zip_out" "DS9 The Fallen.app" README.txt recomplauncher.json); rm "$top/recomplauncher.json"
z="$(mktemp -d)"; mkdir "$z/home"; (cd "$z" && unzip -q "$zip_out")
codesign --verify --deep --strict "$z/DS9 The Fallen.app"
made="$(env -i HOME="$z/home" PATH=/usr/bin:/bin:/usr/sbin:/sbin RECOMPLAUNCHER_DATA="$z/recompdata" OU_SETUP_ONLY=1 OU_LOCAL_DIR="$repo/$(dirname "$dmg")" \
  /bin/bash "$z/DS9 The Fallen.app/Contents/Resources/launch.sh" --prepare --fetch-oldunreal | tail -1)"
[[ "$made" == "$z/recompdata/engine/DS9 The Fallen.app" ]] && codesign --verify --deep --strict "$made" && [[ -z "$(ls -A "$z/home")" ]] ||
  { echo "the setup from the zip failed: $made" >&2; rm -rf "$z"; exit 1; }
rm -rf "$z"
dmg_out="$out/DS9TheFallen-$tag-macos.dmg"
mac_dmg "$top" "DS9 The Fallen" "$dmg_out"
rm -rf "$stage"   # (the image has it all)
(cd "$out" && shasum -a 256 "$(basename "$zip_out")" > "$(basename "$zip_out").sha256")
echo "built $zip_out ($(du -h "$zip_out" | cut -f1))"
echo "built $repo/$dmg_out ($(du -h "$dmg_out" | cut -f1))"
