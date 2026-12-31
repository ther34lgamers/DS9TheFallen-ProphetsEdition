#!/bin/bash
# DS9 The Fallen (OldUnreal 469e) on macOS: the app's start script (Contents/Resources/launch.sh, run by the app's launcher
# stub tools/macos/launcher.c), packaged by scripts/package-macos.sh.
#
# The engine keeps the player's settings, saves and logs in ~/Library/Application Support/DS9 The Fallen (the app's
# executables are patched to that name), and reads the game's files there before its own folders. The first start makes the
# game's part there from the player's own DS9 The Fallen (the folder with system, maps, textures, sounds, int and mp3: the CD
# or GOG install, copied from a PC), as the Linux version does: the game's 19 script packages rebuilt for 469e with the app's
# UCC, the maps, textures and sounds converted, the materials, the text, the settings (Contents/Resources/Kit, the Linux
# Kit's scripts, run from a copy in that folder with the app's Python and ffmpeg). It is made again when the app or the
# install changed, or with --remake-data. The install is remembered from an earlier start, found beside the app (a folder
# named "DS9 The Fallen" or DS9TheFallen), or asked for. The log of the first start: DS9 The Fallen/System/DS9Data.log.
#
#   open "DS9 The Fallen.app" --args --choose-game-dir      forget the remembered install and ask again
#   open "DS9 The Fallen.app" --args --remake-data          make the game's part again
#   --prepare --game-dir=<folder>                            only make the game's part, without a window or a question, and stop (the setup
#                                                            step of RecompLauncher: "progress <0-1> <text>" lines)
# Every other argument goes to the engine (default: the ini's LocalMap, the title).
#
# Under RecompLauncher (RECOMPLAUNCHER_DATA) the game's part, settings, saves and logs are in <that folder>/game, as on Linux and
# Windows. The engine only knows ~/Library/Application Support/DS9 The Fallen, so it gets a HOME in <that folder>/home whose
# Application Support/DS9 The Fallen is a link to game (relative: the launcher may move the folder).
#
# The engine runs with Contents/MacOS/DS9Boot.dylib inserted: it makes the hooks patched into the executable live and loads
# DS9Layout.dylib, the game's own engine code (docs/MACOS.md). The executable cannot run without it.
contents="$(cd "$(dirname "$0")/.." && pwd)"
app="$(dirname "$contents")"; engine="$contents/MacOS/UnrealTournament"; res="$contents/Resources"
appdir="$(dirname "$(dirname "$contents")")"   # the folder the app is in (the setup app, scripts/macos/ou-setup.sh, names its own: --app-dir)
. "$contents/Resources/progress.sh"             # the first start's window (tools/macos/progress.sh)
data="$HOME/Library/Application Support/DS9 The Fallen"
rl="${RECOMPLAUNCHER_DATA:-}"
if [[ -n "$rl" ]]; then
  data="$rl/game"
  mkdir -p "$data" "$rl/home/Library/Application Support" && ln -sfn ../../../game "$rl/home/Library/Application Support/DS9 The Fallen" ||
    { echo "Cannot write to $rl."; exit 1; }
  export HOME="$rl/home"
fi
ini="$data/System/DS9.ini"; userini="$data/System/DS9User.ini"
stamp="$data/System/DS9MacData.txt"; remember="$data/System/DS9Install.txt"; log="$data/System/DS9Data.log"
TITLE="DS9 The Fallen"

say() {
  [[ -n "$rl" || $prepare == 1 ]] && { echo "${1:-}"; return 1; }
  [[ -n "${UEM_TEST_INSERT:-}" ]] && { echo "dialog: ${1:-}" >&2; return 1; }   # (tests: no dialogs on the screen)
  osascript - "$1" >/dev/null 2>&1 <<'EOF' || echo "$1" >&2
on run argv
  display dialog (item 1 of argv) buttons {"OK"} default button 1 with title "DS9 The Fallen" with icon caution
end run
EOF
}
notify() {
  [[ -n "${UEM_TEST_INSERT:-}" ]] && { echo "notification: $1" >&2; return 0; }
  osascript -e "display notification \"$1\" with title \"$TITLE\"" >/dev/null 2>&1
}
# ask_choose <text>: true when the player wants to choose a folder
ask_choose() {
  [[ -n "${UEM_TEST_INSERT:-}" ]] && { echo "dialog: ${1:-}" >&2; return 1; }
  osascript - "$1" >/dev/null 2>&1 <<'EOF'
on run argv
  display dialog (item 1 of argv) buttons {"Quit", "Choose Folder…"} default button 2 cancel button 1 with title "DS9 The Fallen"
end run
EOF
}
choose_folder() {
  [[ -n "${UEM_TEST_INSERT:-}" ]] && return 1
  osascript -e 'POSIX path of (choose folder with prompt "Choose your DS9 The Fallen folder (the one with system, maps, textures, sounds, int and mp3)")' 2>/dev/null
}
shopt -s nocasematch
# ci <dir> <name>: every entry of <dir> named <name> in any case
ci() {
  local e
  for e in "$1"/*; do [[ -e "$e" && "${e##*/}" == "$2" ]] && printf '%s\n' "$e"; done
}
# valid <dir>: a DS9 The Fallen install: system with Default.ini and DS9.u, maps, textures, sounds, int (as the Linux launcher)
valid() {
  local d="${1%/}" sys
  [[ -d "$d" && -n "$(ci "$d" maps)" && -n "$(ci "$d" textures)" && -n "$(ci "$d" sounds)" && -n "$(ci "$d" int)" ]] || return 1
  sys="$(ci "$d" system | head -1)"
  [[ -n "$sys" && -n "$(ci "$sys" default.ini)" && -n "$(ci "$sys" ds9.u)" ]]
}

choose=0; remake=0; prepare=0; given=""; args=()
for a in "$@"; do
  case "$a" in
    --choose-game-dir) choose=1 ;;
    --remake-data) remake=1 ;;
    --prepare) prepare=1 ;;
    --fetch-oldunreal) ;;                          # (the setup app's)
    --game-dir=*) given="${a#--game-dir=}" ;;
    --app-dir=*) appdir="${a#--app-dir=}" ;;
    -psn_*) ;;                                     # (old Finder's process serial number)
    *) args+=("$a") ;;
  esac
done
mkdir -p "$data/System" || { say "Cannot create $data."; exit 1; }

# ---- the player's install
gamedir=""
[[ $choose == 0 && -f "$remember" ]] && gamedir="$(head -1 "$remember")"
if [[ -n "$given" ]]; then
  gamedir="${given%/}"
  if [[ $prepare == 1 ]] && ! valid "$gamedir"; then echo "wrong-input game That folder is not an installed $TITLE (it needs system, maps, textures, sounds and int)."; exit 1; fi
fi
if [[ -n "$gamedir" ]] && ! valid "$gamedir"; then gamedir=""; fi
if [[ -z "$gamedir" && $choose == 0 ]]; then
  for b in "DS9 The Fallen" DS9TheFallen; do
    beside="$appdir/$b"
    valid "$beside" && { gamedir="$beside"; break; }
  done
fi

# ---- the game's part: made again when missing, made by another release, or from another install
version="$(sed -n 's/^version //p' "$res/DS9Mac.txt" 2>/dev/null)"
made="$(head -1 "$stamp" 2>/dev/null)"; made_version="${made%% *}"; made_from="${made#* }"   # ("<version> <install>")
need=0
[[ $remake == 1 || ! -f "$data/System/DS9.u" || -z "$made" || "$made_version" != "$version" ]] && need=1
[[ -n "$gamedir" && -n "$made" && "$made_from" != "$gamedir" ]] && need=1      # another install than the one it was made from
[[ -n "$rl" && ! -f "$data/System/DS9Data.txt" ]] && need=1
if [[ $prepare == 1 && $need == 0 ]]; then echo "progress 1 Already built"; exit 0; fi
if [[ $need == 1 && -n "$rl" && $prepare == 0 ]]; then say "$TITLE is not set up yet, or was updated: run its setup in RecompLauncher."; exit 1; fi
if [[ $need == 1 && $prepare == 1 ]]; then
  [[ -n "$gamedir" ]] || { echo "wrong-input game That folder is not an installed $TITLE (it needs system, maps, textures, sounds and int)."; exit 1; }
  rm -f "$stamp" "$data/System/DS9Data.txt"        # (a canceled run must never look finished)
fi
if [[ $need == 1 ]]; then
  if [[ -z "$gamedir" ]]; then
    ask_choose "This app needs your own DS9 The Fallen (it has no game files). Its files are converted for this engine once (a few minutes, about 750 MB).

Choose the folder it is in: the one with system, maps, textures, sounds, int and mp3 (the game installed on a PC, copied over).

Or put that folder beside this app, named \"DS9 The Fallen\"." || exit 1
    while :; do
      pick="$(choose_folder)" || exit 1
      pick="${pick%/}"
      valid "$pick" && { gamedir="$pick"; break; }
      ask_choose "That folder has no DS9 The Fallen (system with Default.ini and DS9.u, maps, textures, sounds, int). Choose another?" || exit 1
    done
  fi
  echo "$gamedir" > "$remember"
  prog 0 "Making the game's part from your install (once, a few minutes)"
  # the Kit writes beside itself (its build folder): a copy here, never into the signed app. The app's Python (-B for its
  # own files: see the Kit's scripts) and ffmpeg come first on PATH.
  rm -rf "$data/Kit"; cp -R "$res/Kit" "$data/Kit" || { say "Cannot copy the Kit to $data."; exit 1; }
  ( export PYTHONDONTWRITEBYTECODE=1 DS9_MAC_APP="$contents" DS9_GAME_DIR="$gamedir" PATH="$res/python/bin:$res/ffmpeg:/usr/bin:/bin:/usr/sbin:/sbin"
    cd "$data/Kit" && /bin/bash scripts/linux-package.sh --data --build "$data" ) > "$log" 2>&1 3>&- &
  # the Kit's steps (its "== " lines) and their share of the time: the script packages (two passes), packages and settings, text,
  # maps, textures/sounds/music, materials
  pid=$!; prog_follow "$log" $pid "Making the game's part" 25 25 5 2 15 18 10; wait $pid
  rc=$?
  rm -rf "$data/Kit"
  if [[ $rc -ne 0 || ! -f "$data/System/DS9.u" || ! -f "$data/System/DS9Data.txt" ]]; then
    say "Making the game's part did not finish (exit code $rc). The log: $log

$(grep -v '^== ' "$log" 2>/dev/null | tail -6)"; exit 1
  fi
  echo "$version $gamedir" > "$stamp"
  prog 98 "The game's part is ready"
fi
[[ -f "$ini" && -f "$userini" ]] || { say "The settings ($ini) are missing: start the app with --remake-data."; exit 1; }
[[ $prepare == 1 ]] && { echo "progress 1 Ready to play"; exit 0; }
[[ -n "${UEM_TEST_NO_START:-}" ]] && exit 0      # (tests: only the game's part, then windowed settings before the engine runs)

# a renderer this app does not have (RecompLauncher shows one list for every system): the default instead
if tr -d '\r' < "$ini" | grep -qiE '^(Game|Windowed)?RenderDevice=(VulkanDrv|SoftDrv)\.'; then
  sed -E 's/^((Game|Windowed)?RenderDevice)=(VulkanDrv|SoftDrv)\.[A-Za-z]*/\1=XOpenGLDrvEX.XOpenGLRenderDevice/' "$ini" > "$ini.new" && mv "$ini.new" "$ini"
fi

# ---- start (again after a renderer change: the game quits for it, as on Linux)
device() { tr -d '\r' < "$ini" 2>/dev/null | sed -n 's/^GameRenderDevice=//p' | head -1; }
localmap() { local m; m="$(tr -d '\r' < "$ini" 2>/dev/null | sed -n 's/^LocalMap=//p' | head -1)"; echo "${m:-title.dsm}"; }
export DS9_LAYOUT_TABLE="$res/Kit/build/native/ds9/layout-table.txt"
export DYLD_INSERT_LIBRARIES="$contents/MacOS/DS9Boot.dylib${UEM_TEST_INSERT:+:$UEM_TEST_INSERT}"   # (tests: /bin/bash drops DYLD_ variables)
# a map first: 469e takes the first word for the URL to open, and the settings' path is quoted (Application Support has a space)
[[ ${#args[@]} -eq 0 || "${args[0]}" == -* || "${args[0]}" == *=* ]] && args=("$(localmap)" "${args[@]}")
prog_done
while :; do
  before="$(device)"
  "$engine" "${args[@]}" "ini=\"$ini\"" "userini=\"$userini\""
  code=$?
  [[ $code -eq 0 && -n "$before" && "$(device)" != "$before" ]] || exit $code
  opts=(); for a in "${args[@]}"; do [[ "$a" == -* ]] && opts+=("$a"); done; args=("$(localmap)" "${opts[@]}")
done
