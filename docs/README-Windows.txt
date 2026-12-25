DS9 The Fallen on OldUnreal 469e - Windows (32-bit engine, runs on 64-bit Windows)
==================================================================================

The port's library (System\DS9Layout.dll, the original's own engine code), its renderers and "DS9 The Fallen.exe", which sets up OldUnreal's 469e engine on the first start. There's no game content in this zip and none of OldUnreal's files, since those can't be redistributed. The first start downloads OldUnreal's Unreal Tournament patch 469e from github.com/OldUnreal (about 101 MB; internet needed once), checks it against its checksum, unpacks it into this folder, adds our files, changes what the game needs changed (the Engine, Fire and Core libraries, and System\DS9.exe made from UnrealTournament.exe, all from a few hundred bytes of deltas in the zip) and deletes the download. It shows each step in a window.

Then it builds the game's part on this PC, from your own copy of Star Trek: Deep Space Nine: The Fallen: the packages rebuilt for 469e, the maps, textures and sounds converted, the music and text. No Linux PC needed.

1. Extract the zip anywhere and start "DS9 The Fallen.exe". It looks for an installed copy of the game, or asks you for its folder (the one with System, Maps, Textures and Sounds), sets the engine up, and then builds the game's part in the same window. That takes 5 to 10 minutes and needs 64-bit Windows; the zip brings its own Python, NumPy, SciPy, Pillow and ffmpeg for it, and temporary files go to %TEMP% and get deleted. Your game folder is only read. Afterwards this folder holds System, SystemLocalized, Maps, Textures, Sounds, Music, mp3, int, Help, CustomMusic and Save (about 700 MB). The game starts when it's done; later starts go straight in.

2. Settings: System\DS9.ini and System\User.ini (delete one and it's made again from Default.ini or DefUser.ini at the next start). Saved games: Save\. Your own main menu music (MP3, Ogg, FLAC, WAV): CustomMusic\ (Options > Audio, "Menu music"). Logs: System\DS9.log (the engine) and System\DS9Native.log (the port's library).

Full screen or a window: Alt+Enter switches, and so does Options > Video > Full Screen; the game starts the way you last played it. Options > Video > Resolution sets the size of either, and a resized window keeps its size. (In System\DS9.ini, [WinDrv.WindowsClient]: StartupFullscreen, WindowedViewportX/Y, FullscreenViewportX/Y.)

Renderer: XOpenGL by default (System\DS9.ini, [Engine.Engine] GameRenderDevice). 469e's others are there too: OpenGLDrv.OpenGLRenderDevice (it leaves out the bar of the MED gauge), D3D9Drv.D3D9RenderDevice, ICBINDx11Drv.ICBINDx11RenderDevice, VulkanDrv.VulkanRenderDevice and SoftDrv.SoftwareRenderDevice. XOpenGLDrvEX.XOpenGLRenderDevice is XOpenGL with per-pixel lighting of characters and objects (its options: [XOpenGLDrvEX.XOpenGLRenderDevice] in DS9.ini).

Materials (relief and reflections; Options > Video): the first start makes them too. XOpenGL draws them (System\XOpenGLDrv.dll is patched for that); the other renderers don't.

Licences: Licenses\. The port's own work is under the Unreal Engine Modernizer Noncommercial Attribution License; the 469e files are OldUnreal's, with their third-party notices included. No rights in the game or in Unreal Tournament are granted.
