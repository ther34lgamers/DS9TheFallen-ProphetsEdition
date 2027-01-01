#!/usr/bin/env bash
# The fixed native libraries of the DS9 Android app (arm64), all named lib*.so so Android extracts them to the app's executable
# native-library folder:
#   libld_so.so, libc_so_6.so, libm_so_6.so   the sysroot's glibc, patched for Android's seccomp filter (tools/patch_glibc_android.py)
#   libnabexe.so                               the preloaded shim, NAB RePumped's (android/shim/nabexe.c: the same 469e engine
#                                              and SDL2): /proc/self/exe, touch/keyboard/mouse into SDL, the menu-state file
#   libnabgpu.so                               NabGpuDrv's GLES 3 executor (scripts/build-gpudrv.sh android)
#   scripts/android-libs.sh   -> android/app/src/main/jniLibs/arm64-v8a/   (git-ignored; ANDROID_ABI=x86_64 -> jniLibs/x86_64/)
# Then tools/android_payload.py stages our modules and the sysroot libraries the engine needs (the engine itself is not in the app: it
# downloads OldUnreal's patch on the device). Needs an arm64 glibc sysroot (SYSROOT; default build/sysroot-arm64,
# scripts/fetch-deps.sh --ds9-android), clang and build/tools/lld; ANDROID_NDK for the executor when it is not built yet.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
abi="${ANDROID_ABI:-arm64-v8a}"; extra=()   # ANDROID_ABI=x86_64: ChromeOS on Intel/AMD, the x86_64 emulator (jniLibs/x86_64)
case "$abi" in
  arm64-v8a) t=aarch64-linux-gnu; sr="${SYSROOT:-$repo/build/sysroot-arm64}";
             ld="$sr/lib/ld-linux-aarch64.so.1" ;;
  x86_64)    t=x86_64-linux-gnu; sr="${SYSROOT:-$repo/build/sysroot-x86_64}"; ld="$sr/usr/lib64/ld-linux-x86-64.so.2"
             # Android's x86_64 filter blocks the old x86-64 calls glibc makes: the shim answers them (tools/shims/android_sigsys.c)
             extra=("$repo/tools/shims/android_sigsys.c"); [[ -f "${extra[0]}" ]] || extra=("$GAME_FOLDER/tools/shims/android_sigsys.c") ;;
  *) echo "unknown ANDROID_ABI $abi (arm64-v8a | x86_64)" >&2; exit 2 ;;
esac
[[ -f "$sr/lib/$t/libc.so.6" ]] || { echo "no $abi sysroot at $sr (scripts/fetch-deps.sh --ds9-android; x86_64: --android-x86_64 too; or set SYSROOT)" >&2; exit 2; }
shim="$repo/android/shim/nabexe.c"; [[ -f "$shim" ]] || shim="$GAME_FOLDER/android/shim/nabexe.c"     # (the release repo's place)
lld="$repo/build/tools/lld"; out="$GAME_FOLDER/android/app/src/main/jniLibs/$abi"
gcc="$(ls -d "$sr"/usr/lib/gcc/$t/* | sort -V | tail -1)"
mkdir -p "$out"; rm -f "$out"/*.so
. "$repo/scripts/lib-paths.sh"
cc=(clang --target=$t --sysroot="$sr" --gcc-install-dir="$gcc" -fuse-ld=lld ${lld:+--ld-path="$lld/ld.lld"})
"${cc[@]}" "${strip_paths[@]}" -shared -fPIC -O2 "$shim" "${extra[@]}" -o "$out/libnabexe.so"
lib="$sr/lib/$t"
python3 -I "$repo/tools/patch_glibc_android.py" "$ld" "$out/libld_so.so"
python3 -I "$repo/tools/patch_glibc_android.py" "$lib/libc.so.6" "$out/libc_so_6.so"
python3 -I "$repo/tools/patch_glibc_android.py" "$lib/libm.so.6" "$out/libm_so_6.so"
exe="$repo/build/nabgpudrv/android-$abi/libnabgpu.so"
[[ -f "$exe" ]] || ANDROID_ABI="$abi" "$repo/scripts/build-gpudrv.sh" android
cp -f "$exe" "$out/libnabgpu.so"
# AXOpenGLDrv's executor (scripts/build-axopengl.sh android; docs/RENDERERS.md): the GPU renderer with per-pixel lighting
ax="$repo/build/axopengl/android-$abi/libaxopengl.so"
[[ -f "$ax" ]] || ANDROID_ABI="$abi" "$repo/scripts/build-axopengl.sh" android
cp -f "$ax" "$out/libaxopengl.so"
chmod 755 "$out"/*.so
file "$out"/*.so | sed "s|$out/||"
