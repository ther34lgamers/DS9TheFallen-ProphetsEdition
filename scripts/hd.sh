#!/usr/bin/env bash
# The larger textures' game part: every level texture and mesh skin 4 (or 2) times larger, made from the player's own install
# (tools/gen_hd.py; docs/TEXTURE_DETAIL.md) into a System folder, and the materials' normal maps made again from them.
# Nothing of the game is ever distributed: this runs on the player's PC.
#
#   scripts/hd.sh <System folder> [install]       (install: default DS9_GAME_DIR or the Wine prefix copy)
#   -> NabHD_<texture package>.u and DS9HD.txt there (4x: about 720 MB; 2x: about 185 MB), NabNrm_*.u and DS9Materials.txt made again
#
#   DS9_HD_SIZE=4|2        which pack goes into the System folder (default 4; 2: a quarter of the size, for small GPUs and Android)
#   DS9_UPSCALER=<file>    the upscaler, realesrgan-ncnn-vulkan (Real-ESRGAN's own release, with its models folder beside it). Looked
#                          for there, then in <work>/tool, then on the PATH. It draws the detail: needs a GPU with Vulkan; on an
#                          integrated GPU the whole game takes one to two hours, on a desktop card much less.
#   DS9_HD_DOWNLOAD=1      no upscaler found: fetch Real-ESRGAN's Linux release (47 MB, from its GitHub page; checked against the
#                          known sha256) into <work>/tool. Never done without this.
#   Without an upscaler the non-neural packs are made (no download, no GPU, about a quarter of an hour): firmer edges, nothing redrawn.
#   DS9_HD_WORK=<folder>   the work folder (default <System folder>/../hd-work; several GB while it runs)
#   DS9_HD_KEEP=1          keep the work folder's large parts afterwards (else only what tells whether it is up to date)
#   FORCE=1                make again even when up to date. DS9_HD_ONLY=<part of names>: only those textures (a trial).
# Needs python3 with NumPy, SciPy and Pillow; without them it says so and does nothing (the game then plays with its own textures).
set -euo pipefail
GAME_FOLDER="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
sys="${1:?usage: hd.sh <System folder> [install]}"
game="${2:-${DS9_GAME_DIR:-$HOME/.local/share/wineprefixes/Games/drive_c/Program Files (x86)/DS9TheFallen}}"
size="${DS9_HD_SIZE:-4}"; [[ "$size" == 4 || "$size" == 2 ]] || { echo "hd: DS9_HD_SIZE is 4 or 2" >&2; exit 2; }
work="${DS9_HD_WORK:-$(cd "$sys/.." && pwd)/hd-work}"; gen="$GAME_FOLDER/tools/gen_hd.py"; t="$sys/DS9HD.txt"
if ! python3 -c 'import numpy, scipy.ndimage, PIL.Image' 2> /dev/null; then
  echo "hd: not made, python3 lacks NumPy, SciPy or Pillow (Debian/Ubuntu: python3-numpy python3-scipy python3-pil; Fedora: python3-numpy python3-scipy python3-pillow)"; exit 0
fi
tool="${DS9_UPSCALER:-}"; [[ -n "$tool" && -x "$tool" ]] || tool="$work/tool/realesrgan-ncnn-vulkan"
[[ -x "$tool" ]] || tool="$(command -v realesrgan-ncnn-vulkan 2> /dev/null || true)"
if [[ -z "$tool" || ! -x "$tool" ]] && [[ "${DS9_HD_DOWNLOAD:-0}" == 1 ]]; then
  mkdir -p "$work/tool"; z="$work/tool/realesrgan.zip"
  echo "hd: fetching the upscaler (47 MB)"
  curl -sL --max-time 600 -o "$z" https://github.com/xinntao/Real-ESRGAN/releases/download/v0.2.5.0/realesrgan-ncnn-vulkan-20220424-ubuntu.zip
  if [[ "$(sha256sum "$z" | cut -d' ' -f1)" == e5aa6eb131234b87c0c51f82b89390f5e3e642b7b70f2b9bbe95b6a285a40c96 ]]; then
    (cd "$work/tool" && unzip -o -q realesrgan.zip) && chmod +x "$work/tool/realesrgan-ncnn-vulkan" && tool="$work/tool/realesrgan-ncnn-vulkan"
  else echo "hd: the download is not the known file: not used" >&2; rm -f "$z"; tool=""; fi
fi
kind=recipe; [[ -n "$tool" && -x "$tool" && -d "$(dirname "$tool")/models" ]] || { kind=base; tool=""; }
# up to date: made by this generator and these lists, of this kind and size
stamp="$kind $size $(cat "$gen" "$GAME_FOLDER/tools/hd_post.py" "$GAME_FOLDER"/src/materials/ds9-hd-*.txt "$GAME_FOLDER/src/materials/ds9-materials.txt" 2> /dev/null | sha256sum | cut -c1-16)"
if [[ "${FORCE:-0}" != 1 && -z "${DS9_HD_ONLY:-}" && -f "$t" && "$(cat "$work/made" 2> /dev/null)" == "$stamp" ]] && ls "$sys"/NabHD_*.u > /dev/null 2>&1; then
  echo "hd: kept ($(grep -c "^[^#].*=" "$t") larger textures, $kind ${size}x)"; exit 0
fi
[[ "$kind" == recipe ]] && echo "hd: with the upscaler ($tool)" || echo "hd: no upscaler found (DS9_UPSCALER, or DS9_HD_DOWNLOAD=1 to fetch it): the non-neural textures"
mkdir -p "$work"
python3 -I "$gen" player --game "$game" --work "$work/work" --out "$work/out" --tool "$tool" ${DS9_HD_ONLY:+--only "$DS9_HD_ONLY"} \
  | grep -E "^(export|heavy|mosaic: [0-9]|finish: [0-9]+ textures|pack|player)" | sed 's#^#hd: #; s# -> .*##'
src="$work/out/$kind/hd$size"; [[ -f "$src/DS9HD.txt" ]] || { echo "hd: failed; the game plays with its own textures" >&2; exit 1; }
rm -f "$sys"/NabHD_*.u "$t"; cp -f "$src"/NabHD_*.u "$sys/"; cp -f "$src/DS9HD.txt" "$t"
echo "hd: $(grep -c "^[^#].*=" "$t") larger textures, $(du -sh --total "$sys"/NabHD_*.u | tail -1 | cut -f1) in $sys"
# the normal maps from the larger pictures (recipes only: the non-neural pictures add nothing a map would show)
if [[ "$kind" == recipe ]]; then DS9_HD_WORK_FOR_MATERIALS="$work/work" FORCE=1 "$GAME_FOLDER/scripts/materials.sh" "$sys" "$game" || echo "hd: materials: failed; the earlier ones stay" >&2; fi
[[ -n "${DS9_HD_ONLY:-}" ]] || echo "$stamp" > "$work/made"
if [[ "${DS9_HD_KEEP:-0}" != 1 ]]; then rm -rf "$work/work" "$work/out"; fi
