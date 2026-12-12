#!/bin/sh
# What goes to a PlayStation 5: the title folder tools/build_portable.sh ps5
# made, with an empty "game" folder for the player's copy of the game and the
# instructions beside it, as a zip.
#
#   tools/package_ps5.sh [build folder] [version]
#
# Writes <build folder>/trails-fc-recomp-<version>-ps5.zip, which unpacks to
# PPSA94100/ (the folder that goes to /data/homebrew/ on the console),
# README-PS5.md, the licence and notices, and SOURCE.txt naming the commits it
# was built from (a PS5 build handed out is under the GPL-3.0: docs/PS5.md).
# The game's files are never in it.
set -eu
ROOT=$(cd "$(dirname "$0")/.." && pwd)
B=${1:-$ROOT/build-ps5}
VERSION=${2:-dev}
ID=${PS5_TITLE_ID:-PPSA94100}
[ -f "$B/title/$ID/eboot.bin" ] || { echo "no $B/title/$ID/eboot.bin: run tools/build_portable.sh ps5 first" >&2; exit 1; }
STAGE=$B/package
rm -rf "$STAGE"
mkdir -p "$STAGE"
cp -r "$B/title/$ID" "$STAGE/$ID"
mkdir -p "$STAGE/$ID/game"
cat > "$STAGE/$ID/game/PUT-THE-GAME-HERE.txt" << 'EOF'
Copy everything in the game's folder on your PC (the folder that holds
ed6_win_DX9.exe and the ED6_DT files) into this folder, so that
ed6_win_DX9.exe is right here beside this file.
EOF
cp "$ROOT/docs/PS5.md" "$STAGE/README-PS5.md"
cp "$ROOT/LICENSE" "$STAGE/trails-recomp-LICENSE.txt"
cp "$ROOT/THIRD_PARTY_NOTICES.md" "$STAGE/trails-recomp-THIRD_PARTY_NOTICES.md"
commit() { git -C "$1" rev-parse HEAD 2>/dev/null || echo unknown; }
cat > "$STAGE/SOURCE.txt" << EOF
This build is under the GPL-3.0 as a whole (README-PS5.md, "Licence of the
PlayStation 5 build"). Its complete source is these commits:

  https://github.com/soyjxck/trails-in-the-sky-fc-recomp  $(commit "$ROOT")
  https://github.com/soyjxck/pcrecomp                     $(commit "$ROOT/pcrecomp")

and the libraries pcrecomp's ports/ps5/build-deps.sh names, at the versions
it pins there.
EOF
ZIP=$B/trails-fc-recomp-$VERSION-ps5.zip
rm -f "$ZIP"
(cd "$STAGE" && python3 -I -c '
import os, sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w", zipfile.ZIP_DEFLATED) as z:
    for top, dirs, files in os.walk("."):
        dirs.sort()
        for name in sorted(files):
            path = os.path.join(top, name)[2:]
            z.write(path, path)
        if not files and not dirs:
            z.write(top[2:] + "/", top[2:] + "/")
' "$ZIP")
ls -la "$ZIP"
