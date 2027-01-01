#!/usr/bin/env bash
# Build the release APK of the DS9 The Fallen Android app (469e engine) for a tag:
#   scripts/android-release.sh <tag> <version code>      e.g. scripts/android-release.sh v0.1.0
# -> build/release/DS9TheFallen-<tag>-android-arm64.apk (-android-arm64-x86_64.apk with the x86_64 libraries), signed with the release key (android/app/build.gradle.kts: default
#    ~/.config/ds9-fallen-android/release.jks + release.pass, or DS9_RELEASE_KEYSTORE / DS9_RELEASE_PASSFILE). Every published APK must
#    carry the same signature and a growing version code (default 1), or Android refuses the update.
#    APK_DEBUG=1: a debug build; DS9_DEBUG_SUFFIX=.test gives it its own app id, so it installs beside the release app.
# Uses the payload staged in android (scripts/android-libs.sh, then tools/android_payload.py) and
# checks it: every packaged library identical to the staged one, the app's fixed libraries present, no file of OldUnreal's (the app
# downloads the engine on the device), the release key, not debuggable.
# (Adapted from the Unreal Gold app's.)
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"   # shared part (the root in the flat release repo)
tag="${1:?usage: android-release.sh <tag> <version code>}"; code="${2:-}"; name="${tag#v}"
[[ "$code" =~ ^[1-9][0-9]*$ ]] || { echo "usage: android-release.sh <tag> <version code> (the version code: above the published app's; BUILD.md says how to choose it)" >&2; exit 2; }
. "$repo/scripts/android-env.sh"; sdk="$ANDROID_HOME"; jdk="$JAVA_HOME"     # fetch-android-sdk.sh's SDK, else the environment's
bt="$(ls -d "$sdk"/build-tools/* | sort -V | tail -1)"
key="${DS9_RELEASE_KEYSTORE:-$HOME/.config/ds9-fallen-android/release.jks}"
[[ "${APK_DEBUG:-0}" == 1 ]] || [[ -f "$key" ]] || "$repo/scripts/android-newkey.sh" "$key" ds9fallen "CN=DS9 The Fallen for Android, O=local build"     # a clean machine has none: make one (it says what that means)
jnir="$GAME_FOLDER/android/app/src/main/jniLibs"; jni="$jnir/arm64-v8a"; manifest="$GAME_FOLDER/android/app/src/main/assets/ds9-payload.txt"
# the launcher icon is the game's own, made from the install's DS9.exe by tools/android_payload.py: no app without it
[[ -f "$GAME_FOLDER/android/app/src/ds9-res/mipmap-xxxhdpi/ic_launcher_foreground.png" ]] || { echo "no launcher icon: it is made from your install's DS9.exe (--game-dir or DS9_GAME_DIR, then tools/android_payload.py)" >&2; exit 1; }
[[ -f "$GAME_FOLDER/android/app/src/main/assets/oldunreal.txt" && -d "$GAME_FOLDER/android/app/src/main/assets/oudelta-arm64-v8a" ]] || { echo "no pinned engine download or no deltas (assets/oldunreal.txt, assets/oudelta-arm64-v8a): run tools/android_payload.py" >&2; exit 1; }
[[ -f "$manifest" ]] || { echo "no staged payload: scripts/android-libs.sh, then tools/android_payload.py" >&2; exit 1; }
for need in libld_so.so libc_so_6.so libm_so_6.so libnabexe.so libnabgpu.so libaxopengl.so; do [[ -f "$jni/$need" ]] || { echo "missing $need (android-libs.sh)" >&2; exit 1; }; done
# every library the payload manifest names must be staged: android-libs.sh empties the folder, so running it after android_payload.py
# leaves the manifest without its engine
miss=0; while read -r _ lib _; do [[ -f "$jni/$lib" ]] || { echo "payload library missing: $lib" >&2; miss=$((miss + 1)); }; done < "$manifest"
[[ $miss == 0 ]] || { echo "$miss payload libraries are not staged: run android_payload.py again (after android-libs.sh)" >&2; exit 1; }
if [[ -d "$jnir/x86_64" ]]; then      # x86_64 too (ChromeOS on Intel/AMD): ANDROID_ABI=x86_64 android-libs.sh, then android_payload.py --abi x86_64
  x="$jnir/x86_64"; xm="$GAME_FOLDER/android/app/src/main/assets/ds9-payload-x86_64.txt"
  [[ -d "$GAME_FOLDER/android/app/src/main/assets/oudelta-x86_64" ]] || { echo "jniLibs/x86_64 without assets/oudelta-x86_64: run android_payload.py --abi x86_64" >&2; exit 1; }
  [[ -f "$xm" ]] || { echo "jniLibs/x86_64 without ds9-payload-x86_64.txt: run android_payload.py --abi x86_64" >&2; exit 1; }
  for need in libld_so.so libc_so_6.so libm_so_6.so libnabexe.so libnabgpu.so libaxopengl.so; do [[ -f "$x/$need" ]] || { echo "missing x86_64 $need (ANDROID_ABI=x86_64 android-libs.sh)" >&2; exit 1; }; done
  miss=0; while read -r _ lib _; do [[ -f "$x/$lib" ]] || { echo "x86_64 payload library missing: $lib" >&2; miss=$((miss + 1)); }; done < "$xm"
  [[ $miss == 0 ]] || { echo "$miss x86_64 payload libraries are not staged: run android_payload.py --abi x86_64 again" >&2; exit 1; }
  # the same engine modules for both ABIs: a jniLibs/x86_64 left from an older build (it would ship silently) lacks the newer ones
  mods() { awk '$1 == "mod" {sub(/-(arm64|amd64)$/, "", $3); print $3}' "$1" | sort; }
  d="$(diff <(mods "${xm%-x86_64.txt}.txt") <(mods "$xm"))" || { echo "the x86_64 payload's modules differ from arm64's (< arm64, > x86_64): stage both from this build, or remove jniLibs/x86_64 for an arm64-only APK" >&2; echo "$d" >&2; exit 1; }
fi

variant=Release; sfx=""; [[ "${APK_DEBUG:-0}" == 1 ]] && { variant=Debug; sfx="-debug"; }      # APK_DEBUG=1: a debug build (debug-signed by Gradle, debuggable)
cd "$GAME_FOLDER/android"
# (the key by its path: Java takes the home folder from the account, not from HOME)
DS9_RELEASE_KEYSTORE="$key" JAVA_HOME="$jdk" ANDROID_HOME="$sdk" GRADLE_USER_HOME="${GRADLE_USER_HOME:-$repo/build/gradle-home}" ./gradlew --no-daemon -q \
  -Pds9VersionName="$name" -Pds9VersionCode="$code" ${DS9_DEBUG_SUFFIX:+-Pds9DebugSuffix="$DS9_DEBUG_SUFFIX"} :app:assemble${variant}
apk="$GAME_FOLDER/android/app/build/outputs/apk/${variant,,}/app-${variant,,}.apk"
[[ -f "$apk" ]] || { echo "Gradle made no signed app ($apk): is the key ($key) with its release.pass there?" >&2; exit 1; }
# Gradle can keep stale native libraries under reused names: every packaged library must be the staged one
bad=0; n=0
for f in "$jnir"/*/lib*.so; do
  b="$(basename "$f")"; abi="$(basename "$(dirname "$f")")"; n=$((n + 1))
  [[ "$(unzip -p "$apk" "lib/$abi/$b" | md5sum | cut -c1-32)" == "$(md5sum "$f" | cut -c1-32)" ]] || { echo "MISMATCH $b" >&2; bad=$((bad + 1)); }
done
[[ $bad == 0 ]] || { echo "$bad of $n libraries differ in $apk" >&2; exit 1; }
# none of OldUnreal's files: the app downloads the patch on the device (EngineSetup.java). The check needs the archives in third_party
# (they are there: android_payload.py read the engine from them)
ouc="$(mktemp -d)"; unzip -q "$apk" -d "$ouc"; OU_CHECK_STRICT=1 "$repo/scripts/check-no-oldunreal.sh" "$ouc" || { rm -rf "$ouc"; echo "$apk carries OldUnreal files" >&2; exit 1; }; rm -rf "$ouc"
certs="$(JAVA_HOME="$jdk" "$bt/apksigner" verify --print-certs "$apk")"
[[ "${APK_DEBUG:-0}" == 1 ]] || grep -q "Signer #1 certificate DN: CN=DS9 The Fallen for Android" <<< "$certs" \
  || { echo "$apk is not signed with the release key" >&2; exit 1; }
# (read once: `aapt2 | grep -q` under pipefail fails whenever grep stops reading before aapt2 has written everything, SIGPIPE)
badging="$("$bt/aapt2" dump badging "$apk")"
grep -q "versionName='$name'" <<< "$badging" || { echo "$apk does not have version $name" >&2; exit 1; }
grep -q "versionCode='$code'" <<< "$badging" || { echo "$apk does not have version code $code" >&2; exit 1; }
[[ "${APK_DEBUG:-0}" == 1 ]] || { grep -q "application-debuggable" <<< "$badging" && { echo "$apk is debuggable" >&2; exit 1; }; }
abis=arm64; [[ -d "$jnir/x86_64" ]] && abis=arm64-x86_64
out="$repo/build/release/DS9TheFallen-$tag-android-$abis$sfx.apk"; mkdir -p "$(dirname "$out")"; rm -f "${out:?}"
cp -f "$apk" "$out"
echo "$(du -h "$out" | cut -f1)  $out  (version $name, code $code, release-signed, $n libraries checked)"
