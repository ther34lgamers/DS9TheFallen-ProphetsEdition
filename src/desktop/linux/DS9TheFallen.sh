#!/usr/bin/env bash
# DS9 The Fallen on OldUnreal 469e: the launcher of the Linux release (scripts/linux-package.sh; zip and AppImage).
# Double-click "DS9 The Fallen.desktop" (or this script), or run it from a terminal:
#   ./DS9TheFallen.sh [map or URL] [engine options]       no map = the game's own start (the title)
#   ./DS9TheFallen.sh --game-dir=DIR                      your DS9 The Fallen install (remembered); else asked for on the first start
#   ./DS9TheFallen.sh --remake-data                       make the game's part again (after changing the install, or to repair it)
#   ./DS9TheFallen.sh --prepare                           only make the game's part, without a window or a question, and stop (the setup
#                                                         step of RecompLauncher, through AppRun: "progress <0-1> <text>" lines)
#
# The release holds no game content. On the first start (and after an update to another version) this script makes the game's
# part in this folder from your own install, with the Kit that comes with it (Kit/scripts/linux-package.sh --data --build:
# the 19 script packages rebuilt for 469e, the maps, textures and sounds converted; about 5 minutes on a fast PC, about 750 MB).
# That needs python3, and ffmpeg with libvorbis. Then it starts 469e with the game's engine code (System64/DS9Layout.so) preloaded.
# The install it uses: --game-dir; DS9_GAME_DIR (the AppImage sets it: the folder the AppImage is in, or the one chosen there);
# the one remembered in System/DS9Install.txt; this folder's parent when that is an install; else it asks.
set -uo pipefail
root="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"
NL=$'\n'; log="$root/System64/DS9Launcher.log"; title="DS9 The Fallen"

prepare=0                                                # --prepare
interactive() { [[ $prepare == 0 && -t 0 && -t 2 ]]; }
say() {   # a message the player sees whether the game was started from a terminal or by double-clicking
  echo "$1" >&2
  [[ $prepare == 1 ]] && return 0
  interactive && return 0
  if command -v zenity >/dev/null 2>&1; then zenity --error --title="$title" --no-wrap --text="$1" 2>/dev/null
  elif command -v kdialog >/dev/null 2>&1; then kdialog --title "$title" --error "$1" 2>/dev/null
  elif command -v xmessage >/dev/null 2>&1; then xmessage -center "$1" 2>/dev/null
  elif command -v notify-send >/dev/null 2>&1; then notify-send "$title" "$1"
  fi
}
ask_yes() {
  [[ $prepare == 1 ]] && return 1
  if interactive; then local a; read -r -p "$1 [Y/n] " a; [[ -z "$a" || "$a" == [yY]* ]]; return; fi
  if command -v zenity >/dev/null 2>&1; then zenity --question --title="$title" --no-wrap --text="$1" 2>/dev/null
  elif command -v kdialog >/dev/null 2>&1; then kdialog --title "$title" --yesno "$1" 2>/dev/null
  else return 1; fi
}
pick_folder() {
  if interactive; then local d; read -r -e -p "Your DS9 The Fallen folder (the one with system, maps, textures, sounds): " d || return 1
    [[ -n "$d" ]] || return 1; printf '%s\n' "${d/#\~/$HOME}"
  elif command -v zenity >/dev/null 2>&1; then zenity --file-selection --directory --title="Choose your DS9 The Fallen folder (system, maps, textures, sounds)" 2>/dev/null
  elif command -v kdialog >/dev/null 2>&1; then kdialog --title "Choose your DS9 The Fallen folder (system, maps, textures, sounds)" --getexistingdirectory "$HOME" 2>/dev/null
  else return 1; fi
}
is_install() { [[ -f "$1/system/Default.ini" && -f "$1/int/Classes.int" && -d "$1/maps" && -d "$1/textures" && -d "$1/sounds" ]]; }

# ------------------------------------------------------------------ arguments for this script
given=""; remake=0; args=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --game-dir=*) given="${1#*=}" ;; --game-dir) given="${2:-}"; shift ;;
    --remake-data) remake=1 ;;
    --prepare) prepare=1 ;;
    *) args+=("$1") ;;
  esac; shift
done

# ------------------------------------------------------------------ this computer
if [[ "$(uname -m)" != x86_64 || ! -x "$root/System64/ut-bin-amd64" ]]; then
  say "This package runs on 64-bit x86 Linux (x86-64) only; this computer is $(uname -m)."; exit 1
fi
missing=""
ldc="$(command -v ldconfig || ls /sbin/ldconfig /usr/sbin/ldconfig 2>/dev/null | head -1)"
if [[ -n "$ldc" ]]; then libs="$("$ldc" -p 2>/dev/null)"; for l in libSDL2-2.0.so.0 libopenal.so.1; do [[ "$libs" == *"$l"* ]] || missing+=" $l"; done; fi
if [[ -n "$missing" ]]; then
  say "Missing system libraries:$missing

Install SDL2 and OpenAL with your package manager, for example:
  Debian/Ubuntu: sudo apt install libsdl2-2.0-0 libopenal1
  Fedora:        sudo dnf install SDL2 openal-soft
  Arch:          sudo pacman -S sdl2 openal"; exit 1
fi

# ------------------------------------------------------------------ the game's part: made by this version, from which install
version="$(sed -n 's/^version //p' "$root/DS9Linux.txt" 2>/dev/null)"
made="$(sed -n 's/^version //p' "$root/System/DS9Data.txt" 2>/dev/null)"
made_from="$(sed -n 's/^install //p' "$root/System/DS9Data.txt" 2>/dev/null)"
remembered="$(head -1 "$root/System/DS9Install.txt" 2>/dev/null)"
game=""
for c in "$given" "${DS9_GAME_DIR:-}" "$remembered" "$(dirname "$root")"; do
  [[ -n "$c" ]] || continue
  c="$(cd "$c" 2>/dev/null && pwd)" || continue
  if is_install "$c"; then game="$c"; break; fi
  [[ "$c" == "$given" ]] && { say "No DS9 The Fallen install in $given (it needs system, maps, textures, sounds, int)."; exit 1; }
done
need=0; [[ $remake == 1 || -z "$made" || "$made" != "$version" ]] && need=1
[[ -n "$game" && -n "$made_from" && "$game" != "$made_from" ]] && need=1      # another install than the one it was made from
if [[ $need == 1 ]]; then
  [[ -f "$root/Kit/scripts/linux-package.sh" ]] || { say "The game's part is missing or from another version, and this folder has no Kit to make it."; exit 1; }
  if [[ $prepare == 1 && -z "$game" ]]; then echo "wrong-input game That folder is not an installed $title (it needs system, maps, textures, sounds and int)."; exit 1; fi
  while [[ -z "$game" ]]; do
    interactive || command -v zenity >/dev/null 2>&1 || command -v kdialog >/dev/null 2>&1 || {
      say "Start this once from a terminal (or with --game-dir=<your DS9 The Fallen folder>): it needs your install to make the game's part."; exit 1; }
    ask_yes "$title needs your own copy of the game: its files are converted for this engine once (about 5 minutes on a fast PC, about 750 MB).${NL}${NL}Choose your DS9 The Fallen folder (the one with system, maps, textures and sounds; for example the one in your Wine prefix's Program Files)?" || exit 1
    d="$(pick_folder)" || exit 1; d="$(cd "$d" 2>/dev/null && pwd)" || d=""
    if [[ -n "$d" ]] && is_install "$d"; then game="$d"
    else ask_yes "That folder is not a DS9 The Fallen install (it needs system, maps, textures, sounds and int).${NL}Choose another?" || exit 1; fi
  done
  printf '%s\n' "$game" > "$root/System/DS9Install.txt"
  # what making it needs on this PC
  miss=""; command -v python3 >/dev/null 2>&1 || miss+="${NL}  python3"
  if ! command -v ffmpeg >/dev/null 2>&1; then miss+="${NL}  ffmpeg (with libvorbis)"
  elif ! ffmpeg -hide_banner -encoders 2>/dev/null | grep -q libvorbis; then miss+="${NL}  ffmpeg with libvorbis (this ffmpeg has no Vorbis encoder)"; fi
  if [[ -n "$miss" ]]; then
    say "Making the game's part needs:$miss

Debian/Ubuntu: sudo apt install python3 python3-numpy python3-scipy python3-pil ffmpeg
Fedora:        sudo dnf install python3 python3-numpy python3-scipy python3-pillow ffmpeg (RPM Fusion)
Arch:          sudo pacman -S python python-numpy python-scipy python-pillow ffmpeg
(numpy is optional: without it the sounds convert more slowly.)"; exit 1
  fi
  mlog="$root/System/DS9Data.log"
  : > "$mlog"; echo "Making the game's part from $game (about 5 minutes on a fast PC; the log is $mlog) ..." >&2
  run_make() { DS9_GAME_DIR="$game" DS9_VERSION="$version" "$root/Kit/scripts/linux-package.sh" --data --build "$root" > "$mlog" 2>&1; }
  if [[ $prepare == 1 ]]; then
    # a run that was canceled leaves the Kit's work folders and must never look finished: those go first, and so does the stamp
    rm -rf "$root/Kit/build/ucc469e-ds9" "$root/Kit/build/ds9"; rm -f "$root/System/DS9Data.txt"
    # each "== " line of the log is a step; the numbers are where it starts, as measured for the Mac app (desktop/macos/launch.sh)
    run_make & pid=$!; at=(25 44 63 67 68 79 93); n=0; shown=0
    while :; do
      alive=1; kill -0 $pid 2>/dev/null || alive=0
      mapfile -t steps < <(grep '^== ' "$mlog" 2>/dev/null)
      while [[ $shown -lt ${#steps[@]} ]]; do
        n=$shown; [[ $n -lt ${#at[@]} ]] || n=$((${#at[@]} - 1))
        echo "progress 0.${at[$n]} ${steps[$shown]#== }"; shown=$((shown + 1))
      done
      [[ $alive == 1 ]] || break
      sleep 1
    done
    wait $pid; rc=$?
  elif interactive; then
    run_make & pid=$!; tail -F --pid=$pid -n +1 "$mlog" 2>/dev/null | grep --line-buffered '^== ' | sed -u 's/^== /  /' >&2 & wait $pid; rc=$?
  elif command -v zenity >/dev/null 2>&1; then
    # the progress window shows the current step; closing it does not stop the work
    run_make & pid=$!
    ( while kill -0 $pid 2>/dev/null; do s="$(grep '^== ' "$mlog" 2>/dev/null | tail -1 | sed 's/^== //')"; echo "# Making the game's part from your install: ${s:-starting} ..."; sleep 2; done; echo 100 ) |
      zenity --progress --pulsate --auto-close --no-cancel --title="$title" --width=520 --text="Making the game's part from your install ..." 2>/dev/null
    wait $pid; rc=$?
  else
    command -v notify-send >/dev/null 2>&1 && notify-send "$title" "Making the game's part from your install (about 5 minutes on a fast PC) ..."
    run_make; rc=$?
  fi
  if [[ $rc -ne 0 || ! -f "$root/System/DS9Data.txt" ]] || [[ "$(sed -n 's/^version //p' "$root/System/DS9Data.txt")" != "$version" ]]; then
    say "Making the game's part did not finish (exit code $rc).${NL}The log is $mlog:${NL}${NL}$(grep -v '^== ' "$mlog" 2>/dev/null | tail -6)"; exit 1
  fi
fi

if [[ $prepare == 1 ]]; then echo "progress 1 Ready to play"; exit 0; fi

# ------------------------------------------------------------------ run
# the game's icon: on the window (the library loads the BMP), and on the zip's .desktop file, which can only name it by its full path
# (not in the AppImage, whose .desktop file is a link into the image: the AppImage carries the icon itself)
[[ -f "$root/DS9TheFallen.bmp" ]] && export DS9_WINDOW_ICON="$root/DS9TheFallen.bmp"
d="$root/DS9 The Fallen.desktop"
if [[ -f "$root/DS9TheFallen.png" && -f "$d" && ! -L "$d" && -w "$d" ]] && ! grep -qxF "Icon=$root/DS9TheFallen.png" "$d"; then
  sed -i "s|^Icon=.*|Icon=$root/DS9TheFallen.png|" "$d" 2>/dev/null
fi
cd "$root/System64" || exit 1
export DS9_LAYOUT_TABLE="$root/System/DS9Layout.txt"
LD_PRELOAD="$root/System64/DS9Layout.so${LD_PRELOAD:+:$LD_PRELOAD}" ./ut-bin-amd64 "${args[@]}" ini=../System/DS9.ini userini=../System/DS9User.ini -nohomedir > "$log" 2>&1
code=$?
if [[ $code -ne 0 && $code -lt 128 ]]; then
  say "The game stopped with an error (exit code $code).${NL}The logs are $root/System64/UnrealTournament.log and DS9Launcher.log."
fi
exit $code
