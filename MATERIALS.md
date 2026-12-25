# Materials

"Materials" here means relief (normal maps) and reflections, drawn by the renderers on level textures and, where the port supports it, on the skins of characters, weapons and pickups. Every normal map is computed from the original's textures, so it can't ship with a release: you make them on your own computer, for your own use. **Don't commit them and don't share them**; they're derived from other people's art.

## How it works

`tools/gen_materials.py` reads the textures and sorts each one into a kind of material (fabric, metal, stone, plastic, painted, graphic and so on) from its colours and structure; the lists of textures and their kinds are in `src/materials/`. It then writes a normal map per texture, compressed as DXT5 (which both the 227 and 469 renderers read), plus the reflection values, and packs them into script packages the engine loads. `tools/material_maps.py` holds the recipes per kind, `tools/bcn.py` does the compression.

It needs python3 with NumPy, SciPy and Pillow:

```
sudo apt install python3-numpy python3-scipy python3-pil
```

## Making them

You usually don't have to: the Linux zip and AppImage, the Windows zip and the Mac app make them at the first start, along with the rest of the converted game (on Linux only when python3 has NumPy, SciPy and Pillow; on the Mac with Apple silicon and macOS 14 or newer). To make or remake them by hand, from a clone of this repository:

```
scripts/materials.sh <System folder> "<your DS9 The Fallen folder>"
```

`<System folder>` is the port's `System` folder: the extracted zip's, or the one `scripts/windows-package.sh --data` or `scripts/android-data.sh` writes. It gets `NabNrm_<texture package>.u` (about 130 MB in all) and `DS9Materials.txt`. They're only remade when older than the generator or its list; `FORCE=1` remakes them anyway. `tools/gen_materials.py generate --game <install> --out <folder>` is the generator on its own.

## Installing them

* **Windows, Linux and macOS:** nothing to do; the first start puts them in place. `--remake-data` remakes them along with the rest.
* **Android:** `scripts/android-data.sh` includes them in the data folder it writes. Or copy `NabNrm_*.u` and `DS9Materials.txt` into that folder's `System`.

In the game, **Options > Video > Materials** switches them on and off. XOpenGL draws them; the other renderers don't.
