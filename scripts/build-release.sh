#!/usr/bin/env bash
# Build everything a DS9 The Fallen release holds, from a clean clone, in one command (BUILD.md has the details):
#   scripts/build-release.sh <tag> [--code N] [--desktop] [--android] [--macos] [--game-dir DIR]
#                            [--accept-microsoft-license] [--accept-android-sdk-license] [--no-fetch] [--any-tag]
# -> build/release/DS9TheFallen-<tag>-linux-amd64.zip and .AppImage, DS9TheFallen-<tag>-windows-x86.zip and
#    DS9TheFallen-<tag>-android-arm64-x86_64.apk. The Linux and Windows zips carry the Kit that makes the game's part, the materials
#    (normal maps, scripts/materials.sh) among it, from the player's own install at the first start.
# --game-dir: your DS9 The Fallen install (default DS9_GAME_DIR, else the Wine prefix copy): only DS9.exe is read here, for the launcher
#   icon. No game file goes into a release.
# The app carries none of OldUnreal's files (it downloads the patch on the device); the build reads the patch to make the deltas of the
# port's changes and to find the libraries the engine needs, and scripts/android-release.sh checks the APK against it.
# --code: the Android version code (required with --android). Without --accept-microsoft-license there is no Windows zip.
# The first run downloads about 2 GB (469e, sysroots, the Microsoft C runtime and SDK, the Android SDK and NDK).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
cd "$repo"; . scripts/lib-build.sh; build_args "$@"
[[ -z "$game_dir" ]] || export DS9_GAME_DIR="$game_dir"
APT="clang llvm lld g++ binutils file python3 python3-numpy python3-scipy python3-pil python3-capstone ffmpeg squashfs-tools zip unzip rsync curl xz-utils bzip2 git"
host_check "$APT" clang g++ python3 zip unzip rsync curl xz ar file mksquashfs git ffmpeg; py_check "$APT" numpy scipy PIL
[[ $want_android == 0 ]] || { py_check "$APT" capstone; }
[[ -f "${DS9_GAME_DIR:-/nonexistent}/system/DS9.exe" ]] || echo "note: no DS9 install found (--game-dir): the launcher icon is left out" >&2

if [[ $want_desktop == 1 && -n "$ms" ]]; then      # the Windows zip's ffmpeg (scripts/build-ffmpeg-windows.sh)
  host_check "mingw-w64 nasm make pkg-config" x86_64-w64-mingw32-gcc nasm make pkg-config; fi
[[ $want_macos == 0 ]] || host_check "p7zip-full" 7z      # (the disk images)

if [[ $want_android == 1 && ! -f "${DS9_GAME_DIR:-/nonexistent}/system/DS9.exe" && ! -f "$GAME_FOLDER/android/app/src/ds9-res/mipmap-xxxhdpi/ic_launcher_foreground.png" ]]; then
  echo "the Android app needs the game's icon from your DS9 install: --game-dir <folder> (the one with system/DS9.exe); or build only --desktop" >&2; exit 2; fi

if [[ $do_fetch == 1 ]]; then
  step "fetching 469e, sysroots and tools"
  scripts/fetch-deps.sh --skip-227k --skip-arm64 $ms --ds9-android $( [[ $want_macos == 1 ]] && echo --macos )
  [[ $want_android == 0 ]] || scripts/fetch-deps.sh --skip-windows --skip-227k --ds9-android --android-x86_64
fi
if [[ $want_desktop == 1 ]]; then
  step "Linux zip and AppImage"
  scripts/linux-release.sh "$tag"
  if [[ -n "$ms" ]]; then step "Windows zip"; scripts/windows-release.sh "$tag"; else echo "no --accept-microsoft-license: no Windows zip" >&2; fi
fi
[[ $want_macos == 0 ]] || macos_image    # (scripts/lib-build.sh: scripts/package-macos.sh on MAC_HOST)
if [[ $want_android == 1 ]]; then
  android_sdk; export ANDROID_NDK
  R64="$repo/build/sysroot-release-linux-arm64"; RAM="$repo/build/sysroot-release-linux-amd64"
  step "Android: render devices and DS9's layout library (arm64)"
  scripts/build-gpudrv.sh 469 linux-arm64; scripts/build-gpudrv.sh android; scripts/build-axopengl.sh 469 linux-arm64
  PKG=SoftDrv PLATFORM=linux-arm64 SYSROOT="$R64" scripts/build-softdrv.sh
  PLATFORM=linux-arm64 SYSROOT="$R64" scripts/build-layout.sh
  step "Android: the app's libraries and the payload (arm64)"
  scripts/android-libs.sh; python3 -I tools/android_payload.py
  step "Android: the x86-64 side (Intel and AMD Chromebooks)"
  scripts/build-gpudrv.sh 469 linux-amd64; scripts/build-axopengl.sh 469 linux-amd64
  PKG=SoftDrv PLATFORM=linux-amd64 SYSROOT="$RAM" NAB_STATIC_CXX=1 scripts/build-softdrv.sh
  SYSROOT="$RAM" OUT_DIR="$repo/build/native/ds9-x86_64" PLATFORM=linux-amd64 scripts/build-layout.sh
  ANDROID_ABI=x86_64 scripts/android-libs.sh; python3 -I tools/android_payload.py --abi x86_64
  step "Android: the signed APK"
  scripts/android-release.sh "$tag" "$code"
fi
step "checksums"
( cd build/release && { ls DS9TheFallen-"$tag"-* 2> /dev/null || true; } | xargs -r sha256sum )
echo; echo "done: build/release/"
