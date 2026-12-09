"""The Windows and Linux downloads of a release, each with recomplauncher.json at its top.

    python tools/package_release.py VERSION [--windows FILE] [--linux FILE] [--out DIR]

    --windows FILE   trails.exe (the Windows program, tools\\build.cmd)
    --linux FILE     trails-portable (tools/build_portable.sh linux)
    --out DIR        where the archives go (default: the working directory)

Writes, for each program given:

    trails-fc-recomp-VERSION-windows.zip           trails.exe
    trails-fc-recomp-VERSION-linux-x86_64.tar.gz   trails-portable (mode 0755)

each with recomplauncher.json, trails-recomp-LICENSE.txt and
trails-recomp-THIRD_PARTY_NOTICES.md beside the program. RecompLauncher reads
recomplauncher.json only from a release's download, never from the repository,
so it goes into every one. The game's files are never in them.
"""
import argparse
import io
import json
import os
import sys
import tarfile
import zipfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))


def beside():
    """What goes beside the program: (name in the archive, bytes)."""
    files = []
    with open(os.path.join(ROOT, "recomplauncher.json"), "rb") as f:
        manifest = f.read()
    json.loads(manifest)        # a file the launcher cannot read is skipped whole: stop here instead
    files.append(("recomplauncher.json", manifest))
    for name, there in (("trails-recomp-LICENSE.txt", "LICENSE"), ("trails-recomp-THIRD_PARTY_NOTICES.md", "THIRD_PARTY_NOTICES.md")):
        with open(os.path.join(ROOT, there), "rb") as f:
            files.append((name, f.read()))
    return files


def windows(exe, out, version):
    path = os.path.join(out, "trails-fc-recomp-%s-windows.zip" % version)
    with zipfile.ZipFile(path, "w", zipfile.ZIP_DEFLATED) as z:
        z.write(exe, "trails.exe")
        for name, data in beside():
            z.writestr(name, data)
    return path


def linux(program, out, version):
    path = os.path.join(out, "trails-fc-recomp-%s-linux-x86_64.tar.gz" % version)
    with tarfile.open(path, "w:gz", format=tarfile.PAX_FORMAT) as t:
        def add(name, data, mode):
            info = tarfile.TarInfo(name)
            info.size, info.mode, info.mtime = len(data), mode, int(os.path.getmtime(program))
            info.uname = info.gname = ""
            t.addfile(info, io.BytesIO(data))
        with open(program, "rb") as f:
            add("trails-portable", f.read(), 0o755)
        for name, data in beside():
            add(name, data, 0o644)
    return path


def main():
    p = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    p.add_argument("version")
    p.add_argument("--windows")
    p.add_argument("--linux")
    p.add_argument("--out", default=".")
    a = p.parse_args()
    if not a.windows and not a.linux:
        p.error("give --windows, --linux or both")
    os.makedirs(a.out, exist_ok=True)
    if a.windows:
        print(windows(a.windows, a.out, a.version))
    if a.linux:
        print(linux(a.linux, a.out, a.version))
    return 0


if __name__ == "__main__":
    sys.exit(main())
