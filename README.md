<p align="center"><img src=".github/project-header.svg" width="100%" alt="Trails in the Sky FC — Static Recompilation &amp; Switch Port"></p>

<div align="center">

[![Latest version](https://img.shields.io/github/v/release/soyjxck/trails-in-the-sky-fc-recomp?include_prereleases&sort=date&label=version&color=3875bf&labelColor=282C34)](https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases)
[![Total release asset downloads](https://img.shields.io/github/downloads/soyjxck/trails-in-the-sky-fc-recomp/total?label=downloads&color=2278c4&labelColor=282C34)](https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases)
[![GitHub stars](https://img.shields.io/github/stars/soyjxck/trails-in-the-sky-fc-recomp?style=flat&label=stars&color=e7ac3b&labelColor=282C34)](https://github.com/soyjxck/trails-in-the-sky-fc-recomp/stargazers)
[![Open issues](https://img.shields.io/github/issues/soyjxck/trails-in-the-sky-fc-recomp?label=issues&color=8658bb&labelColor=282C34)](https://github.com/soyjxck/trails-in-the-sky-fc-recomp/issues)
[![license MIT](https://img.shields.io/badge/license-MIT-298168?labelColor=282C34)](LICENSE)

[![Windows x64](https://img.shields.io/badge/Windows-x64-0078D6?labelColor=282C34)](#windows)
[![Linux x86-64](https://img.shields.io/badge/Linux-x86--64-915c18?labelColor=282C34)](#linux)
[![Nintendo Switch](https://img.shields.io/badge/Nintendo-Switch-bf3645?labelColor=282C34)](#installing)
[![PS5 homebrew](https://img.shields.io/badge/PS5-homebrew-245497?labelColor=282C34)](docs/PS5.md)

</div>

<!-- platform-downloads -->
<p align="center">
  <strong>Downloads</strong> &nbsp; <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases/tag/v0.2.1-alpha">v0.2.1-alpha</a> &nbsp; · &nbsp; <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases">All releases</a>
</p>

<p align="center">
  <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases/download/v0.2.1-alpha/trails-fc-recomp-0.2.1-alpha-windows.zip"><img src=".github/buttons/download.svg" height="42" alt="Download for Windows x64"></a>
  &nbsp;
  <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases/download/v0.2.1-alpha/trails-fc-recomp-0.2.1-alpha-linux-x86_64.tar.gz"><img src=".github/buttons/download-linux.svg" height="42" alt="Download for Linux x86-64"></a>
  &nbsp;
  <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases/download/v0.2.1-alpha/trails-fc-recomp-0.2.1-alpha-switch.zip"><img src=".github/buttons/download-switch.svg" height="42" alt="Download for Nintendo Switch homebrew"></a>
  &nbsp;
  <a href="https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases/download/v0.2.1-alpha/trails-fc-recomp-0.2.1-alpha-ps5.zip"><img src=".github/buttons/download-ps5.svg" height="42" alt="Download for PS5 homebrew (experimental)"></a>
</p>
<!-- /platform-downloads -->

<p align="center">
  <a href="https://ko-fi.com/soyjack"><img src=".github/buttons/kofi.svg" height="42" alt="Support on Ko-fi"></a>
  &nbsp;
  <a href="https://buymeacoffee.com/soyjack"><img src=".github/buttons/coffee.svg" height="42" alt="Buy Me a Coffee"></a>
</p>

A native port of *The Legend of Heroes: Trails in the Sky* (the first
chapter, Steam's PC release) for Windows, the Nintendo Switch and Linux.
The game's own code, translated from its x86 machine code to C and built
again, runs on each of them; the game's art, text, music and voices come
from your copy.

On Windows it is the game as you know it, drawn by the port's own Vulkan or
Direct3D 12 renderer, with a settings menu of its own (no launcher needed)
and an exact frame rate of your choice. On a Switch it plays docked or handheld, with the
Joy-Con or a Pro Controller and the touch screen. Mods that come as files
(SoraVoice's voices, the Evolution soundtrack, retranslations) work on every
platform.

![The title screen](docs/images/title.jpg)

![Estelle in the opening scene](docs/images/opening.jpg)

![Grancel's streets](docs/images/grancel.jpg)

## Installing

You need the game: the Steam release of *The Legend of Heroes: Trails in
the Sky*, kept up to date (the port is made for its 2022-09-22 build, and
says so if it is given another). To find its folder, right-click the game in
Steam, then Manage, Browse local files: the folder with `ed6_win_DX9.exe` in
it.

The downloads are on the [releases page](https://github.com/soyjxck/trails-in-the-sky-fc-recomp/releases).

### Windows

1. Download `trails-fc-recomp-<version>-windows.zip`.
2. Unzip `trails.exe` into the game's folder, beside `ed6_win_DX9.exe`.
3. Double-click `trails.exe`. A shortcut to it on the desktop or the Start
   menu works too.

Your saves and settings are the game's own (`Saved Games\FALCOM\ED6` in
your user folder), so the saves you have load as they are, and the original
game still plays them afterwards. What the port says while it runs goes to
`trails.log` beside it: that file is what to look at, or to send, if
something goes wrong.

It needs Windows 10 or 11 and a graphics card with a Vulkan 1.3 driver or
Direct3D 12. Windows' own Direct3D 9, DirectX's `d3dx9` files and DXVK are
not used. The shaders it compiles are kept in
`%LOCALAPPDATA%\trails-fc-recomp\shaders`, so later starts compile only
what is new; the folder can be deleted at any time.

### RecompLauncher

[RecompLauncher](https://recomplauncher.com) can install the port and keep
it up to date. When it asks for your copy, pick the game's folder from Steam,
the one with `ed6_win_DX9.exe` in it: the port plays from there and changes
nothing in it. Easy Setup checks the executable before the first launch.
If it reports the wrong build, update the game in Steam, then use **Properties
→ Installed Files → Verify integrity of game files** and select the folder again.
You can change display and game settings on the game's page in the launcher.

Played from the launcher, the saves and settings are kept in the launcher's
folder for the game (`recompdata\saves\FALCOM\ED6`), not in Saved Games. To go
on from your saves, press Open Saves Folder on the game's page and copy them
in from `Saved Games\FALCOM\ED6`. The log is `trails.log` in the folder
that Open Program Folder opens (on Linux, the launcher's
`launcher-game-output.log` there). In the launcher's Big Picture mode a window
covers the whole screen (on Windows).

On Linux the launcher sets up the Linux download the same way.

### Nintendo Switch

You need a Switch that runs homebrew (Atmosphère and the Homebrew Menu), and
about 3 GB free on its SD card.

1. Download `trails-fc-recomp-<version>-switch.zip` and unzip it onto the
   root of the SD card: that makes `/switch/trails/trails.nro`.
2. Copy everything in the game's folder on your PC into `/switch/trails/game/`
   on the card, so that there is a `/switch/trails/game/ed6_win_DX9.exe`.
3. Optionally, copy your PC saves (`Saved Games\FALCOM\ED6` in your user
   folder) to `/switch/trails/save/FALCOM/ED6/`.
4. On the Switch, open the Homebrew Menu by holding R while you start any
   game, and keep R held until the menu appears. Choose Trails in the Sky FC.

Start it that way, not from the Album: a program started from the Album is
given too little memory for this game, and says so. The log is
`/switch/trails/trails.log`.

A modded copy can sit beside the stock one: make another folder, say
`/switch/trails_modded/`, with its own copy of `trails.nro` and the modded
game in its `game/` folder. Each folder keeps its own saves.

**Ryujinx:** put the same files in the emulator's SD card (File, Open
Ryujinx Folder, then `sdcard`): `sdcard/switch/trails/game/` for the game.
Then open `trails.nro` with File, Load Application From File. Ryujinx needs
its keys and firmware, as for any Switch program.

### Linux

1. Download `trails-fc-recomp-<version>-linux-x86_64.tar.gz` and unpack
   `trails-portable` into the game's folder (copied from a Windows PC, or
   installed by Steam for Windows under Proton).
2. Run `./trails-portable` there.

The x86-64 download needs glibc 2.38 or newer, SDL2, SDL2_ttf, OpenGL ES 3
(Mesa), the Vulkan loader, libvorbisfile and FFmpeg 7. On Debian 13, install
the runtime libraries with:

```
sudo apt install libsdl2-2.0-0 libsdl2-ttf-2.0-0 libgles2 libegl1 libvulkan1 libvorbisfile3 libavformat61 libswscale8 libswresample5
```

For a manual install, the saves and
settings go in a `save` folder beside it. The keyboard, the mouse and a
controller all work, the keys as the game's own bindings have them.

### Mods

Install a mod into the game's folder (or into a copy of it, to keep the
stock game too) the way its instructions say, and the port uses what it puts
there: replaced archives (`ED6_DT*.dat`), music (`BGM`), movies, and
SoraVoice's voices (`voice\scena`, `voice\ogg`), which the port plays
itself. A mod's DLLs (`dinput8.dll`, `d3d9.dll` and the like) are made for
the original exe and are not loaded; the log says so for each one it finds.

## Playing

**Settings.** The game's own OPTION screen (in the camp menu) has the
camera, the mini map, music, sound effects, voices and the frame rate:
Frame Rate is Uncapped, 120, 60 or 30 FPS Limit on a PC, 60 or 30 on the
Switch, and changes at once.

On Windows, **F2** (or both sticks of a pad pressed in) opens the port's
settings menu over the game: resolution; a window, a borderless window or
full screen; vertical sync, anti-aliasing, the renderer, the frame rate,
texture filtering, shadows, the mouse on or off, the movies. A change is
saved as it is made; the frame rate and the mouse change at once, the rest
the next time the game starts. All of it is in the game's settings file,
`Saved Games\FALCOM\ED6\config.ini`, whose `[Recomp]` section is the port's
own:

| key | |
|---|---|
| `Renderer` | `vulkan` (the default) or `d3d12`: the port's own renderers (if the one set cannot start, the other is used) |
| `Fps` | frames a second, 0 for no limit (default 120): the same setting as Frame Rate in the OPTION screen |
| `Borderless` | 1, with `WindowMode=1`: a window without a frame that covers the screen |
| `Mouse` | 0: no pointer, and the mouse does nothing (for a pad or the keyboard alone) |

**On the Switch** the touch screen is a mouse: touch a menu item to choose
it. The game runs at 60 frames a second in most places; the busiest towns
(a festival crowd, say) still fall below that, and 30 FPS Limit holds an
even 30 there for those who would rather have that. Options for testing go
in `args.txt` beside `trails.nro`, on one line (`--fps 30`, `--voice-log`).

## Known problems

- Anti-aliasing (the setting) does nothing yet on Windows: the port's
  renderers do not multisample so far.
- The busiest scenes run below 60 frames a second on a Switch.

## Building from source

[docs/building.md](docs/building.md) has how to make the port from your own
copy of the game, for every platform, and
[docs/bringup.md](docs/bringup.md) how it was brought up. A homebrew build
for a jailbroken PlayStation 5 can be made from source too:
[docs/PS5.md](docs/PS5.md).

## Legal

This project is not affiliated with or endorsed by Nihon Falcom or XSEED
Games. *The Legend of Heroes: Trails in the Sky* and all of its assets belong
to their owners. None of the game's files are in this repository or in the
downloads, and the port runs only from a copy of the game you own. The
repository holds no code of the game's either: the C it is translated to is
made from your copy when you build. A download's program is built from that
translation.

The code in this repository is under the [MIT License](LICENSE). It builds on
pcrecomp (MIT) and includes Dear ImGui (MIT); see
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md), which also lists what the
Windows, Linux and Switch programs are linked with.

## Credits

- [pcrecomp](https://github.com/sp00nznet/pcrecomp) by sp00nznet: the
  `lift32` lifter, the `native32` host the Windows build runs on, and the
  `win32hle` layer that the other builds stand on and whose Direct3D 9 the
  Windows build draws with. This port's changes to it are in the
  [soyjxck/pcrecomp](https://github.com/soyjxck/pcrecomp) fork, the
  `pcrecomp/` submodule, which also carries Steve Albrechtsen's guest
  address space for 64-bit hosts.
- [Dear ImGui](https://github.com/ocornut/imgui) by Omar Cornut: the settings
  menu.
- [SoraVoice](https://github.com/ZhenjianYang/SoraVoice) by ZhenjianYang:
  the voice mod whose files the port reads and plays itself.
- [glslang](https://github.com/KhronosGroup/glslang) and
  [SPIRV-Cross](https://github.com/KhronosGroup/SPIRV-Cross) by the Khronos
  Group: the shaders of the Vulkan and Direct3D 12 renderers.
- [devkitPro](https://devkitpro.org) and libnx: the Switch toolchain, and
  Ryujinx, where the Switch build was brought up before it met a console.
