#!/usr/bin/env bash
# Compile this game's UnrealScript packages with OldUnreal's 469e UCC, fully sandboxed.
#
#   scripts/build-scripts.sh [source-root] [packages...]
#   defaults: source-root=src/scripts/ds9-on-469e  packages=Core Engine Fire IpDrv UWindow UBrowser
#
# Needs third_party/oldunreal-469e/patch-linux-amd64 (engine + ucc) and the game install (read only; DS9_GAME_DIR).
# macOS (the Mac app's Kit, DS9_MAC_APP=<the app's Contents>): the app's patched UCC (scripts/build-layout.sh
# PLATFORM=macos: size checks, compiler and hooks patched in) runs from a copy in the sandbox ($work/Contents/MacOS/UCC, the
# app's Frameworks linked, MacOS/System a link to $work/System, so its ../ paths are the sandbox's as on Linux) with the app's
# DS9Boot.dylib inserted (always: the hooks' slots are empty without it); the profile is $HOME/Library/Application
# Support/DS9 The Fallen instead of $HOME/.utpg. macOS's bash 3.2 and BSD tools: no timeout, sed -i or ${v,,} here.
# Everything is written to build/ucc469e-ds9/ (git-ignored, WORK_DIR to change); compiled packages end up in
# build/ucc469e-ds9/home/.utpg/System/. A package listed without sources here is loaded as a prebuilt dependency.
#
# Same traps as the NAB driver (scripts/build-scripts.sh): `ucc make` silently does nothing when the .u
# exists (outputs are deleted first); UCC writes into $HOME/.utpg (HOME is redirected); prompts are answered with `yes Y`.
# This game adds: assets that exist only inside its own compiled Engine.u are exported with tools/uepkg_assets.py and the
# sandbox copies of the #exec lines are pointed at them; fonts and C3D meshes cannot be re-imported (reported, see
# docs/BINARY_PACKAGE_TEST.md).
set -euo pipefail
HOME_REAL="$HOME"
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
src="${1:-$GAME_FOLDER/src/scripts/ds9-on-469e}"; shift || true
pkgs=("${@:-Core Engine Fire IpDrv UWindow UBrowser}")
read -r -a pkgs <<<"${pkgs[*]}"
patch="$repo/third_party/oldunreal-469e/patch-linux-amd64"
work="${WORK_DIR:-$repo/build/ucc469e-ds9}"
game="${DS9_GAME_DIR:-$HOME_REAL/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}"
mac="${DS9_MAC_APP:-}"
prof() { if [[ -n "$mac" ]]; then echo "$1/Library/Application Support/DS9 The Fallen"; else echo "$1/.utpg"; fi; }   # UCC's profile in a home
# limited <seconds> <command...>: the command, killed after that long (macOS has no timeout; perl or env would drop DYLD_ variables)
limited() { local s="$1" p w r; shift; exec 3<&0; "$@" <&3 & p=$!; ( sleep "$s"; kill -9 "$p" 2> /dev/null ) < /dev/null > /dev/null 2>&1 3<&- & w=$!; wait "$p" && r=0 || r=$?; pkill -P "$w" sleep 2> /dev/null; kill "$w" 2> /dev/null || true; return $r; }
if [[ -n "$mac" ]]; then
  [[ -x "$mac/MacOS/UCC" && -f "$mac/MacOS/DS9Boot.dylib" ]] || { echo "no UCC and DS9Boot.dylib in $mac/MacOS" >&2; exit 2; }
  bin="$work/Contents/MacOS"
  if [[ ! -x "$bin/UCC" ]]; then
    mkdir -p "$bin"; cp -R "$mac/MacOS/System" "$mac/MacOS/SystemLocalized" "$work/"
    cp "$mac/MacOS/UCC" "$bin/UCC"; ln -sfn "$mac/Frameworks" "$work/Contents/Frameworks"; ln -sfn ../../System "$bin/System"
  fi
else
[[ -f "$patch/System64/ucc-bin-amd64" ]] || { echo "missing $patch" >&2; exit 2; }
bin="$work/System64"
if [[ ! -d "$work/System64" ]]; then
  mkdir -p "$work"
  cp -rL "$patch/System" "$patch/System64" "$patch/SystemLocalized" "$work/"     # -L: in the Linux AppImage the Kit's files are links
  chmod +x "$work/System64/ucc-bin-amd64"
fi
fi
# Fire.so asserts that UTexture's script and C++ sizes agree; the merged Texture class is larger (the game's variables), so
# with the layout library loaded the check is patched out (tools/patch_size_asserts.py; the asset commandlet aborts without it).
# DS9_PREPATCHED=1: the 469e copy given is patched already (the Linux release's Kit, scripts/linux-package.sh: no objdump needed)
[[ -z "$mac" && "${DS9_LAYOUT:-0}" == 1 && "${DS9_PREPATCHED:-0}" != 1 ]] && python3 "$repo/tools/patch_size_asserts.py" "$work/System64/Fire.so" > /dev/null
# Sources per package: the merged tree when it has the package, else the game's own exported sources (src/scripts/original).
# DS9_PREBUILT="Pkg ..." takes the game's compiled package instead; DS9_KEEP="Pkg ..." keeps what an earlier run compiled
# (then only the other packages are built: `ucc make` without -all).
orig="$GAME_FOLDER/src/scripts/original"; over="$GAME_FOLDER/src/scripts/ds9-overrides"; keep=" ${DS9_KEEP:-} "; prebuilt=" ${DS9_PREBUILT:-} "
srcdir() { [[ "$prebuilt" == *" $1 "* ]] && return 1; if [[ -d "$src/$1/Classes" ]]; then echo "$src/$1/Classes"; elif [[ -d "$orig/$1/Classes" ]]; then echo "$orig/$1/Classes"; else return 1; fi; }
kept="$work/kept"; rm -rf "$kept"; mkdir -p "$kept"
for p in ${DS9_KEEP:-}; do [[ -f "$(prof "$work/home")/System/$p.u" ]] && cp "$(prof "$work/home")/System/$p.u" "$kept/$p.u" || { echo "DS9_KEEP: $p has not been built" >&2; exit 2; }; done
rm -rf "$work/home"; mkdir -p "$work/home"
shipped="$patch/System"; [[ -n "$mac" ]] && shipped="$mac/MacOS/System"
for p in "${pkgs[@]}"; do [[ -f "$shipped/$p.u" ]] && cp -f "$shipped/$p.u" "$work/System/$p.u" || true; done   # shipped copies: asset export needs them
for p in "${pkgs[@]}"; do
  [[ "$keep" == *" $p "* ]] && continue
  rm -rf "$work/$p"; mkdir -p "$work/$p"
  if d="$(srcdir "$p")"; then cp -rL "$d" "$work/$p/Classes";   # (-L: real files, edited below; links in the Linux AppImage)
    [[ "$d" == "$orig"/* ]] && echo "note: $p from the game's own sources"
    # files changed for 469e replace the game's own (src/scripts/ds9-overrides/<Pkg>/Classes; edits are marked DS9-on-469e)
    [[ "$d" == "$orig"/* && -d "$over/$p/Classes" ]] && cp -f "$over/$p/Classes/"*.uc "$work/$p/Classes/" 
  else mkdir -p "$work/$p/Classes"; echo "note: $p is loaded as a prebuilt dependency"; fi
done
if [[ -f "$work/Engine/Classes/Canvas.uc" ]]; then      # (not sed -i: BSD's takes another argument)
  sed -E 's/^(var) const (int +UglyFontScaling)/\1 \2/' "$work/Engine/Classes/Canvas.uc" > "$work/Canvas.uc.tmp" && mv -f "$work/Canvas.uc.tmp" "$work/Engine/Classes/Canvas.uc"
fi

# The exported script text has no defaultproperties (they are compiled class data): for packages built from the game's own
# sources the blocks are decoded from the game's packages and appended to the sandbox copies (tools/defaults_merge.py).
dpk=(); for p in "${pkgs[@]}"; do [[ "$keep" == *" $p "* ]] && continue; d="$(srcdir "$p")" || continue; [[ "$d" == "$orig"/* ]] && dpk+=("$p"); done
if [[ ${#dpk[@]} -gt 0 && "${DS9_NO_DEFAULTS:-0}" != 1 ]]; then
  NAB_SYS="$game/system" UT_SYS=/nonexistent U469_SYS=/nonexistent python3 -I "$repo/tools/defaults_merge.py" apply "$work" "${dpk[@]}" 2>&1 | grep -E "^TOTAL" | sed 's/^/class defaults from the game packages: /' || true
fi
# Names are case-insensitive in the engine and keep their first spelling, so UCC may look for CARD's import files under
# "card": on a case-sensitive file system the other spellings are links.
lower() { printf '%s' "$1" | tr '[:upper:]' '[:lower:]'; }; upper() { printf '%s' "$1" | tr '[:lower:]' '[:upper:]'; }   # (bash 3.2: no ${v,,})
for p in "${pkgs[@]}"; do l="$(lower "$p")"; for alt in "$l" "$(upper "$p")" "$(upper "${l:0:1}")${l:1}"; do [[ "$alt" != "$p" && ! -e "$work/$alt" ]] && ln -sfn "$p" "$work/$alt"; done; done
export HOME="$work/home"
# the game's texture packages hold FLIC textures 469e cannot load: converted copies (made once)
if [[ -d "$game/textures" && ( ! -f "$work/Textures/.converted" || "$GAME_FOLDER/tools/convert_pkg.py" -nt "$work/Textures/.converted" ) ]]; then   # again after a converter change
  rm -rf "$work/Textures"; mkdir -p "$work/Textures"
  for f in "$game"/textures/*.utx; do python3 -I "$GAME_FOLDER/tools/convert_pkg.py" "$f" "$work/Textures/$(basename "$f")" > /dev/null; done
  touch "$work/Textures/.converted"
fi
if [[ -n "$mac" ]]; then ( cd "$bin" && DYLD_INSERT_LIBRARIES="$mac/MacOS/DS9Boot.dylib" limited 20 ./UCC help >/dev/null 2>&1 || true )
else ( cd "$work/System64" && timeout -s KILL 20 ./ucc-bin-amd64 help >/dev/null 2>&1 || true ); fi      # creates the ini files
# the game's sound packages with their IMA ADPCM sounds as Ogg Vorbis (scripts/convert-sounds.sh): what the built packages load
snd="$repo/build/ds9/sounds"; DS9_GAME_DIR="$game" "$GAME_FOLDER/scripts/convert-sounds.sh" "$snd" | tail -1
# asset files the #exec import lines need: first from the shipped 469e packages ...
ucc_opts=(); [[ -n "$mac" ]] && ucc_opts=(--ucc Contents/MacOS/UCC --profile "Library/Application Support/DS9 The Fallen" --env "DYLD_INSERT_LIBRARIES=$mac/MacOS/DS9Boot.dylib")
python3 -I "$repo/tools/extract_assets.py" --tree "$work" ${ucc_opts[@]+"${ucc_opts[@]}"} --pkgs $(for p in "${pkgs[@]}"; do [[ $p == Engine || $p == UWindow || $p == UBrowser ]] && echo $p; done) \
  | grep -v '^UNRESOLVED' || true
# (UWindow's and UBrowser's bitmaps with their palettes as the game has them: the masked ones' transparent entry)
python3 -I "$GAME_FOLDER/tools/ui_bitmaps.py" "$work" "$(ls -d "$game"/[Ss]ystem | head -1)" $(for p in "${pkgs[@]}"; do [[ $p == UWindow || $p == UBrowser ]] && echo $p; done)
# ... then the ones only the game's own compiled Engine.u holds (textures and sounds; fonts and C3D meshes are reported)
# Packages built from the game's own sources that are not UI packages take their assets whole from an asset package the
# engine writes from the game's package (src/native/DS9Native: `ucc Engine.DS9Assets`; needs DS9_LAYOUT=1). It runs in its
# own profile ($work/ahome) holding the merged base as last built and stage-1 copies of the game's packages.
whole=" "; lay="$repo/build/native/ds9"
if [[ "${DS9_LAYOUT:-0}" == 1 && "${DS9_REIMPORT:-0}" != 1 ]]; then
  for p in "${pkgs[@]}"; do d="$(srcdir "$p")" || continue; [[ "$d" == "$orig"/* && "$p" != UWindow && "$p" != UBrowser && "$p" != UMenu ]] && whole+="$p "; done
fi
assets_of() {      # $1 package: writes $work/Assets/$1.u once per game package (cached by the game file's time stamp)
  local p="$1" gp; gp="$(find -L "$game/system" -maxdepth 1 -iname "$p.u" | head -1)"; [[ -n "$gp" ]] || return 1
  local ah; ah="$(prof "$work/ahome")"
  [[ -f "$work/Assets/$p.u" && "$work/Assets/$p.u" -nt "$gp" && "$work/Assets/$p.u" -nt "$GAME_FOLDER/tools/ds9_sounds.py" && "$work/Assets/$p.u" -nt "$lay/DS9Layout.so" && "$work/Assets/$p.u" -nt "$ah/.ready" ]] && return 0
  mkdir -p "$ah/System" "$work/Assets"
  if [[ ! -f "$ah/.ready" || "$GAME_FOLDER/tools/convert_pkg.py" -nt "$ah/.ready" || "$GAME_FOLDER/tools/ds9_sounds.py" -nt "$ah/.ready" ]]; then      # again after a converter change
    for q in Shared PLYR EXPLO DS9 LOCKNKEY ARD BAJ CARD FED JER SR3 PAWNAI; do
      gq="$(find -L "$game/system" -maxdepth 1 -iname "$q.u" | head -1)"; [[ -n "$gq" ]] && python3 -I "$GAME_FOLDER/tools/convert_pkg.py" "$gq" "$ah/System/$q.u" > /dev/null
    done
    ln -sfn "$work/Textures" "$ah/Textures"; [[ -d "$snd" ]] && ln -sfn "$snd" "$ah/Sounds"; touch "$ah/.ready"
  fi
  for q in Core Engine Fire IpDrv UWindow UBrowser UMenu; do
    src_u="$kept/$q.u"; [[ -f "$src_u" ]] || src_u="$work/base-built/$q.u"; [[ -f "$src_u" ]] && cp -f "$src_u" "$ah/System/$q.u"
  done
  [[ -f "$ah/System/Engine.u" ]] || { echo "asset packages need the merged base built first (run once with Core Engine Fire IpDrv UWindow UBrowser UMenu, or DS9_REIMPORT=1)" >&2; return 1; }
  if [[ -n "$mac" ]]; then
    ( cd "$bin" && HOME="$work/ahome" DYLD_INSERT_LIBRARIES="$mac/MacOS/DS9Boot.dylib" DS9_LAYOUT_TABLE="$lay/layout-table.txt" limited 600 ./UCC Engine.DS9Assets "$p" "../Assets/$p.u" > "$work/Assets/$p.log" 2>&1 ) || true
  else
  ( cd "$work/System64" && HOME="$work/ahome" timeout -s KILL 600 env LD_PRELOAD="$lay/DS9Layout.so" DS9_LAYOUT_TABLE="$lay/layout-table.txt" ./ucc-bin-amd64 Engine.DS9Assets "$p" "../Assets/$p.u" > "$work/Assets/$p.log" 2>&1 ) || true
  fi
  [[ -f "$ah/Assets/$p.u" ]] && mv -f "$ah/Assets/$p.u" "$work/Assets/$p.u"
  grep -h "^DS9Assets " "$work/Assets/$p.log" | cut -c1-200
  [[ -f "$work/Assets/$p.u" ]]
}
for ap in "${pkgs[@]}"; do
  [[ "$keep" == *" $ap "* ]] && continue
  gpk="$(find -L "$game/system" -maxdepth 1 -iname "$ap.u" | head -1)"
  srcdir "$ap" > /dev/null && [[ -n "$gpk" ]] || continue
  [[ "$ap" == Core || "$ap" == Fire || "$ap" == IpDrv ]] && continue
  if [[ "$whole" == *" $ap "* ]] && assets_of "$ap"; then
    echo "$ap: $(python3 -I "$GAME_FOLDER/tools/exec_assets.py" "$work/$ap" "$gpk" --sounds "$snd" --textures "$work/Textures" --assets "..\\Assets\\$ap.u" | tail -1)"; continue
  fi
  echo "$ap: $(python3 -I "$repo/tools/uepkg_assets.py" export "$gpk" "$work/$ap/DS9Assets" | tail -1)"
  python3 -I "$GAME_FOLDER/tools/exec_assets.py" "$work/$ap" "$gpk" --sounds "$snd" --textures "$work/Textures"
done
# the game's sound packages (converted) and texture packages so Sound'Pkg.Group.Name' references resolve
for d in "$work" "$(prof "$HOME")"; do
  [[ -d "$snd" ]] && ln -sfn "$snd" "$d/Sounds"; [[ "$d" != "$work" ]] && ln -sfn "$work/Textures" "$d/Textures"
done
for p in "${pkgs[@]}"; do rm -f "$work/System/$p.u"; done   # only after the export above needed them
for f in "$kept"/*.u; do [[ -f "$f" ]] && cp "$f" "$work/System/"; done
ini="$(prof "$HOME")/System/UnrealTournament.ini"
python3 - "$ini" "${pkgs[@]}" <<'PYEOF'
import sys
p, keep = sys.argv[1], sys.argv[2:]
t = open(p, encoding="latin-1").read(); out = []; done = False
for l in t.split("\n"):
    if l.startswith("EditPackages="):
        if not done: out += [f"EditPackages={k}" for k in keep]; done = True
        continue
    out.append(l)
open(p, "w", encoding="latin-1", newline="").write("\n".join(out))
PYEOF
rm -f "$(prof "$HOME")/System/"*.u
for f in "$kept"/*.u; do [[ -f "$f" ]] && cp "$f" "$(prof "$HOME")/System/"; done
[[ "$keep" == *" Engine "* && -f "$work/base-built/EngineFli.u" ]] && cp -f "$work/base-built/EngineFli.u" "$(prof "$HOME")/System/"
# the game's compiled packages as prebuilt dependencies (COPIES with the header version set to 68, never links)
for p in "${pkgs[@]}"; do
  srcdir "$p" > /dev/null && continue
  f=$(find -L "$game/system" -maxdepth 1 -iname "$p.u" | head -1); [[ -n "$f" ]] || continue
  for d in "$(prof "$HOME")/System" "$work/System"; do cp "$f" "$d/$p.u"; printf '\x44\x00' | dd of="$d/$p.u" bs=1 seek=4 conv=notrunc 2> /dev/null; done
done
cd "$bin"
# DS9_LAYOUT=1: run UCC with the layout experiment preloaded (scripts/build-layout.sh, docs/GATE3_DESIGN.md E1)
pre=(); lay="$repo/build/native/ds9"
[[ "${DS9_LAYOUT:-0}" == 1 ]] && pre=(env LD_PRELOAD="$lay/DS9Layout.so" DS9_LAYOUT_TABLE="$lay/layout-table.txt" ${DS9_LAYOUT_LOG:+DS9_LAYOUT_LOG=$DS9_LAYOUT_LOG})
# the game puts a script class above a class that is native in 469e (CTVE_Inventory above Pickup): the compiler has to allow it
[[ -z "$mac" && "${DS9_LAYOUT:-0}" == 1 && "${DS9_PREPATCHED:-0}" != 1 ]] && python3 "$repo/tools/patch_ucc_superclass.py" "$work/System64/Editor.so" > /dev/null
ulimit -c 0
all=-all; [[ -n "${DS9_KEEP:-}" ]] && all=""
if [[ -n "$mac" ]]; then
  yes Y | DYLD_INSERT_LIBRARIES="$mac/MacOS/DS9Boot.dylib" DS9_LAYOUT_TABLE="$lay/layout-table.txt" limited 900 ./UCC make $all > "$work/make.log" 2>&1 || true
else
yes Y | timeout -s KILL 900 "${pre[@]}" ./ucc-bin-amd64 make $all > "$work/make.log" 2>&1 || true
fi
# Engine's fonts come through `#exec Font Import` of exported font pages, which leaves their character tables empty: the
# game's tables are written into the compiled package (tools/fix_fonts.py)
# (UWindow's OptionsFont, the options window's text, the same)
for q in UWindow UBrowser UMenu; do
  [[ "$keep" != *" $q "* && -f "$(prof "$HOME")/System/$q.u" && " ${pkgs[*]} " == *" $q "* ]] || continue
  gq="$(find -L "$game/system" -maxdepth 1 -iname "$q.u" | head -1)"; [[ -n "$gq" ]] && python3 -I "$GAME_FOLDER/tools/fix_fonts.py" "$(prof "$HOME")/System/$q.u" "$gq" | sed "s/^/$q /"
done
if [[ "$keep" != *" Engine "* && -f "$(prof "$HOME")/System/Engine.u" && " ${pkgs[*]} " == *" Engine "* ]]; then
  ge="$(find -L "$game/system" -maxdepth 1 -iname Engine.u | head -1)"; [[ -n "$ge" ]] && python3 -I "$GAME_FOLDER/tools/fix_fonts.py" "$(prof "$HOME")/System/Engine.u" "$ge" | sed "s/^/Engine /"
  # Engine's FLIC textures (the bubbles): class FliTexture, their FLIC data in EngineFli.u (tools/engine_flics.py)
  [[ -n "$ge" ]] && python3 -I "$GAME_FOLDER/tools/engine_flics.py" "$(prof "$HOME")/System/Engine.u" "$ge" "$(prof "$HOME")/System/EngineFli.u"
fi
mkdir -p "$work/base-built"; for q in Core Engine EngineFli Fire IpDrv UWindow UBrowser UMenu; do [[ -f "$(prof "$HOME")/System/$q.u" ]] && cp -f "$(prof "$HOME")/System/$q.u" "$work/base-built/$q.u"; done
echo "parsed: $(grep -c '^Parsing' "$work/make.log")  compiled: $(grep -c '^Compiling' "$work/make.log")"
grep -E ' Error|Critical|Success' "$work/make.log" | cut -c1-240 || true
echo "warnings: $(grep -c ' Warning, ' "$work/make.log")  (log: ${work#$repo/}/make.log)"
