"""Build the Windows player ZIP from a fixed list. Never walk a music folder."""
from argparse import ArgumentParser
from pathlib import Path
import stat
import zipfile


ROOT = Path(__file__).resolve().parent
PUBLIC_FILES = ("SpotiFight Studio.pyw", "studio.py", "midi_render.py", "encode_audio.py", "README.md")
# Switching out of the drop folder first keeps Python and its module search
# away from untrusted files beside the tracks. -I also ignores PYTHONPATH.
LAUNCHER = r"""@echo off
setlocal DisableDelayedExpansion
set "NoDefaultCurrentDirectoryInExePath=1"
pushd "%~dp0.." || exit /b 1
"%SystemRoot%\System32\where.exe" py.exe >nul 2>nul
if errorlevel 1 (
  python.exe -I -B "SpotiFight Studio.pyw" {kind}
) else (
  py.exe -3 -I -B "SpotiFight Studio.pyw" {kind}
)
if errorlevel 1 (
  echo Extract the entire ZIP and install Python 3.10 or newer with Tk.
  pause
)
popd
"""


def build(destination):
    files = {}
    for name in PUBLIC_FILES:
        source = ROOT / name
        info = source.lstat()
        if (not stat.S_ISREG(info.st_mode) or info.st_nlink != 1
                or getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT):
            raise ValueError("Expected an ordinary public Studio source file.")
        files[name] = source.read_text(encoding="utf-8").encode()
    for kind in ("Chill", "Battle", "Dungeon", "Fanfare"):
        files[f"{kind}/Import {kind}.cmd"] = LAUNCHER.format(kind=kind).replace("\n", "\r\n").encode("ascii")
    with zipfile.ZipFile(destination, "x") as archive:
        for name, content in files.items():
            archive.writestr(zipfile.ZipInfo("SpotiFight/" + name), content, zipfile.ZIP_DEFLATED)
    with zipfile.ZipFile(destination) as archive:
        if archive.namelist() != ["SpotiFight/" + name for name in files] or any(
                archive.read("SpotiFight/" + name) != raw for name, raw in files.items()):
            raise ValueError("Studio ZIP readback failed.")


if __name__ == "__main__":
    parser = ArgumentParser(description=__doc__)
    parser.add_argument("destination", type=Path, help="New ZIP path outside WoW")
    build(parser.parse_args().destination)
    print("Verified Studio ZIP with four empty music folders and their launchers.")
