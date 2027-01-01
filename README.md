# DS9 The Fallen - Release #4 of the EpicFail Collection

<a href="https://recomplauncher.com"><picture><source media="(prefers-color-scheme: dark)" srcset="https://recomplauncher.com/assets/press/launcher/badge-light.svg"><img alt="Get it on RecompLauncher" src="https://recomplauncher.com/assets/press/launcher/badge-dark.svg" height="48"></picture></a>

Star Trek: Deep Space Nine: The Fallen (2000) on OldUnreal's Unreal Tournament 469e engine, for Windows, Linux, macOS and Android. The original's own engine code (its animation system, dialogue engine, cinematics and physics modes) was rebuilt as a native library that runs beside 469e, and the original's scripts are recompiled for 469e on your computer, from your own copy. By the real gamers.

You need your own installed copy of Star Trek: Deep Space Nine: The Fallen. Nothing of the original is in this repository or in any download. Nothing of OldUnreal's is in the repository or in any download either, the Android app included: the first start downloads their patch straight from OldUnreal's GitHub page, checks it against a pinned SHA-256 and sets it up. That needs an internet connection, once.

## Downloads

On the Releases page; `RELEASE_NOTES.md` has the notes of the latest release.

* **Windows:** `DS9TheFallen-<version>-windows-x86.zip` (needs 64-bit Windows for the first start)
* **Linux:** `DS9TheFallen-<version>-linux-amd64.zip`, or the same as `.AppImage`
* **macOS:** `DS9TheFallen-<version>-macos.dmg` (Apple silicon and Intel)
* **Android:** `DS9TheFallen-<version>-android-arm64-x86_64.apk` (64-bit ARM, and Intel or AMD Chromebooks)

## What it adds

* Runs on current systems: native Linux x86-64, Windows (windowed or full screen), a Mac app and an Android app. The original never had any of these.
* 469e's renderers, with a patched XOpenGL as the default (relief and reflections from normal maps, soft shadows, smooth models) and **XOpenGL EX** for per-pixel lighting of characters. On Android, the app's own GPU renderers and a ported software renderer.
* Gameplay fixes in the native library: feet that stay on the ground on slopes (foot IK), swimming, the lift camera, the menu pausing the game, skippable cutscenes, and a few of the original's flaws mended at load time.
* Gamepad support on every platform, touch controls on Android, and Options > Video for resolution, window mode and materials.
* Materials: normal maps and reflections made from the original's textures on your computer, on by default wherever the first start can make them (`MATERIALS.md`).

## Installing

### Windows

64-bit Windows 10 or newer. Extract the zip somewhere writable and run `DS9 The Fallen.exe`. The first start finds your installed copy (or asks for its folder; only read), downloads OldUnreal's 469e patch (about 101 MB), sets it up beside the program and then converts the original's scripts, maps, textures, sounds and text for 469e in the same window. That takes 5 to 10 minutes and about 700 MB; the zip brings its own Python and ffmpeg for it. Later starts go straight into the game.

### Linux

Needs a few things from your distribution (Debian and Ubuntu names):

```
sudo apt install libsdl2-2.0-0 libopenal1 curl bzip2 python3 python3-numpy python3-scipy python3-pil ffmpeg
```

Extract the zip and run `DS9TheFallen.sh` (or double-click `DS9 The Fallen.desktop`), or make the AppImage executable and run that. The first start asks for your DS9 folder (only read, and remembered), downloads OldUnreal's 469e patch (about 72 MB), sets it up and converts the original for 469e, materials included (about 5 minutes, 880 MB). `--remake-data` converts it again; `--game-dir=DIR`, `--choose-game-dir` and `--where` work as on the other ports.

### macOS

macOS 11 or newer, Apple silicon or Intel. Open the disk image and drag "DS9 The Fallen" to Applications (or anywhere). The app isn't notarized, so the first time macOS refuses to open it: System Settings > Privacy & Security, scroll down to "DS9 The Fallen", **Open Anyway**. That's once.

The first start downloads OldUnreal's 469e patch for macOS (about 94 MB), builds the game's app from it in `~/Library/Application Support/DS9 The Fallen Engine` and signs it there, in a window with a progress bar. It then asks for your DS9 folder (not if it sits beside the app, named `DS9 The Fallen`) and only reads it. Then it converts the original for 469e, which takes a few minutes (about 750 MB; the app brings its own Python and ffmpeg), and a notification says when it's done. The materials need macOS 14 or newer; older systems play without them. `open -a "DS9 The Fallen" --args --remake-data` converts it again. Settings, saves and logs are in `~/Library/Application Support/DS9 The Fallen`; `open -a "DS9 The Fallen" --args --choose-game-dir` asks for the folder again.

### Android

Android 10 or newer on 64-bit ARM, or an Intel or AMD Chromebook; OpenGL ES 3 for the GPU renderers. The app needs the converted game folder, which `scripts/android-data.sh` makes from your install on a Linux PC (the app's setup screen explains it; by default `/sdcard/DS9TheFallen`). Install the APK, copy the folder to the device, start the app and point it at the folder (**Choose folder...**; it asks for "All files access" so it can read it). The first **Play** asks before it downloads OldUnreal's 469e patch for Linux (about 71 MB, once), checks it and unpacks the engine into the app's storage (about 20 MB); the download is deleted afterwards and continues where it stopped if it's interrupted.

### RecompLauncher

The Windows zip, the Linux AppImage and the Mac's `macos-universal.zip` carry a `recomplauncher.json`: RecompLauncher asks for your DS9 folder and for the download of OldUnreal's patch (from OldUnreal, as always), sets the game up without any other window, and Play goes straight into the game. Everything it makes stays in the game's folder there (`recompdata/game`), and the saved games are backed up and can be synced to your account. An install you made without RecompLauncher isn't touched or taken over; to bring its saves along, copy the `.dsa` files of its `Save` folder with **Open Saves Folder** on the game's page. Windows, Linux, macOS and Android share the same cloud saves. On Android the saves are found when the data folder is the usual `/sdcard/DS9TheFallen`.

### Updating

Extract a newer zip over the old one, drag the newer app over the old one, or install the newer APK over the app. Settings and saves stay.

## Building and docs

* `BUILD.md`: every package from a fresh clone, with one command.
* `MATERIALS.md`: normal maps and reflections from your own textures, and where they go.
* `docs/RENDERERS.md`: the renderers the packages carry.

## Licenses

The port's own work is under `LICENSE` (noncommercial, attribution). OldUnreal's patch keeps its own terms; its notices arrive with the download. The renderer and engine sources we build carry their own licenses, which travel with them. No game content belongs in this repository, ever: not the original's files, and not anything made from them.
