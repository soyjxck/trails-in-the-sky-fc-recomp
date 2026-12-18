"""Run with Python 3 on the host being tested: launcher.py INSTALL GAME_FOLDER."""
import argparse
import json
from pathlib import Path
import subprocess
import tempfile


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("install", type=Path)
    parser.add_argument("game", type=Path)
    args = parser.parse_args()
    install = args.install.resolve()
    manifest = json.loads((install / "recomplauncher.json").read_text(encoding="utf8"))
    game = args.game.resolve(strict=True)
    filename = manifest["inputs"][0]["check"]["file"]

    with tempfile.TemporaryDirectory(prefix="FC launcher ") as tmp:
        root = Path(tmp)
        bad = root / "Wrong game"
        bad.mkdir()

        def run(step, folder, expected):
            spec = manifest[step]
            program = next(install / p for p in spec["program"] if (install / p).is_file())
            argv = [a.replace("{input:game}", str(folder)).replace("{data}", str(root))
                    for a in spec["args"]]
            result = subprocess.run([program, *argv], cwd=root, capture_output=True, timeout=15)
            if result.returncode != expected:
                raise AssertionError((step, folder, expected, result))
            if step == "prepare" and expected and not result.stdout.startswith(b"wrong-input game "):
                raise AssertionError(result.stdout)
            if expected and str(expected) not in manifest["exit_codes"]:
                raise AssertionError(f"No launcher message for {expected}")

        run("prepare", game, 0)
        for step in ("prepare", "start"):
            run(step, bad, 6)
        # Even a real header (including the right timestamp) isn't a complete executable.
        with (game / filename).open("rb") as source:
            (bad / filename).write_bytes(source.read(4096))
        for step in ("prepare", "start"):
            run(step, bad, 7)
        # A full-size file from another build must also fail.
        with (bad / filename).open("r+b") as f:
            f.seek(60)
            nt = int.from_bytes(f.read(4), "little")
            f.seek(nt + 8)
            f.write(bytes(4))
            f.truncate((game / filename).stat().st_size)
        for step in ("prepare", "start"):
            run(step, bad, 7)
        if (root / "saves").exists():
            raise AssertionError("Setup or rejected launch created saves")
        (root / "saves").touch()
        run("start", game, 8)
    print("Launcher checks passed")


if __name__ == "__main__":
    main()
