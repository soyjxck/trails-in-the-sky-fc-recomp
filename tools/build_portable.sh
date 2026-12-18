#!/bin/sh
# Build the portable host: the lifted game on pcrecomp's win32hle, as the
# machine's own 64-bit program (Linux), for the Switch with devkitA64, or as
# a PlayStation 5 homebrew title with the payload SDK (ps5: see that case).
#
#   tools/build_portable.sh [linux|switch|ps5|hosttest] [build folder]
#
# hosttest is the Linux build with what the PS5 build changes in the
# runtime: the guest in one 1 GB block, no OpenGL ES (Vulkan is Direct3D
# 9's renderer) and Vulkan's commands looked up through SDL's loader. It is
# where those paths are tried before a console build is copied over.
#
# The lifted C (src/recomp/gen) is made on Windows by run_lift.py; it is the
# same C on every host. Objects are kept, so a second run compiles only what
# changed. JOBS sets the number of compilers (default: every core).
#
# The game's music is Ogg Vorbis from encoders old enough to need the real
# libvorbis (floor 0). The Switch build takes devkitPro's (switch-libvorbis).
# The Linux build takes the system's if pkg-config knows it, or the one named
# by VORBIS_CFLAGS and VORBIS_LIBS; with neither, a built-in decoder is used
# that cannot play most of the tracks.
#
# The movies are played with ffmpeg (src/portable/movie.c): FFMPEG_CFLAGS and
# FFMPEG_LIBS say where it is; on Linux pkg-config is asked if they are not
# given. Without it the movies are skipped. devkitPro's is switch-ffmpeg.
set -eu
TARGET=${1:-linux}
ROOT=$(cd "$(dirname "$0")/.." && pwd)
OUT=${2:-$ROOT/build-$TARGET}
GEN=${GEN:-$ROOT/src/recomp/gen}
HLE=$ROOT/pcrecomp/runtime/win32hle
GFX=$ROOT/pcrecomp/runtime/gfx
JOBS=${JOBS:-$(nproc)}
OPT=${OPT:--O1}
HOST_OPT=${HOST_OPT:--O1}
mkdir -p "$OUT/obj"
HOSTTEST=
if [ "$TARGET" = hosttest ]; then TARGET=linux HOSTTEST=1; fi

case "$TARGET" in
linux)
  CC=${CC:-gcc}
  CFLAGS="$(pkg-config --cflags sdl2 SDL2_ttf)"
  LIBS="-rdynamic $(pkg-config --libs sdl2 SDL2_ttf) -lGLESv2 -lEGL -lpthread"
  if [ -z "${VORBIS_LIBS:-}" ] && pkg-config --exists vorbisfile 2>/dev/null; then
    VORBIS_CFLAGS=$(pkg-config --cflags vorbisfile)
    VORBIS_LIBS=$(pkg-config --libs vorbisfile)
  fi
  if [ -n "${VORBIS_LIBS:-}" ]; then
    CFLAGS="$CFLAGS -DHLE_WITH_LIBVORBIS ${VORBIS_CFLAGS:-}"
    LIBS="$LIBS $VORBIS_LIBS"
  else
    echo "no libvorbis: most of the game's music will not play (see the top of this script)" >&2
  fi
  if [ -z "${FFMPEG_LIBS:-}" ] && pkg-config --exists libavformat libavcodec libswscale libswresample libavutil 2>/dev/null; then
    FFMPEG_CFLAGS=$(pkg-config --cflags libavformat libavcodec libswscale libswresample libavutil)
    FFMPEG_LIBS=$(pkg-config --libs libavformat libavcodec libswscale libswresample libavutil)
  fi
  if [ -n "${FFMPEG_LIBS:-}" ]; then
    CFLAGS="$CFLAGS -DFC_WITH_FFMPEG ${FFMPEG_CFLAGS:-}"
    LIBS="$LIBS $FFMPEG_LIBS"
  else
    echo "no ffmpeg: the movies will be skipped (see the top of this script)" >&2
  fi
  # The Vulkan renderer (--renderer vulkan) when Vulkan's headers and glslang
  # are installed (Debian: libvulkan-dev, glslang-dev); NO_VULKAN=1 leaves it out.
  if [ -z "${NO_VULKAN:-}" ] && pkg-config --exists vulkan 2>/dev/null && [ -f /usr/include/glslang/Include/glslang_c_interface.h ]; then
    CFLAGS="$CFLAGS -DGFX_WITH_VULKAN $(pkg-config --cflags vulkan)"
    LIBS="$LIBS $(pkg-config --libs vulkan) -lglslang -lglslang-default-resource-limits -lSPIRV -lSPIRV-Tools-opt -lSPIRV-Tools -lstdc++"
  fi
  LIBS="$LIBS -lm"
  if [ -n "$HOSTTEST" ]; then
    case "$CFLAGS" in *GFX_WITH_VULKAN*) ;; *) echo "hosttest needs the Vulkan renderer (headers and glslang)" >&2; exit 1 ;; esac
    CFLAGS="$CFLAGS -DHLE_GUEST_ARENA=0x40000000u -DGFX_NO_GLES -DGFX_VULKAN_SDL_LOADER"
  fi
  EXE=$OUT/trails-portable
  ;;
switch)
  : "${DEVKITPRO:=/opt/devkitpro}"
  CC=$DEVKITPRO/devkitA64/bin/aarch64-none-elf-gcc
  # Frame pointers are kept: the profiler (--profile) follows them to say who
  # called what it found the game in.
  ARCH="-march=armv8-a+crc+crypto -mtune=cortex-a57 -mtp=soft -fPIE -fno-omit-frame-pointer"
  PKG=$DEVKITPRO/portlibs/switch/bin/aarch64-none-elf-pkg-config
  CFLAGS="$ARCH -D__SWITCH__ -DHLE_WITH_LIBVORBIS -ffunction-sections -I$DEVKITPRO/libnx/include -I$DEVKITPRO/portlibs/switch/include $($PKG --cflags sdl2 SDL2_ttf)"
  LIBS="-specs=$DEVKITPRO/libnx/switch.specs $ARCH -L$DEVKITPRO/libnx/lib $($PKG --libs --static sdl2 SDL2_ttf) -lEGL -lGLESv2 -lglapi -ldrm_nouveau -L$DEVKITPRO/portlibs/switch/lib -lvorbisfile -lvorbis -logg -lnx -lm"
  if [ -z "${FFMPEG_LIBS:-}" ] && [ -f "$DEVKITPRO/portlibs/switch/lib/libavformat.a" ]; then
    FFMPEG_CFLAGS="-I$DEVKITPRO/portlibs/switch/include"
    FFMPEG_LIBS="-L$DEVKITPRO/portlibs/switch/lib -lavformat -lavcodec -lswscale -lswresample -lavutil -ldav1d -lbz2 -lz"
  fi
  if [ -n "${FFMPEG_LIBS:-}" ]; then
    CFLAGS="$CFLAGS -DFC_WITH_FFMPEG ${FFMPEG_CFLAGS:-}"
    LIBS=$(echo "$LIBS" | sed "s| -lnx -lm\$| $FFMPEG_LIBS -lnx -lm|")
  else
    echo "no ffmpeg: the movies will be skipped (see the top of this script)" >&2
  fi
  EXE=$OUT/trails.elf
  ;;
ps5)
  # A PlayStation 5 homebrew title (pcrecomp's ports/ps5, docs/PS5.md here):
  # the payload SDK's compiler, the libraries pcrecomp's
  # ports/ps5/build-deps.sh built for the console (SDL2 with the console's
  # drivers, SDL2_ttf, the Vorbis libraries, glslang), Vulkan as the only
  # renderer (the driver is linked into the title, and SDL hands out its
  # entry point), the guest in a 1 GB block of the title heap. The objects
  # are linked into a title folder by ports/ps5/link-title.sh.
  : "${PS5_PAYLOAD_SDK:?set PS5_PAYLOAD_SDK to the PS5 payload SDK}"
  : "${PS5_VULKAN_DIR:?set PS5_VULKAN_DIR to a PS5_Vulkan checkout}"
  PS5_DEPS=${PS5_DEPS:-$(dirname "$PS5_PAYLOAD_SDK")/ps5-deps}
  CC=$PS5_PAYLOAD_SDK/bin/prospero-clang
  CFLAGS="-fPIC -DHLE_WITH_LIBVORBIS -DGFX_WITH_VULKAN -DGFX_VULKAN_SDL_LOADER -DGFX_NO_GLES -DHLE_GUEST_ARENA=0x40000000u \
-I$PS5_DEPS/include/SDL2 -I$PS5_DEPS/include -I$PS5_VULKAN_DIR/.deps/native/radv-release/include -I$ROOT/pcrecomp/ports/ps5"
  LIBS=
  # the movies, where build-deps.sh built ffmpeg
  if [ -f "$PS5_DEPS/lib/libavformat.a" ]; then
    CFLAGS="$CFLAGS -DFC_WITH_FFMPEG"
    LIBS="$PS5_DEPS/lib/libavformat.a $PS5_DEPS/lib/libavcodec.a $PS5_DEPS/lib/libswscale.a $PS5_DEPS/lib/libswresample.a $PS5_DEPS/lib/libavutil.a"
  else
    echo "no ffmpeg in $PS5_DEPS: the movies will be skipped" >&2
  fi
  EXE=$OUT/title
  ;;
*) echo "unknown target $TARGET" >&2; exit 1 ;;
esac

INC="-I$ROOT/pcrecomp/runtime/recomp32 -I$HLE -I$GFX -I$GEN -I$ROOT/src/portable -I$ROOT/src/mods"
DEFS="-DRECOMP_RETADDR=0u -DRECOMP_LOCAL_REGS -D_GNU_SOURCE -DHLE_WITH_D3D9"

# One line per source: "<object> <source> <flags>".
LIST=$OUT/sources.txt
: > "$LIST"
for f in "$GEN"/*.c; do
  echo "$OUT/obj/gen_$(basename "$f" .c).o $f -w $OPT" >> "$LIST"
done
for f in "$HLE"/*.c; do
  case "$f" in *_selftest.c) continue ;; esac
  echo "$OUT/obj/hle_$(basename "$f" .c).o $f $HOST_OPT -Wall -Wno-unused-function -Wno-unused-but-set-variable" >> "$LIST"
done
# the drawing interface's backends (OpenGL ES 3, Vulkan where enabled; Direct3D 12's file is empty here)
for f in "$GFX"/*.c; do
  echo "$OUT/obj/gfx_$(basename "$f" .c).o $f $HOST_OPT -Wall -Wno-unused-function" >> "$LIST"
done
# guest C++ exceptions: the one file of native32 that is not Windows' own
echo "$OUT/obj/eh32.o $ROOT/pcrecomp/runtime/native32/eh32.c $HOST_OPT -DEH32_STANDALONE -Wall -Wno-unused-function" >> "$LIST"
for f in "$ROOT"/src/portable/*.c "$ROOT"/src/mods/*.c "$ROOT"/src/common/*.c; do
  echo "$OUT/obj/host_$(basename "$f" .c).o $f $HOST_OPT -Wall" >> "$LIST"
done
# the console's process: its folders, its log, its end
if [ "$TARGET" = ps5 ]; then
  echo "$OUT/obj/ps5_title.o $ROOT/pcrecomp/ports/ps5/ps5_title.c $HOST_OPT -Wall" >> "$LIST"
fi

# A source is compiled again when it, or a header it may include, is newer
# than its object: the lifted C includes only the lifter's headers and its
# own, everything else may include any of them. (A header that changes the
# shape of something shared, compiled into half the objects, is a fault found
# days later.) Other flags are not noticed: a build with another OPT wants a
# folder of its own.
DEPS_GEN="$ROOT/pcrecomp/runtime/recomp32 $GEN"
DEPS_HOST="$DEPS_GEN $HLE $GFX $ROOT/pcrecomp/runtime/native32 $ROOT/src/portable $ROOT/src/mods $ROOT/src/common"
export CC CFLAGS INC DEFS DEPS_GEN DEPS_HOST

# xargs runs the compilers in parallel; sh -c gets one source line each.
< "$LIST" xargs -P "$JOBS" -L 1 sh -c '
  obj=$0; src=$1; shift
  case "$(basename "$obj")" in gen_*) deps=$DEPS_GEN ;; *) deps=$DEPS_HOST ;; esac
  # shellcheck disable=SC2086
  if [ ! -f "$obj" ] || [ "$src" -nt "$obj" ] || [ -n "$(find $deps -maxdepth 1 -name "*.h" -newer "$obj" -print -quit)" ]; then
    $CC $CFLAGS $INC $DEFS "$@" -c "$src" -o "$obj" || { echo "FAILED $src" >&2; exit 255; }
    echo "  $(basename "$src")"
  fi'

if [ "$TARGET" = ps5 ]; then
  # The title folder (out/PPSA94100: eboot.bin, sce_module, sce_sys), with
  # the linked ELF beside it for crash addresses. Flexible memory at its most:
  # the program's own image counts against it.
  L=$PS5_DEPS/lib
  bash "$ROOT/pcrecomp/ports/ps5/link-title.sh" --out "$EXE" --title-id "${PS5_TITLE_ID:-PPSA94100}" \
    --name "Trails in the Sky FC" --version "${PS5_TITLE_VERSION:-01.000.000}" --flexible-mb 1024 --work "$OUT/link" \
    ${PS5_ICON:+--icon "$PS5_ICON"} -- "$OUT"/obj/*.o \
    "$L/libSDL2_ttf.a" "$L/libfreetype.a" "$L/libSDL2.a" "$L/libvorbisfile.a" "$L/libvorbis.a" "$L/libogg.a" \
    "$L/libglslang.a" "$L/libglslang-default-resource-limits.a" "$L/libSPIRV.a" "$L/libMachineIndependent.a" \
    "$L/libGenericCodeGen.a" "$L/libOSDependent.a" "$L/libSPIRV-Tools-opt.a" "$L/libSPIRV-Tools.a" $LIBS
  exit 0
fi
# shellcheck disable=SC2086
$CC -o "$EXE" "$OUT"/obj/*.o $LIBS
if [ "$TARGET" = switch ]; then
  # An NRO without the asset section (name, icon) is one an emulator's loader
  # may refuse; the icon is libnx's until the port has its own.
  "$DEVKITPRO/tools/bin/nacptool" --create "Trails in the Sky FC" "recomp" "0.1.0" "$OUT/trails.nacp"
  "$DEVKITPRO/tools/bin/elf2nro" "$EXE" "$OUT/trails.nro" --nacp="$OUT/trails.nacp" --icon="$DEVKITPRO/libnx/default_icon.jpg"
  ls -la "$OUT/trails.nro"
else
  ls -la "$EXE"
fi
