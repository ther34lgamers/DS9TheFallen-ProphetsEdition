#!/usr/bin/env bash
# Build the layout experiment (src/native/DS9Layout, docs/GATE3_DESIGN.md experiment E1) for Linux x64 and write the
# table of game-only variables per engine class that it reads.
#   scripts/build-layout.sh      -> build/native/ds9/DS9Layout.so, build/native/ds9/layout-table.txt
#   PLATFORM=linux-arm64 ...                      -> build/native/ds9-arm64/ (the engine Android runs; cross build)
#   SYSROOT=<dir> OUT_DIR=<dir> ...                the release build of the above (scripts/linux-release.sh): clang + lld against that
#                                                 sysroot (build/sysroot-release-linux-amd64), libstdc++/libgcc linked in
#   PLATFORM=macos ...                            -> build/macos/ds9/: DS9Layout.dylib and DS9Boot.dylib (universal) for OldUnreal's
#                                                 statically linked 469e app, and its two executables with the hooks patched in
#                                                 (exe/UnrealTournament, exe/UCC: tools/macos/mac_hook_patch.py, mac-hooks.txt). The
#                                                 generated inputs are made here, the libraries on the Mac (scripts/macos/remote.sh,
#                                                 MAC_HOST; docs/MACOS.md)
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
sdk="$repo/third_party/oldunreal-469e/sdk"; platform="${PLATFORM:-linux-amd64}"
. "$repo/scripts/lib-paths.sh"
case "$platform" in
  linux-amd64) sys="$repo/third_party/oldunreal-469e/patch-linux-amd64/System64"; out="${OUT_DIR:-$repo/build/native/ds9}"
    if [[ -n "${SYSROOT:-}" ]]; then      # the release build (scripts/linux-release.sh): against Ubuntu 20.04's glibc, libstdc++/libgcc
      sr="$SYSROOT"; lld="$repo/build/tools/lld"; [[ -x "$lld/ld.lld" ]] || lld=""      # linked in, so it needs no newer glibc than 469e (2.14)
      gcc="$(ls -d "$sr"/usr/lib/gcc/x86_64-linux-gnu/* | sort -V | tail -1)"
      cxx=(${CXX:-clang++} --target=x86_64-linux-gnu --sysroot="$sr" --gcc-install-dir="$gcc" -msse -msse2 -D__LINUX_X86__=1 -DENGINE_ARCHITECTURE='"amd64"')
      link=(-fuse-ld=lld ${lld:+--ld-path="$lld/ld.lld"} -static-libstdc++ -static-libgcc)
      sdlc=(-I"$sr/usr/include/SDL2"); sdll=("$sr/usr/lib/x86_64-linux-gnu/libSDL2-2.0.so")
    else
      cxx=(${CXX:-g++} -msse -msse2 -D__LINUX_X86__=1 -DENGINE_ARCHITECTURE='"amd64"'); link=()
      sdlc=($(pkg-config --cflags sdl2)); sdll=($(pkg-config --libs sdl2))
    fi ;;
  linux-arm64) sys="$repo/third_party/oldunreal-469e/patch-linux-arm64/SystemARM64"; out="$repo/build/native/ds9-arm64"   # cross: clang + lld + sysroot, as scripts/build-native.sh
    sr="${SYSROOT:-$repo/build/sysroot-arm64}"; [[ -d "$sr" ]] || sr="$repo/build/sysroot-release-linux-arm64"      # the release sysroot has the older glibc
    lld="$repo/build/tools/lld"; [[ -x "$lld/ld.lld" ]] || lld=""
    gcc="$(ls -d "$sr"/usr/lib/gcc/aarch64-linux-gnu/* | sort -V | tail -1)"
    cxx=(${CXX:-clang++} --target=aarch64-linux-gnu --sysroot="$sr" --gcc-install-dir="$gcc" -D__LINUX_ARM__=1 -DENGINE_ARCHITECTURE='"arm64"')
    link=(-fuse-ld=lld ${lld:+--ld-path="$lld/ld.lld"} -static-libstdc++ -static-libgcc)
    sdlc=(-I"$sr/usr/include/SDL2"); sdll=("$sr/usr/lib/aarch64-linux-gnu/libSDL2-2.0.so") ;;
  windows-x86) sys="$repo/third_party/oldunreal-469e/patch-windows/System"; out="$repo/build/native/ds9-win32" ;;   # clang-cl + lld-link + the xwin CRT/SDK (as scripts/build-softdrv.sh)
  macos) sys="$repo/third_party/oldunreal-469e/patch-linux-amd64/System64"; out="$repo/build/macos/ds9"
    if [[ $(uname) == Darwin ]]; then
      # the libraries, from the inputs made on Linux (DS9Natives.inc, C3DSchema.inc, MacHookTable.h, MacHookTramps.S)
      source "$repo/scripts/macos/module.sh"
      for f in DS9Natives.inc C3DSchema.inc MacHookTable.h MacHookTramps.S; do [[ -f "$out/$f" ]] || { echo "no $out/$f (run this on Linux)" >&2; exit 2; }; done
      MAC_EXPORTS="-Wl,-exported_symbol,_MacHookInstall" mac_module 469 "$out/DS9Boot.dylib" -DMAC_HOOK_TABLE="\"$out/MacHookTable.h\"" \
        -DMAC_BOOT_LIBRARY='"DS9Layout.dylib"' -- "$repo/src/native/common/MacBoot.cpp" "$out/MacHookTramps.S"
      pad="$repo/src/native/NabCompat"; [[ -d "$pad" ]] || pad="$GAME_FOLDER/src/native/NabCompat"
      mac_module 469 "$out/DS9Layout.dylib" -I"$sdk/Render/Inc" -I"$out" -I"$pad" -I"$(mac_sdl2_include)" -- \
        "$GAME_FOLDER/src/native/DS9Layout/DS9Layout.cpp" "$GAME_FOLDER/src/native/DS9Native/DS9Native.cpp" "$pad/GamepadSDL.cpp"
      exit 0
    fi ;;
  *) echo "unknown PLATFORM $platform" >&2; exit 2 ;;
esac
core="$sys/Core.so"; mkdir -p "$out"
[[ "$platform" == windows-x86 ]] && core="$sys/Core.dll"
# the script text of 469e's own Core, Engine, Fire, IpDrv, UBrowser, UWindow (what is game-only is told from it), exported
# once from the patch's packages (REF_SCRIPTS to use another copy)
ref="${REF_SCRIPTS:-$repo/build/ut469e-shipped}"
if [[ ! -d "$ref/Engine/Classes" ]]; then
  mkdir -p "$ref"
  for p in Core Engine Fire IpDrv UBrowser UWindow; do python3 -I "$repo/tools/uepkg.py" export-scripts "$repo/third_party/oldunreal-469e/patch-linux-amd64/System/$p.u" "$ref" > /dev/null; done
fi
engine="$sys/Engine.so"
# the game's indexed natives that 469e does not declare: one stand-in each (DS9Native.cpp)
python3 - "$GAME_FOLDER/src/scripts/ds9-on-469e" "$ref" "$GAME_FOLDER/src/native/DS9Native/DS9Native.cpp" > "$out/DS9Natives.inc" <<'PYEOF'
import os, re, sys
src = sys.argv[3]; done = set()          # implemented for real in DS9Native.cpp and the headers next to it
for f in [src] + [os.path.join(os.path.dirname(src), x) for x in os.listdir(os.path.dirname(src)) if x.endswith('.h')]:
    done |= {int(x) for x in re.findall(r'^DS9_\w*IMPLEMENTED\((\d+)', open(f).read(), re.M)}
def natives(root):
    out = {}
    for pkg in ('Core', 'Engine', 'Fire'):
        d = os.path.join(root, pkg, 'Classes')
        for f in sorted(os.listdir(d)) if os.path.isdir(d) else []:
            t = re.sub(r'//[^\n]*|/\*.*?\*/', ' ', open(os.path.join(d, f), encoding='latin-1').read(), flags=re.S)
            for m in re.finditer(r'\b(?:native|intrinsic)\s*\(\s*(\d+)\s*\)[^;{]*?([A-Za-z_]\w*|[^\w\s(]+)\s*\(', t): out[int(m.group(1))] = f'{f[:-3]}.{m.group(2)}'
    return out
ours, ref = natives(sys.argv[1]), natives(sys.argv[2])
for i in sorted(set(ours) - set(ref) - done): print(f'DS9_NATIVE({i})   // {ours[i]}')
PYEOF
# the C3D record layouts for the reader in DS9Native.cpp, from the schema the Python decoder uses
python3 - "$GAME_FOLDER/tools/c3d_schema.json" > "$out/C3DSchema.inc" <<'PYEOF'
import json, sys
types = json.load(open(sys.argv[1]))['types']; names = list(types); idx = {n: i for i, n in enumerate(names)}
kind = {'scalar': 'C3DF_Scalar', 'string': 'C3DF_String', 'struct': 'C3DF_Struct', 'array': 'C3DF_Array', 'array?': 'C3DF_ArrayMaybe', 'tarray': 'C3DF_TArray'}
fields = []; rows = []
for n in names:
    first = len(fields)
    for f in types[n]:
        size = f[1] if f[0] == 'scalar' else 0
        typ = 0 if f[0] in ('scalar', 'string') else (idx[f[1]] if f[1] in idx else (-1 if f[1] in ('int', 'float', 'long', 'uint') else -2))
        fields.append(f'\t{{ {kind[f[0]]}, {size}, {typ} }},')
    rows.append(f'\t{{ "{n}", {first}, {len(fields) - first} }},')
print('static const FC3DField GC3DFields[] = {\n' + '\n'.join(fields) + '\n};')
print('static const FC3DType GC3DTypes[] = {\n' + '\n'.join(rows) + '\n};')
print('enum { ' + ', '.join(f'C3DT_{n} = {i}' for n, i in idx.items()) + ' };')
PYEOF
if [[ "$platform" == macos ]]; then
  :   # (built on the Mac below)
elif [[ "$platform" == windows-x86 ]]; then
  # DS9Layout.dll: the same sources for 32-bit Windows (DS9Platform.h: hooks, the MSVC ABI); loaded into the game by DS9.exe
  xw="${XWIN_DIR:-$repo/build/tools/xwin-splat}"; lld="$repo/build/tools/lld"; obj="$out/obj"; rm -rf "$obj"; mkdir -p "$obj"
  inc="$repo/build/sdk-win32"; python3 -I "$repo/tools/win32_sdk_headers.py" "$sdk" "$inc" >/dev/null
  pad="$repo/src/native/NabCompat"; [[ -d "$pad" ]] || pad="$GAME_FOLDER/src/native/NabCompat"
  cl=(clang-cl --target=i686-pc-windows-msvc /c /TP /std:c++14 -fms-compatibility-version=19.30 /O2 /Zc:wchar_t- /Zp4 /arch:SSE2 /GR- /EHsc /MT -w "${strip_paths_cl[@]}"
      -ffp-contract=off -fsigned-char /DWIN32 /D_WINDOWS /D_ALLOW_COMPILER_AND_STL_VERSION_MISMATCH /DUNICODE /D_UNICODE /DHAVE_PRAGMA_PACK=1 /DRELEASE /D_RELEASE /DNDEBUG /DMOD_BUILD=1
      /DWINDOWS_IGNORE_PACKING_MISMATCH=1 /D__XNAMATHVECTOR_INL__=1 /DThisPackage=DS9Layout /DNO_APP_MALLOC /D_ALLOW_KEYWORD_MACROS
      /imsvc "$xw/crt/include" /imsvc "$xw/sdk/include/ucrt" /imsvc "$xw/sdk/include/um" /imsvc "$xw/sdk/include/shared"
      /I"$inc/Core/Inc" /I"$inc/Engine/Inc" /I"$inc/Render/Inc" /I"$out" /I"$pad" /I"$repo/src/native/common")
  "${cl[@]}" "/Fo$obj/DS9Layout.obj" "$GAME_FOLDER/src/native/DS9Layout/DS9Layout.cpp"
  "${cl[@]}" "/Fo$obj/DS9Native.obj" "$GAME_FOLDER/src/native/DS9Native/DS9Native.cpp"
  "${cl[@]}" "/Fo$obj/GamepadWin.obj" "$pad/GamepadWin.cpp"
  "${cl[@]}" "/Fo$obj/zz_core_inline_statics.obj" "$repo/tools/winstubs/core_inline_statics.cpp"
  # DS9Layout.cpp reads private members (#define private public), which changes how MSVC decorates the private statics
  # it names: those resolve to the engine's own (private) decorations
  alt=()
  for v in '?PrivateStaticClass@UClass@@%sV1@A' '?PrivateStaticClass@UProperty@@%sVUClass@@A' '?GObjObjects@UObject@@%sV?$TArray@PAVUObject@@@@A'; do
    alt+=("/alternatename:__imp_$(printf "$v" 2)=__imp_$(printf "$v" 0)")
  done
  "$lld/lld-link" /dll /nologo /machine:x86 /LARGEADDRESSAWARE "/map:$obj/DS9Layout.map" "/out:$out/DS9Layout.dll" /libpath:"$xw/crt/lib/x86" /libpath:"$xw/sdk/lib/ucrt/x86" \
    /libpath:"$xw/sdk/lib/um/x86" "$obj"/*.obj "$sdk/Core/Lib/Core.lib" "$sdk/Engine/Lib/Engine.lib" "$sdk/Render/Lib/Render.lib" user32.lib kernel32.lib winmm.lib \
    dinput8.lib dxguid.lib ole32.lib "${alt[@]}"
  rm -f "$out/DS9Layout.lib" "$out/DS9Layout.exp"; echo "built $out/DS9Layout.dll"
else
cxx+=("${strip_paths[@]}")
printf '{ global: *; local: GPackage; };\n' > "$out/DS9Layout.map"       # GPackage must not replace the engine modules' own
flags=(-std=gnu++11 -fPIC -O2 -fsigned-char -fno-strict-aliasing -Wno-inline-new-delete -w -DMOD_BUILD=1 -DUNICODE=1 -D_UNICODE=1 -D_REENTRANT=1
  -DHAVE_PRAGMA_PACK=1 -DRELEASE -D_RELEASE -DNDEBUG -I"$sdk/Core/Inc" -I"$sdk/Engine/Inc" -I"$sdk/Render/Inc" -I"$out" -I"$repo/src/native/common" -pipe)
"${cxx[@]}" "${flags[@]}" -c "$GAME_FOLDER/src/native/DS9Layout/DS9Layout.cpp" -o "$out/DS9Layout.o"
# the gamepad backend is NAB RePumped's (SDL2 GameController; src/native/NabCompat), compiled from its place there
pad="$repo/src/native/NabCompat"; [[ -d "$pad" ]] || pad="$GAME_FOLDER/src/native/NabCompat"     # (the release repo's place)
"${cxx[@]}" -std=gnu++11 -fPIC -O2 -c "${sdlc[@]}" -I"$pad" "$pad/GamepadSDL.cpp" -o "$out/GamepadSDL.o"
"${cxx[@]}" "${flags[@]}" -I"$pad" -c "$GAME_FOLDER/src/native/DS9Native/DS9Native.cpp" -o "$out/DS9Native.o"
"${cxx[@]}" -shared "${link[@]}" "$out/DS9Layout.o" "$out/DS9Native.o" "$out/GamepadSDL.o" "${sdll[@]}" -o "$out/DS9Layout.so" -Wl,--no-undefined -Wl,--version-script="$out/DS9Layout.map" -Wl,-rpath,'$ORIGIN' "$core" "$engine" -ldl -lpthread   # rpath: found next to the engine's modules when installed there
fi
# game-only variables: declared in the merged class, absent from the same class as shipped with 469e
python3 - "$repo/tools" "$GAME_FOLDER/src/scripts/ds9-on-469e" "$ref" > "$out/layout-table.txt" <<'PYEOF'
import os, sys
sys.path.insert(0, sys.argv[1]); from var_order import var_list
merged, ref = sys.argv[2], sys.argv[3]
for pkg in ('Core', 'Engine', 'Fire'):
    md, rd = os.path.join(merged, pkg, 'Classes'), os.path.join(ref, pkg, 'Classes')
    rmap = {f.lower(): f for f in os.listdir(rd)} if os.path.isdir(rd) else {}
    for f in sorted(os.listdir(md)):
        if f.lower() not in rmap: continue
        def names(path):
            # var_list misses a variable declared with an inline struct (`var struct S { ... } Name[4];`): add those
            import re
            t = re.sub(r'//[^\n]*|/\*.*?\*/', ' ', open(path, encoding='latin-1').read(), flags=re.S)
            more = [re.findall(r'[A-Za-z_]\w*', part.split('[')[0])[-1].lower()
                    for m in re.finditer(r'\bvar\b[^;{]*\bstruct\s+\w+\s*\{[^}]*\}\s*([^;]*);', t) for part in m.group(1).split(',') if part.strip()]
            return list(var_list(path)) + [n for n in more if n not in var_list(path)]
        have = set(names(os.path.join(rd, rmap[f.lower()])))
        extra = [v for v in names(os.path.join(md, f)) if v not in have]
        if extra: print(f[:-3], *extra)
# script classes the game inserted above a class that the engine has too ("+Class": every variable is relocated)
import re
sup = {}
for pkg in ('Core', 'Engine', 'Fire'):
    md = os.path.join(merged, pkg, 'Classes')
    for f in os.listdir(md):
        m = re.search(r'^\s*class\s+(\w+)\s+(?:expands|extends)\s+(\w+)', re.sub(r'//[^\n]*|/\*.*?\*/', ' ', open(os.path.join(md, f), encoding='latin-1').read(), flags=re.S), re.M | re.I)
        if m: sup[m.group(1).lower()] = (m.group(1), m.group(2).lower())
inref = set()
for pkg in ('Core', 'Engine', 'Fire'):
    rd = os.path.join(ref, pkg, 'Classes')
    if os.path.isdir(rd): inref |= {f[:-3].lower() for f in os.listdir(rd)}
inserted = {}                                  # inserted class -> the engine classes directly below it
for c in sup:
    if c not in inref: continue
    a = sup[c][1]; below = sup[c][0]
    while a in sup and a not in inref: inserted.setdefault(sup[a][0], set()).add(below); below = None; a = sup[a][1]
for c in sorted(inserted): print('+' + c, *sorted(x for x in inserted[c] if x))
PYEOF
if [[ "$platform" == macos ]]; then
  # the executables of OldUnreal's 469e app (SHA-256 of its disk image checked) with the hooks patched in, and the table and
  # trampolines DS9Boot.dylib is built with
  dmg="$repo/third_party/oldunreal-469e/dl/OldUnreal-UTPatch469e-macOS.dmg"
  echo "b6b3a1f462e4b702df0eecf90d663ef1f847cc36aadca1ec6dd35278d091fa0d  $dmg" | sha256sum -c --quiet - 2>/dev/null \
    || { echo "$dmg: missing or not the pinned 469e image (scripts/fetch-deps.sh --macos)" >&2; exit 2; }
  rm -rf "$out/exe" "$out/MacHookTable.h" "$out/MacHookTramps.S"; mkdir -p "$out/exe"; MAC_FOLDER="DS9 The Fallen"
  for x in UnrealTournament UCC; do
    7z e -y -o"$out/exe" "$dmg" "OldUnreal-UTPatch-469e/UnrealTournament.app/Contents/MacOS/$x" > /dev/null
    # as linux-package.sh patches Engine.so and Fire.so: the class size checks, the original's float-to-int truncation;
    # and the settings folder (~/Library/Application Support/DS9 The Fallen), UnrealTournament loading modules (.dylib).
    # Before the hooks: their trampolines carry the first bytes of the functions as patched.
    python3 -I "$repo/tools/patch_engine.py" "$out/exe/$x" | tail -1
    python3 -I "$repo/tools/patch_size_asserts.py" "$out/exe/$x" | grep -v ' -> '
    python3 -I "$GAME_FOLDER/tools/patch_truncation.py" "$out/exe/$x" | head -1
    python3 -I "$repo/tools/macos/mac_mpg123_fix.py" "$out/exe/$x"                  # (469e's Intel slice: MP3 sounds)
    if [[ $x == UnrealTournament ]]; then python3 -I "$repo/tools/macos/mac_engine_patch.py" --user-folder "$MAC_FOLDER" "$out/exe/$x" | tail -1
    else python3 -I "$repo/tools/macos/mac_engine_patch.py" --folder-only --user-folder "$MAC_FOLDER" "$out/exe/$x" | tail -1
      # the Kit's script compiler: CTVE_Inventory between Inventory and Pickup (as Editor.so in the Linux Kit)
      python3 -I "$repo/tools/patch_ucc_superclass.py" "$out/exe/$x" | grep -c ': ' | sed 's/$/ compiler checks changed (UCC)/'; fi
    python3 -I "$repo/tools/macos/mac_hook_patch.py" "$out/exe/$x" --symbols "$GAME_FOLDER/src/native/DS9Native/mac-hooks.txt" \
      --table "$out/MacHookTable.h" --asm "$out/MacHookTramps.S" | grep -v ": to patch" || true
    rm -f "$out/exe/$x.orig"; (cd "$out/exe" && sha256sum "$x") > "$out/exe/$x.sha256"
  done
  echo "hooks: $(grep -c '^MAC_HOOK(' "$out/MacHookTable.h") in 2 executables x 2 architectures"
  MAC_SYNC="build/macos/ds9" exec "$repo/scripts/macos/remote.sh" scripts/build-layout.sh
fi
echo "built $out/DS9Layout.$([[ "$platform" == windows-x86 ]] && echo dll || echo so); table: $(wc -l < "$out/layout-table.txt") classes; stand-in natives: $(wc -l < "$out/DS9Natives.inc")"
