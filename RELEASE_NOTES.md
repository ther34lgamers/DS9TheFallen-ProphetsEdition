## Changes since v0.1.19

- **Linux:** the game's window now carries the game's own window class (and Wayland app id), and the `.desktop` files name it, so docks, taskbars and window switchers show the game's name and icon; before, every port's window had the engine binary's class (`ut-bin-amd64`, shared with other ports).
- **Windows:** `--game-dir=<folder>` on the command line (as the `README.txt` describes) is used at the first start; before, the folder browser still opened.
- The rest of the game is as in v0.1.19; the Android app is unchanged (this release has none).
- Checked: the window class on Linux was read with NAB and Unreal Gold, which start through the same launcher; DS9's titles were already right. `--game-dir` on Windows was compiled into every launcher, not run.

## Requirements

- Your own installed copy of **DS9 The Fallen** (for example under Wine). No download contains game files or any of OldUnreal's files (except Android, which ships with 469e included because building apks as a user is a paaaaaain): the first start downloads OldUnreal's 469e patch from OldUnreal (an internet connection, once).
- **Android:** an arm64 device with Android 10 or newer, or an Intel or AMD Chromebook with Android apps (the app of v0.1.17, unchanged; its data folder is still made on a PC with `scripts/android-data.sh`).
- **Windows:** **64-bit** Windows 10 or newer (the engine and the game stay 32-bit; the release brings a 64-bit Python with NumPy, SciPy and Pillow, and ffmpeg, to convert the game) with an OpenGL 3.3, Direct3D 9/11 or Vulkan graphics driver, and about 1 GB free. No Linux PC is needed any more.
- **Linux:** x86-64 with SDL2 and OpenAL, curl or wget, tar and bzip2; for the first start python3 and ffmpeg with libvorbis, plus NumPy, SciPy and Pillow for the materials (Debian/Ubuntu: `sudo apt install libsdl2-2.0-0 libopenal1 python3 python3-numpy python3-scipy python3-pil ffmpeg`).
- **macOS:** macOS 11 or newer on Apple silicon or Intel, an internet connection for the first start, and your DS9 The Fallen folder (system, maps, textures, sounds, int and mp3: the game installed on a PC, copied over).

## Installation

### Windows

1. Download the Windows zip of this release.
2. Extract the zip anywhere and start `DS9 The Fallen.exe`.
3. Follow the steps in the window; it needs an internet connection once. Later starts go straight into the game. The zip's `README.txt` has the details.

### Linux

1. Download the zip or the AppImage for your CPU.
2. Extract the zip (or make the AppImage executable) and start it.
3. Follow the steps in the window (or the terminal); it needs an internet connection once. The AppImage without FUSE: `--appimage-extract-and-run`. The zip's `README.txt` has the details.

### macOS

1. Download the disk image (`-macos.dmg`), open it and drag "DS9 The Fallen" to Applications (or anywhere).
2. The first time, macOS says it cannot check the app for malicious software (it is not signed by a registered Apple developer): open System Settings > Privacy & Security, scroll to the message about "DS9 The Fallen" and click "Open Anyway".
3. At the first start the app sets the game's engine up, once, in a window that shows each step: it needs an internet connection.
4. Then it asks for your DS9 The Fallen folder (system, maps, textures, sounds, int and mp3: the game installed on a PC, copied over), unless that folder is beside the app, named "DS9 The Fallen". The folder is only read. The first start then converts your install's scripts, maps, textures and sounds for this engine and makes the materials, in the same window (about 4 minutes on an M1, about 1.6 GB); the app brings its own Python and ffmpeg. The materials need macOS 14 or newer; on older systems the game plays without them.

The disk image's `README.txt` has the details; `open -a "DS9 The Fallen" --args --choose-game-dir` asks for the game folder again.

### Android

1. On the PC, make the data folder with scripts/android-data.sh and copy it to the device (by default /sdcard/DS9TheFallen), for example with scripts/android-push.sh using ADB or simply over USB MTP.
2. Install DS9TheFallen-v0.1.17-android-arm64-x86_64.apk (over an older version: saves and settings are kept).
3. Start DS9 The Fallen. The setup screen asks for the data folder and for "All files access", checks the files, and starts the game with Play. Options > Game > SETUP SCREEN brings the setup screen back.
4. On an Intel or AMD Chromebook (also ARM ones): turn on Android apps, copy the folder into Play files in the Files app (Android sees it as /sdcard), turn on Settings > About ChromeOS > Developers > Linux development environment > Develop Android apps > Enable ADB debugging, and install the APK from the Linux terminal with adb install <apk>.

## Known issues

- **The Mac app was tested on one Mac,** an M1 with macOS 27, natively (arm64), not on an Intel Mac or under Rosetta, nor on macOS 11 to 26. Its Cancel button and an update from one release to the next were not tried on a Mac. Reports are welcome.
- The Mac app is signed ad hoc, not notarized: macOS asks once (step 2 above).
- **The first start has not been run on a real Windows PC or on Linux ARM64 / 32-bit x86 hardware:** Windows was run under Wine, the Linux ARM64 and x86 packages are built the same way but were not started. The zenity and kdialog progress dialogs were not looked at (the terminal output was). Reports are welcome.
- **The download is OldUnreal's:** if their release page moves or changes a file, the first start stops at the checksum and says so; the package then needs an update.
- **Intel and AMD Chromebooks have not been tried:** the x86-64 build was checked on Android's x86-64 emulator and on a PC (see Changes), not on a real Chromebook. Reports are welcome.
- **The character model in the new-game menu is sometimes drawn corrupted,** for example Sisko's, when the menu unloads and loads the model again quickly, as moving the focus between the characters with a keyboard or gamepad does. It happens now and then, on every GPU renderer, the usual one too, and was seen on Android; it is not fixed yet.
- Pixel lighting was looked at in the menus, cutscenes and a few levels on four Android devices and on Linux, not through the whole game; its Windows renderer was run under Wine only.
- Android was run on a Lenovo tablet (Adreno 650), a Retroid Pocket Nova (Adreno 740), a Xiaomi tablet (Adreno 830) and an NVIDIA SHIELD TV. The Linux and Windows zips were tested each from a fresh folder, Windows under Wine.
