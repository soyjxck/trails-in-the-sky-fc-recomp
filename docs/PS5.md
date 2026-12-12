# Trails in the Sky FC on a PlayStation 5 (homebrew)

The port runs as a homebrew title on a jailbroken PlayStation 5: a folder
with an `eboot.bin` that the home screen starts. It is the same lifted game
and the same host as on Linux and the Switch, drawing with Vulkan through
the console's own GPU driver.

**State: early.** It starts and plays on a console, but it has not been
played far there yet. If something goes wrong, `trails.log` (below) says
what happened.

## What you need

- A PlayStation 5 that runs homebrew titles from `/data/homebrew` (a kernel
  exploit with kstuff, and a loader that mounts title folders there, such as
  ShadowMountPlus), and an FTP server on the console to copy files with.
- About 3 GB free on the console's storage, more for a modded copy.
- Your own copy of the game (Steam's PC release), on a PC.

## Installing

1. Unzip `trails-fc-recomp-<version>-ps5.zip`. It holds the title folder
   `PPSA94100` and this file.
2. Copy everything in the game's folder on your PC (the folder that holds
   `ed6_win_DX9.exe` and the `ED6_DT` files) into `PPSA94100/game/`, so that
   there is a `PPSA94100/game/ed6_win_DX9.exe`.
3. Optionally, copy your PC saves (`Saved Games\FALCOM\ED6` in your user
   folder) to `PPSA94100/save/FALCOM/ED6/`.
4. Copy the whole `PPSA94100` folder to `/data/homebrew/` on the console over
   FTP, so that there is a `/data/homebrew/PPSA94100/eboot.bin`.
5. Have the loader register it, then start Trails in the Sky FC from the home
   screen.

A new build replaces `eboot.bin` (and `sce_module`, `sce_sys`) only: the
game, the saves and `args.txt` stay where they are.

## Playing

The controller is the PC's game pad: Cross is A (confirm), Circle B
(cancel), Square X, Triangle Y, OPTIONS is Start and the touch pad's click
Back. The PS button is the console's.

The picture goes out at 1920x1080 and 60 frames a second. The game draws at
the size its settings say (1280x720 on a first run;
`save/FALCOM/ED6/config.ini`, `WidthDX9` and `HeightDX9`) and that picture is
scaled to the screen.

## Options

There is no command line. The options the Linux program takes on its
command line (`trails-portable --help` lists them) are read from `args.txt`
in the title's folder
(`/data/homebrew/PPSA94100/args.txt`), on one line or several:

| Option | What |
|---|---|
| `--display 3840x2160` | the display's mode: `3840x2160`, `2560x1440` or `1920x1080` |
| `--fps 30` | thirty frames a second instead of sixty |
| `--perf 10` | a line of frame timings in the log every so many seconds |
| `--watch 30` | where the game is, in the log, every so many seconds |
| `--mods DIR` | mods from another folder than `PPSA94100/mods` |

## When something goes wrong

What the port says goes to `trails.log` in the title's folder
(`/data/homebrew/PPSA94100/trails.log`); the run before keeps its log as
`trails.before.log`. Fetch them over FTP. If the title closes at once, the
log says why: most often the game's files are not where step 2 puts them.

## Building it

On Linux (WSL works) with the PS5 homebrew stack: the PS5 payload SDK (the
fork with `libps5platform`) and a PS5_Vulkan checkout with its RADV driver
built (PS5_VulkanTemplate's bootstrap does both).

```sh
export PS5_PAYLOAD_SDK=<PS5_VulkanTemplate>/.deps/native/ps5-payload-sdk
export PS5_VULKAN_DIR=<PS5_Vulkan>
export PS5_DEPS=<a folder for the console's libraries>

pcrecomp/ports/ps5/build-deps.sh          # SDL2 with the console's drivers, SDL2_ttf, Vorbis, ffmpeg, glslang
tools/build_portable.sh ps5 build-ps5      # the title folder: build-ps5/title/PPSA94100
tools/package_ps5.sh build-ps5 <version>   # build-ps5/trails-fc-recomp-<version>-ps5.zip
```

`build-ps5/title/PPSA94100.elf` is the linked program before its conversion:
keep it with a build that is handed out, since crash addresses are read
against it. `PS5_TITLE_ID` builds another title ID (a second, modded copy
beside the stock one).

## Licence of the PlayStation 5 build

The console build links code under the GPL-3.0 into its `eboot.bin`: the
payload SDK's platform layer and PS5_Vulkan's start-up code (pcrecomp's
`ports/ps5/README.md`). A PS5 build that is handed out is therefore under
the GPL-3.0 as a whole, and comes with its complete source: this repository
and pcrecomp at the commits it was built from, and the libraries
`build-deps.sh` names at the versions it pins.
