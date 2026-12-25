# The Fallen on Windows

A folder that runs the game on OldUnreal's 32-bit Windows 469e engine. The release zip makes it on the player's PC at the first start (below); `windows-package.sh` makes the same folder on a Linux PC. Start `System\DS9.exe`; nothing is installed and no registry entries are written.

## Making the folder

The Windows patch of 469e, its SDK, lld and the Microsoft C runtime/Windows SDK headers (downloaded with xwin) come from `scripts/fetch-deps.sh --accept-microsoft-license` (without `--skip-windows`). Then:

```
scripts/build-scripts.sh <the full package list: scripts/linux-release.sh has it>   # the 19 packages, rebuilt for 469e
PLATFORM=windows-x86 scripts/build-layout.sh                          # DS9Layout.dll (clang-cl, lld-link, xwin)
scripts/windows-package.sh [out dir]                                  # default build/ds9/windows/DS9TheFallen
```

`DS9_GAME_DIR` names the install (default: the Wine prefix copy). The folder takes about 700 MB. A second run updates the folder in place and keeps `DS9.ini`, `User.ini` and `Save\`; `FRESH_INI=1` writes the ini files again. Converted maps are reused from an earlier run or from the Android data folder while they are current.

## The release zip

`scripts/windows-release.sh <tag>` makes `build/release/DS9TheFallen-<tag>-windows-x86.zip` (about 11 MB). It is the folder's engine part (`windows-package.sh --engine-only`): 469e for Windows with the patched DLLs, `DS9Layout.dll`, `DS9.exe`, 469e's text, the licenses and `README-Windows.txt` (docs/README-Windows.txt). It contains no game content.

The player unzips it anywhere on a Windows PC and starts `DS9 The Fallen.exe` (`src/desktop/windows/launcher.c` with the shared setup library `packaging/setup/ousetup.c`). In one window with a progress bar it: finds the player's install of the game (or asks for its folder), downloads OldUnreal's 469e from GitHub (SHA-256 checked; none of OldUnreal's files are in the zip), lays our `payload\` over it, applies the deltas (`ou_patch.py`: patched Engine/Fire/Core, `DS9.exe`, `DS9UCC.exe` = `UCC.exe` with the layout library imported, the compiler's `Editor.dll`), and then makes the game's part with `Kit\tools\ds9_windows_data.py` (the Windows twin of `linux-package.sh --data --build`): the 19 packages are compiled by `DS9UCC.exe` in a sandbox (`tools/patch_ucc_superclass.py` has a PE branch for `Editor.dll`; `DS9Layout.dll` hooks `UClass::Link` in the function, because the Windows script compiler calls it directly and not through the vtable), the maps, textures, sounds (Kit ffmpeg, a temporary WAV per sound: its minimal build reads no raw PCM and has no pipe protocol), text, music and materials are converted, `DS9Data.txt` is written. It takes 5-10 minutes (under Wine on this PC about 11 minutes from the launcher's start, most of it the sound conversion) and needs 64-bit Windows: `Kit\python` is python.org's embeddable amd64 build with NumPy, SciPy and Pillow wheels (`scripts/windows-release.sh` pins and checks them), `Kit\ffmpeg` the LGPL build of `scripts/build-ffmpeg-windows.sh`; the engine and the game stay 32-bit. No Linux PC is needed. Checked 2026-12-21 under Wine (win64 prefix): zip, launcher, conversion (about 14 minutes from the launcher's start including the 469e unpack, while the PC was busy), then CM04_Lab in SoftDrv: the cutscene plays with the converted textures and sounds, no Critical in the log. Not tried on a real Windows PC.

`windows-package.sh --data <folder>` still makes the same data on Linux (used by the full packages, `scripts/make-full-packages.sh`).

## What is in it

* `System\`:
  * 469e's Windows engine from the patch (its DLLs, `UCC.exe`, `Editor.u`), with `Engine.dll` and `Fire.dll` patched so the game's larger native classes pass their size checks (`tools/patch_engine.py`, `tools/patch_size_asserts.py`).
  * The rebuilt packages.
  * `DS9Layout.dll` (the original's engine code, `src/native`) and its class table `DS9Layout.txt`.
  * `DS9.ini` and `User.ini`, and the same as `Default.ini` and `DefUser.ini` (the engine makes a missing settings file from them): the original's `Default.ini`/`DefUser.ini` with 469e's drivers (WinDrv, XOpenGL, OpenAL; since 2026-11-29: 469e's OpenGLDrv leaves out the HUD's MED gauge bar, a FLIC texture, which XOpenGL and Vulkan draw). The first-run wizard is off and colour is 32-bit.
* `DS9.exe` is 469e's `UnrealTournament.exe` with one more entry in its import table, `DS9Layout.dll` (`tools/pe_add_import.py`). Its icon images are the game's, taken from the install's `DS9.exe` when the folder is made (`tools/game_icon.py pe`; the same group layout, so they are replaced in place). Its window title is the game's `[General]` text in `SystemLocalized\int\DS9.int`, which `scripts/install-localization.sh` sets to "DS9: The Fallen". The executable's code is unchanged.
  * The Windows loader maps the library after `Core.dll` and `Engine.dll`, which it imports, and before the game's main thread runs. The library's constructors patch the engine before anything loads, as LD_PRELOAD does on Linux.
  * Because the executable is called DS9, the engine reads `DS9.ini` and writes `DS9.log`. The user settings are `User.ini` whatever the executable is called (Core.dll's appInit: `<package>.ini`, but a fixed `User.ini`, unless `INI=`/`USERINI=` are given). Up to v0.1.6 the folder had `DS9User.ini` and no `DefUser.ini`, so a start without arguments stopped in appInit: "Critical Error At Startup", `MisingIni` in `DS9.log` (its text garbled). The data step renames such a `DS9User.ini`; `DS9Layout.dll`, which is loaded before appInit, copies one to a missing `User.ini` (`DS9UserIni` in `DS9Layout.cpp`), so unzipping a fixed engine part over an old folder is enough.
* `Maps\`, `Textures\`, `Sounds\` are converted as for Android. `Music\`, `mp3\`, `int\` and `Help\` are the original's. `Help\Logo.bmp` is the splash screen; 469e's start-up also checks for it and stops with "Game data not found" when it is missing.
* `CustomMusic\` holds the player's own MP3s for the title music option. `Save\` holds the saved games.
* `System\DS9Native.log` is the library's log. Set `DS9_NO_LOGFILE=1` for no log.

## How the library differs on Windows (`src/native/DS9Native/DS9Platform.h`)

* **Calling convention.** Replacements of C++ member functions (vtable slots, hooks) are `__fastcall` with an unused EDX argument, which has the same contract as the engine's `__thiscall`. They are written `DS9_CC Name( Class* This DS9_EDXP, ... )` and called `Real( This DS9_EDXA, ... )`.
* **Vtable slots.** VSLOT decodes Microsoft vcall thunks.
* **Vtables.** They are found by their exported names. A class with two bases exports one table per base. Its own table is `??_7X@@6BUObject@@@`. `UGameEngine::Exec` overrides FExec's, so it sits in the FExec table and is called with that part's address.
* **Struct parameters taken by value.** For FVector, FCoords and FURL a replacement declares `DS9_BYVAL(T)`. On Windows that is the value; 469e's Linux and Android builds pass a pointer to a copy. Engine calls that take FVector by value use the SDK's declarations directly on Windows.
* **Functions the Linux build interposes by symbol** are handled as follows on Windows:

  | Function | Windows mechanism |
  |---|---|
  | `AActor::ProcessEvent`, `AActor::setPhysics`, `UObject::CollectGarbage` | Inline hooks: the first instructions go to a trampoline |
  | `URender::DrawActorSprite` | Inline hook, installed from the level tick once Render.dll is loaded |
  | `FDynamicSprite::Setup` (not exported) | Inline hook, found as the call in the exported `URender::DrawActor` that is followed by `test eax,eax`; installed with DrawActorSprite |
  | `alListenerfv` | ALAudio.dll's import is patched |

* **Vtable scans** (performPhysics) walk the PE sections of Engine.dll, Core.dll, Render.dll and the library.
* **Bytecode.** An object constant in rebuilt bytecode is a pointer in 32-bit builds and an object index in 64-bit ones (PlaySound's wrapper).
* **Mouse warp.** The gamepad cursor uses `SetCursorPos` on the game window. The gamepad itself is NAB's backend, `GamepadWin.cpp` (XInput, then DirectInput).
* **Link.** `#define private public` changes how MSVC decorates private statics, so the few the library names are mapped back with `/alternatename` (`build-layout.sh`).

## Full screen and window

469e's Windows driver switches with Alt+Enter and the console's `togglefullscreen` and keeps a size for each (`WindowedViewportX/Y`, `FullscreenViewportX/Y`), but always starts as `StartupFullscreen` says. `DS9Fullscreen.h` writes that setting when the mode changes (only while the game's window is in front), and Options > Video has Full Screen (shown with WinDrv). New settings files start full screen, the window is 1280x720. Tested under Wine with openbox on a private display.

## Testing under Wine

```
scripts/wine-test.sh [URL] [seconds] [name]      # -> build/shots/<name>.png, .log, -native.log
DS9_KEYS="22 Tab s a v e g a m e space Q u i c k S a v e Return" scripts/wine-test.sh M01_SiskoL1A 45 save
DS9_DEBUG_START="32 2025 -335 49152" DS9_CLIMB_LOG=1 DS9_KEYS="20 +w @4 -w" scripts/wine-test.sh TrainingRoom 27 ladder
```

Each run uses a private Xvfb, its own prefix (`build/wineprefix-ds9`), no sound output (`DS9_SOUND=1` plays it) and its own ini copies. `DS9_SHOTS="<s>..."` adds screenshots, and `DS9_RENDER` picks another render device.

Checked under Wine 11 (llvmpipe OpenGL), 2026-11-28:

* The title intro.
* M01: walking, triggers, the HUD and dialogue text, the Escape menu.
* Saving (`SaveGame QuickSave`) and loading (`?load=QuickSave`).
* The MP3 music.
* The TrainingRoom ladder: up, then clambering off at the top.

Not yet checked:

* A real Windows PC.
* Frame rates.
* The other render devices.
* A gamepad.
* Every map.
