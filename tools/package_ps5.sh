#!/bin/sh
# What goes to a PlayStation 5: the title folder tools/build_portable.sh ps5
# made, with an empty "game" folder for the player's copy of the game and the
# instructions beside it, as a zip.
#
#   tools/package_ps5.sh [build folder] [version]
#
# Writes <build folder>/trails-fc-recomp-<version>-ps5.zip, which unpacks to
# PPSA94100/ (the folder that goes to /data/homebrew/ on the console) and
# README-PS5.md. The game's files are never in it.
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
