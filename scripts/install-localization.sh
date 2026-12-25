#!/usr/bin/env bash
# Installs The Fallen's localized text where 469e reads it (menus, HUD labels, objectives, item names, map titles).
#
#   scripts/install-localization.sh <game dir> <SystemLocalized/int dir of the 469e runtime>
#
# The original keeps its class text in <game>\int\Classes.int and a map's in <game>\int\<Map>.int, plus a few files in
# <game>\system\*.int; 469e reads [Class] from <Package>.int in SystemLocalized\int. Without this every HUD string is empty.
# 1. the game's system\*.int: packages 469e lacks are copied, its own (Core, Engine, UMenu, ...) gain the game's sections
#    and keys (469e's text kept) - tools/merge_int.py;
# 2. int\Classes.int split by the package that holds each class, and the map files copied (tools/split_int.py), merged the
#    same way. Idempotent: run it again after an update.
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
repo="$GAME_FOLDER"; [[ "$(basename "$(dirname "$GAME_FOLDER")")" == games && -f "$GAME_FOLDER/../../tools/uepkg.py" ]] && repo="$(cd "$GAME_FOLDER/../.." && pwd)"
game="${1:?usage: $0 <game dir> <SystemLocalized/int dir>}"; dst="${2:?usage: $0 <game dir> <SystemLocalized/int dir>}"
[[ -f "$game/int/Classes.int" ]] || { echo "no int/Classes.int in $game (not a DS9 The Fallen install?)" >&2; exit 2; }
mkdir -p "$dst"
python3 -I "$repo/tools/merge_int.py" "$game/system" "$dst" | sed 's/^/localization: /'
split="$(mktemp -d)"; trap 'rm -rf "$split"' EXIT
python3 -I "$GAME_FOLDER/tools/split_int.py" "$game" "$GAME_FOLDER/src/scripts" "$split" | sed 's/^/localization: /'
python3 -I "$repo/tools/merge_int.py" "$split" "$dst" | sed 's/^/localization: /'
# the game's name where the engine shows it: the window title (Windows: WinDrv reads DS9.int's [General] for DS9.exe; Linux: the
# library sets it from Product, src/native/DS9Native/DS9Window.h). The original's text is "Deep Space Nine The Fallen".
python3 -I - "$dst/DS9.int" <<'PY2'
import re, sys
p = sys.argv[1]
try: raw = open(p, "rb").read()
except FileNotFoundError: sys.exit(0)
nl = b"\r\n" if b"\r\n" in raw else b"\n"; t = raw.decode("latin-1").replace("\r\n", "\n")
want = {"Start": "DS9: The Fallen (Starting)", "Exit": "DS9: The Fallen (Exiting)", "Run": "DS9: The Fallen", "Product": "DS9: The Fallen"}
m = re.search(r"(?mi)^\[General\]\n((?:(?!\[).*\n?)*)", t)
if m:
    body = m.group(1)
    for k, v in want.items():
        body, n = re.subn(rf"(?mi)^{k}=.*$", f'{k}="{v}"', body)
        if not n: body = f'{k}="{v}"\n' + body
    t = t[:m.start(1)] + body + t[m.end(1):]
else:
    t = "[General]\n" + "".join(f'{k}="{v}"\n' for k, v in want.items()) + t
open(p, "wb").write(t.replace("\n", nl.decode()).encode("latin-1"))
PY2
# the GPU renderer's caption (the video options show it; 469e has text for its own drivers only)
if [[ -f "$repo/src/native/NabGpuDrv/NabGpuDrv.int" ]]; then cp -f "$repo/src/native/NabGpuDrv/NabGpuDrv.int" "$dst/"; fi
