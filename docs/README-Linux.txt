Star Trek: Deep Space Nine: The Fallen on OldUnreal 469e - Linux (x86-64)
==========================================================================

The Fallen (2000) on OldUnreal's 469e engine, with a library that carries the original's own engine code (its animation system, dialogue engine, cinematics and physics modes). There are no game files in here, and none of OldUnreal's: they can't be redistributed, so the first start downloads the 469e patch itself. You need your own copy of DS9 The Fallen, installed on this PC (under Wine is fine).


WHAT YOU NEED
-------------

- 64-bit x86 Linux with SDL2 and OpenAL (Debian/Ubuntu: sudo apt install libsdl2-2.0-0 libopenal1).
- Your DS9 The Fallen install: the folder with system, maps, textures, sounds, mp3 and int (under Wine, for example ~/.wine/drive_c/Program Files (x86)/DS9TheFallen).
- For the first start only: an internet connection, curl (or wget), tar and bzip2, python3 and ffmpeg with libvorbis (Debian/Ubuntu: sudo apt install python3 python3-numpy python3-scipy python3-pil ffmpeg). NumPy is optional, but without it the sounds convert more slowly. NumPy, SciPy and Pillow together make the materials (relief and reflections, Options > Video); without them the game plays fine, just without materials.


STARTING
--------

The zip: extract it anywhere you can write to, then double-click "DS9 The Fallen.desktop" (on GNOME right-click it and pick "Allow Launching" first) or run ./DS9TheFallen.sh in a terminal.

The AppImage: put it in your DS9 The Fallen folder, make it executable (Properties > Permissions in the file manager, or chmod +x DS9TheFallen-*.AppImage) and double-click it. Anywhere else, it asks for the game's folder on the first start.

The first start runs in a window that shows each step (or in the terminal, if you started it from one):
  - it asks for your DS9 The Fallen folder, unless it's next to the zip or AppImage, and remembers it;
  - it downloads OldUnreal's Unreal Tournament patch 469e from github.com/OldUnreal (about 72 MB), checks it against its checksum, unpacks it into ~/.local/share/DS9TheFallen/package, adds our files, changes what the game needs changed (a few hundred bytes of the Engine, Fire and Editor libraries, from deltas we ship) and deletes the download;
  - it converts the original for this engine: the script packages rebuilt, the maps, textures and sounds converted. That takes about 5 minutes on a fast PC and about 880 MB in ~/.local/share/DS9TheFallen. The game starts right after.
A newer version converts again on its first start.

Launcher options (./DS9TheFallen.sh, or the AppImage):
    --game-dir=<folder>     use this install (remembered)
    --remake-data           convert the original again
    <map or URL>            start that map, e.g. M01_SiskoL1A
The AppImage also has --choose-game-dir (ask for the folder again) and --where (show the folders in use).

For launchers and scripts: --prepare --game-dir=<folder> --fetch-oldunreal only sets the game up, without a window or a question (--fetch-oldunreal: you agree to the download from OldUnreal). With RECOMPLAUNCHER_DATA=<folder> set, everything goes into that folder instead of ~/.local/share/DS9TheFallen; RecompLauncher uses both.


SETTINGS, SAVES, LOGS
---------------------

The game draws with 469e's XOpenGL renderer (OpenGL 3.3 or newer). OpenGL and Vulkan work too: set GameRenderDevice, WindowedRenderDevice and RenderDevice in System/DS9.ini to OpenGLDrv.OpenGLRenderDevice or VulkanDrv.VulkanRenderDevice (OpenGL leaves out the bar of the MED gauge). XOpenGLDrvEX.XOpenGLRenderDevice is XOpenGL with per-pixel lighting of characters and objects; its options are in DS9.ini under [XOpenGLDrvEX.XOpenGLRenderDevice] (PixelLighting, PixelHighlight, ...).

Settings: System/DS9.ini and System/DS9User.ini. Saved games: Save. Your own MP3s for the title music option: CustomMusic. Logs: System64/UnrealTournament.log (the engine), System64/DS9Launcher.log (the engine's output, the library's lines included) and System/DS9Data.log (the conversion). With the AppImage these folders are in ~/.local/share/DS9TheFallen/game.


LICENSES
--------

Licenses/LICENSE-DS9TheFallen-port.txt: this port (noncommercial, attribution). Licenses/OldUnreal-469e-third-party-notices.md: OldUnreal's 469e patch. The game, Star Trek and Unreal Tournament belong to their owners; this is a fan project, not affiliated with or endorsed by them.
