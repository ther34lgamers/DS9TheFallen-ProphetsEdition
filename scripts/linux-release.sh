#!/usr/bin/env bash
# The Linux release for a tag: the zip and the AppImage (x86-64). Both hold our files only (scripts/linux-package.sh --payload, wrapped by
# scripts/make-linux-package.sh): DS9Layout.so, XOpenGLDrv(EX), the launcher, and the Kit that makes the game's part from the player's own
# install, with the deltas of the changes made to 469e's Engine.so/Fire.so/Editor.so. No game content and none of OldUnreal's files (they may
# not be redistributed): the first start downloads 469e (packaging/setup, oldunreal.manifest pins its SHA-256), unpacks it, lays our files over
# it and applies the deltas (tools/ou_patch.py), then asks for the player's DS9 install and makes the game's part (about 5 minutes).
#   scripts/linux-release.sh <tag>
#   -> build/release/DS9TheFallen-<tag>-linux-amd64.zip and DS9TheFallen-<tag>-linux-amd64.AppImage (scripts/make-appimage.sh)
# Builds the library first, against the release sysroot with libstdc++ linked in (SYSROOT=build/sysroot-release-linux-amd64
# scripts/build-layout.sh -> build/native/ds9-release), and checks: the library needs no newer glibc than 469e's engine and no
# libstdc++, its class table is the development build's, no OldUnreal file is in the package (scripts/check-no-oldunreal.sh).
# Needs scripts/fetch-deps.sh (469e for Linux: only to make the deltas and check glibc, lld, the release sysroots, the AppImage runtimes),
# clang, zip, mksquashfs, and the game install (DS9_GAME_DIR, default the Wine prefix copy) for the icon, taken from its DS9.exe as the
# Android app's is (tools/game_icon.py).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
tag="${1:?usage: linux-release.sh <tag>}"
sr="$repo/build/sysroot-release-linux-amd64"; lib="$repo/build/native/ds9-release"; patch="$repo/third_party/oldunreal-469e/patch-linux-amd64"
[[ -d "$sr/usr/include/SDL2" ]] || { echo "no release sysroot at $sr (scripts/fetch-deps.sh)" >&2; exit 2; }
for c in zip mksquashfs readelf; do command -v $c > /dev/null || { echo "$c is needed" >&2; exit 2; }; done
[[ -f "$repo/build/tools/appimage-runtime/runtime-x86_64" ]] || { echo "no AppImage runtime (scripts/fetch-deps.sh)" >&2; exit 2; }
SYSROOT="$sr" OUT_DIR="$lib" "$GAME_FOLDER/scripts/build-layout.sh" | tail -1
SYSROOT="$sr" NAB_STATIC_CXX=1 LIGHT_SETS=1 "$repo/scripts/build-xopengl.sh" | tail -1; cp -f "$repo/build/native/linux-amd64-lightsets/XOpenGLDrv.so" "$lib/"
SYSROOT="$sr" NAB_STATIC_CXX=1 "$repo/scripts/build-xopenglex.sh" 469 linux-amd64 | tail -1      # XOpenGL with per-pixel lighting, beside it
stage="$(mktemp -d)"; trap 'rm -rf "$stage"' EXIT
dir="$stage/DS9TheFallen"
DS9_XOPENGL="$lib/XOpenGLDrv.so" DS9_LIB_DIR="$lib" DS9_VERSION="$tag" "$GAME_FOLDER/scripts/linux-package.sh" --payload "$dir" | grep -v '^== '
# checks: glibc and libstdc++ (as scripts/package-release.sh), the library just built, no game content
glibc_max() { readelf -V --wide "$1" | grep -oE 'Name: GLIBC_[0-9.]+' | sed 's/.*_//' | sort -V | tail -1; }
need="$(glibc_max "$dir/System64/DS9Layout.so")"; limit="$(glibc_max "$patch/System64/Core.so")"
if [[ "$(printf '%s\n%s\n' "$need" "$limit" | sort -V | tail -1)" != "$limit" ]] || readelf -d "$dir/System64/DS9Layout.so" | grep -q 'libstdc++'; then
  echo "DS9Layout.so needs glibc $need (engine: $limit) or libstdc++" >&2; exit 1; fi
cmp -s "$dir/System64/DS9Layout.so" "$lib/DS9Layout.so" || { echo "DS9Layout.so differs from the build" >&2; exit 1; }
[[ ! -f "$repo/build/native/ds9/layout-table.txt" ]] || cmp -s "$dir/System/DS9Layout.txt" "$repo/build/native/ds9/layout-table.txt" ||
  { echo "the release library's class table differs from the development build's" >&2; exit 1; }
cmp -s "$dir/System64/XOpenGLDrv.so" "$lib/XOpenGLDrv.so" || { echo "XOpenGLDrv.so is not the patched build" >&2; exit 1; }
need="$(glibc_max "$dir/System64/XOpenGLDrv.so")"; own="$(glibc_max "$patch/System64/XOpenGLDrv.so")"
if [[ "$(printf '%s\n%s\n' "$need" "$own" "$limit" | sort -V | tail -1)" == "$need" && "$need" != "$own" && "$need" != "$limit" ]]; then echo "XOpenGLDrv.so needs glibc $need (469e's own $own)" >&2; exit 1; fi
bad="$(cd "$dir" && find . -type f \( -iname '*.dsm' -o -iname '*.uax' -o -iname '*.utx' -o -iname '*.umx' -o -iname '*.mp3' \) | head -5)"
while IFS= read -r -d '' u; do bad+=" ${u#$dir/}"; done < <(find "$dir" -type f -iname '*.u' -print0)
[[ -z "$bad" ]] || { echo "game content in the release: $bad" >&2; exit 1; }
echo "   glibc needed: $limit (engine and library)"
if [[ ! -f "$dir/DS9TheFallen.png" || ! -f "$dir/DS9TheFallen.bmp" ]]; then      # a build without the game: a plain one (the AppImage needs one)
  echo "note: no DS9.exe (DS9_GAME_DIR): a plain icon instead of the game's" >&2
  python3 -I - "$dir" <<'PYEOF'
import sys
from PIL import Image, ImageDraw
im = Image.new("RGB", (32, 32), (24, 32, 56)); ImageDraw.Draw(im).ellipse((6, 6, 25, 25), outline=(214, 170, 90), width=3)
im.save(sys.argv[1] + "/DS9TheFallen.bmp"); im.resize((256, 256), Image.LANCZOS).save(sys.argv[1] + "/DS9TheFallen.png")
PYEOF
fi
"$repo/scripts/check-no-oldunreal.sh" "$dir"
out="$repo/build/release/DS9TheFallen-$tag-linux-amd64.zip"; mkdir -p "$(dirname "$out")"; rm -f "${out:?}"
"$repo/scripts/make-linux-package.sh" --game ds9 --arch amd64 --payload "$dir" --top DS9TheFallen --start DS9TheFallen.sh --desktop "DS9 The Fallen.desktop" \
  --id "$tag $(git -C "$repo" rev-parse --short HEAD 2>/dev/null || echo unknown)" --out "$out" --readme "$dir/README-Linux.txt"
echo "$(du -h "$out" | cut -f1)  $out"
"$repo/scripts/make-appimage.sh" "$out" | sed 1d
# RecompLauncher reads the file from the image's top folder: a release without it would lose its players' setup and cloud saves
unsquashfs -o "$(stat -c %s "$repo/build/tools/appimage-runtime/runtime-x86_64")" -cat "${out%.zip}.AppImage" recomplauncher.json 2>/dev/null | cmp -s - "$repo/recomplauncher.json" ||
  { echo "the AppImage has no recomplauncher.json, or another one" >&2; exit 1; }
