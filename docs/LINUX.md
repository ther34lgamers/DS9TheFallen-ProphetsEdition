# The Fallen on Linux: the release zip and AppImage

The Linux release (x86-64) runs the game on OldUnreal's 64-bit Linux 469e engine with the library preloaded, as the development runtime does (`scripts/game-test.sh`). Unlike the Windows zip, it carries the means to make the game's part on the player's own PC: a Linux player needs no repository, only the game installed (for example under Wine), python3 and ffmpeg with libvorbis.

## Making it

```
scripts/fetch-deps.sh --skip-windows --skip-227k        # 469e for Linux, lld, the release sysroots, the AppImage runtimes
scripts/linux-release.sh <tag>          # -> build/release/DS9TheFallen-<tag>-linux-amd64.zip and .AppImage
```

`linux-release.sh` builds the library against the release sysroot (`SYSROOT=build/sysroot-release-linux-amd64 OUT_DIR=build/native/ds9-release scripts/build-layout.sh`: clang + lld, libstdc++/libgcc linked in, so it needs no newer glibc than 469e's engine, 2.14), stages `scripts/linux-package.sh --engine-only`, checks it (glibc, no libstdc++, the class table the development build's, no game file: every package in it is one of 469e's) and zips it; `scripts/make-appimage.sh` wraps the zip (`packaging/appimage/ds9.conf`). About 30 MB each.

For a development folder with the game's part made from this repository's build: `scripts/linux-package.sh [out dir]` (default `build/ds9/linux/DS9TheFallen`), then `./DS9TheFallen.sh` there.

## What is in it

`DS9TheFallen/` (the zip's top; the AppImage's `game` folder):

* `DS9TheFallen.sh` and `DS9 The Fallen.desktop` (`src/desktop/linux`): the launcher. It checks the machine (x86-64, SDL2, OpenAL), makes the game's part when it is missing, was made by another version (`DS9Linux.txt` against `System/DS9Data.txt`) or from another install, then starts `System64/ut-bin-amd64` with `System64/DS9Layout.so` preloaded and `DS9_LAYOUT_TABLE`, `ini=../System/DS9.ini userini=../System/DS9User.ini -nohomedir`.
* `System64/`: 469e's Linux engine with Engine.so and Fire.so patched (as `game-test.sh` does), `DS9Layout.so`.
* `System/`: `DS9Layout.txt` (the class table), 469e's `Editor.u`.
* `Kit/`: what making the game's part takes, in the release repository's flat layout so the scripts run unchanged: `scripts/linux-package.sh` (its `--data --build` mode is what the launcher runs), `build-scripts.sh`, `convert-sounds.sh`, `install-localization.sh`; `tools/` (the Python they run plus every module those import, followed by `linux-package.sh`); the game's script sources (`src/scripts`: `ds9-on-469e`, `original`, `ds9-overrides`); 469e's engine and the eight packages the build loads or rebuilds (`third_party/oldunreal-469e/patch-linux-amd64`, UT's content left out), with Fire.so and Editor.so patched already (`build-scripts.sh` skips that with `DS9_PREPATCHED=1`, so the player needs no objdump or capstone); the library (`build/native/ds9`).
* `DS9TheFallen.png` (256 px) and `DS9TheFallen.bmp` (32 px): the game's icon, from the install's `DS9.exe` when the release is made, as the Android app's launcher icon (`tools/game_icon.py`, nearest-neighbour scaling). The PNG is the AppImage's icon (`ds9.conf` `APPIMAGE_PACKAGE_ICON`) and the zip's `.desktop` icon (the launcher writes its full path into the file, which can name it no other way); the launcher passes the BMP to the library as `DS9_WINDOW_ICON`.
* `README-Linux.txt` (`docs/README-Linux.txt`), `Licenses/`, `DS9Linux.txt` (version, commit).

The window: 469e's SDLDrv titles it "Unreal Tournament - Version: 469e (Build date ...)" and gives it no icon. The library defines `SDL_CreateWindow` and `SDL_SetWindowTitle` (`src/native/DS9Native/DS9Window.h`; preloaded, they come before SDL's and call it through `dlsym(RTLD_NEXT)`): the title is `DS9.int`'s `[General] Product`, "DS9: The Fallen" (`scripts/install-localization.sh` sets it, for the Windows title too), and the icon is `DS9_WINDOW_ICON`'s BMP.

## The first start

The launcher finds the install: `--game-dir=DIR`; `DS9_GAME_DIR` (the AppImage sets it: its own folder by default, else the folder remembered or chosen there); `System/DS9Install.txt` (remembered); the folder's parent if that is an install; else it asks (folder dialog with zenity or kdialog, or a prompt in a terminal). An install is a folder with `system/Default.ini`, `int/Classes.int`, `maps`, `textures`, `sounds` (the names the original installer writes, lower case).

It then runs `Kit/scripts/linux-package.sh --data --build <folder>` with the log in `System/DS9Data.log`, showing the steps (`== ` lines) in a zenity progress window or the terminal: the two `build-scripts.sh` runs (base, then the full list with `DS9_KEEP`), the packages and settings (`DS9.ini`, `DS9User.ini`, only when missing), the text (469e's copied anew, the game's merged in), the maps, textures, sounds (Ogg Vorbis), music, `mp3`, `int`. Afterwards the Kit's work folders are removed (`KEEP_BUILD=1` keeps them). `--remake-data` makes it again.

In the AppImage the folder is AppRun's view (`~/.local/share/DS9TheFallen/game`, symlinks into the image), so everything the first start writes (the game's part, settings, saves, logs) is a real file there and stays; `build-scripts.sh` copies 469e with `cp -rL` because the Kit's files are links there. `ds9.conf` links nothing from the install into the view (`DATA_DIRS=()`): its `before_launch` hands the install to the launcher.

## Renderers

`XOpenGLDrv.so` is the patched build (`scripts/build-xopengl.sh`), which draws the materials ([VISUALS.md](VISUALS.md)); the maps are made by the last step of making the game's part (`Kit/scripts/materials.sh`; python3 with NumPy, SciPy and Pillow, else the step is skipped).

`DS9.ini` names XOpenGL (`ds9_ini.py --render XOpenGLDrv.XOpenGLRenderDevice`). 469e's OpenGLDrv leaves out the bar of the HUD's MED gauge (`H_Med_Meter`, a FLIC texture animated by `DS9Flic.h`, drawn by `DrawBars` with `H_Meter_Style`); XOpenGL and Vulkan draw it. Not investigated further yet; the Windows folder also defaults to OpenGL and likely has the same gap.

## Tested (2026-11-29)

* The zip: unzipped, `./DS9TheFallen.sh --game-dir=<install> M01_SiskoL1A` in a private display made the game's part in 280 s (both builds 0 errors; 74 maps; 41 sound packages; 753 MB) and loaded M01; a second start went straight into the game (screenshot: Sisko, HUD).
* The AppImage, in a folder laid out like the install (its folders symlinks: that is how `find -L` and `cp -rL` in `build-scripts.sh` came about), started without a terminal: zenity progress window, the game's part in the view (673 MB in `~/.local/share/DS9TheFallen`), M01 loaded, nothing left mounted afterwards.
* The final AppImage (XOpenGL default) on the desktop, started without a terminal as a double-click does: progress window, the game's part in 261 s, M01 on XOpenGL (Radeon 890M, radeonsi) with the MED bar.
* Renderers on M01, in a private display (llvmpipe, lavapipe) and on the desktop (AMD Radeon 890M, radeonsi and RADV): OpenGL, XOpenGL and Vulkan all draw the level and the HUD; only OpenGL misses the MED bar (see above).
* Not tested: other distributions, other GPUs, a game controller, sound (the runs had none), a player without numpy.
