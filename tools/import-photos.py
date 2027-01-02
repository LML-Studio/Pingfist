"""Turn explicitly selected local WoW screenshots into private phone textures."""
import argparse
import hashlib
import os
from pathlib import Path
import re
import runpy
import struct
import subprocess
import tempfile

GUARDS = runpy.run_path(str(Path(__file__).with_name("migrate-profile.py")))
ROOT = Path(__file__).resolve().parents[1]
PATTERN = re.compile(r"WoWScrnShot_(\d{6})_(\d{2})(\d{2})(\d{2})\.(?:jpg|jpeg|tga|png)", re.I)
HEADER = "-- Private local iPeel camera roll. Never publish.\nlocal _,P=...\nP.LocalPhotos={\n"
ROW = re.compile(r'    \{key="([a-f0-9]{32})",ratio=(\d\.\d{6}),stamp="(\d\d:\d\d:\d\d)"\},')
LIMIT = 20


def matching_manifest(data):
    versions = [line.strip() for line in data.splitlines()
                if re.match(rb"^\s*##\s*version\s*:", line, flags=re.I)]
    return versions in ([b"## Version: 1.0.0-rc.1"], [b"## Version: 1.0.0-apps.1"], [b"## Version: 1.0.0-apps.2"], [b"## Version: 1.0.0-apps.3"], [b"## Version: 1.0.0-apps.4"])


def require(ok, why):
    if not ok:
        raise ValueError(why)


def read_index(raw):
    if raw.replace(b"\r\n", b"\n") == (ROOT / "iPeel/LocalPhotos.lua").read_bytes().replace(b"\r\n", b"\n"):
        return []
    data = raw.decode("ascii").replace("\r\n", "\n")
    require(data.startswith(HEADER) and data.endswith("}\n"), "Unrecognized photo index. Keep it for review.")
    rows = data[len(HEADER):-2].splitlines()
    require(len(rows) <= LIMIT and all(ROW.fullmatch(r) for r in rows), "Unexpected photo index entries.")
    return rows


def convert(path):
    match = PATTERN.fullmatch(path.name)
    require(match and path.is_file() and 0 < path.stat().st_size <= 100_000_000, "Select a WoW screenshot.")
    raw = path.read_bytes()
    key = hashlib.sha256(raw).hexdigest()[:32]
    stamp = ":".join(match.groups()[1:])
    query = ["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=width,height",
             "-of", "csv=s=x:p=0", str(path)]
    width, height = map(int, subprocess.check_output(query, timeout=20).decode("ascii").strip().split("x"))
    require(0 < width <= 16384 and 0 < height <= 16384 and .1 <= width / height < 10, "Image dimensions unsupported.")
    w, h = (2048, 1024) if width >= height else (1024, 2048)
    cmd = ["ffmpeg", "-v", "error", "-nostdin", "-i", str(path), "-frames:v", "1", "-vf",
           f"scale={w}:{h}:flags=lanczos,vflip", "-pix_fmt", "bgra", "-f", "rawvideo", "pipe:1"]
    pixels = subprocess.check_output(cmd, timeout=40)
    require(len(pixels) == w*h*4 and path.read_bytes() == raw, "Incomplete or changing capture.")
    row = f'    {{key="{key}",ratio={width/height:.6f},stamp="{stamp}"}},'
    return key, row, struct.pack("<BBB9xHHBB", 0, 0, 2, w, h, 32, 8) + pixels


def write_index(base, photos, game=False):
    base = GUARDS["directory"](base)
    index = base / "LocalPhotos.lua"
    GUARDS["inspect"](index)
    original = index.read_bytes()
    rows = read_index(original)
    folder = GUARDS["directory"](base / "Media") / "Local"
    GUARDS["inspect"](folder)
    require(0 < len(photos) <= LIMIT, "Choose between one and twenty photos.")
    for source in photos:
        GUARDS["inspect"](source)
        key, row, data = convert(source)
        if game:
            GUARDS["closed"]()
        folder.mkdir(exist_ok=True)
        dest = folder / (key+".tga")
        if GUARDS["inspect"](dest) is None:
            GUARDS["exclusive"](dest, data)
        require(dest.read_bytes() == data, "A local texture differs. Keep both versions for review.")
        rows = [row] + [r for r in rows if ROW.fullmatch(r)[1] != key]
    payload = (HEADER + "\n".join(rows[:LIMIT]) + "\n}\n").encode("ascii")
    require(read_index(payload) == rows[:LIMIT], "Photo index verification failed.")
    if game:
        GUARDS["closed"]()
    pending = None
    try:
        with tempfile.NamedTemporaryFile(dir=base, delete=False) as temp:
            pending = Path(temp.name)
            temp.write(payload)
        if game:
            GUARDS["closed"]()
        require(index.read_bytes() == original and pending.read_bytes() == payload, "Index changed during import.")
        os.replace(pending, index)
        pending = None
    finally:
        if pending is not None:
            pending.unlink(missing_ok=True)
    require(index.read_bytes() == payload, "Photo index readback failed.")
    return len(rows[:LIMIT])


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("client", type=Path, help="Path to _forever_")
    parser.add_argument("files", nargs="+", help="Exact filenames inside Screenshots, oldest first")
    parser.add_argument("--apply", action="store_true", help="Import into the installed iPeel while WoW is closed")
    args = parser.parse_args()
    root = GUARDS["directory"](args.client.absolute())
    require(root.name == "_forever_", "Choose the Forever installation.")
    base = GUARDS["directory"](root/"Screenshots")
    game = GUARDS["directory"](GUARDS["directory"](GUARDS["directory"](root/"Interface")/"AddOns")/"iPeel")
    require(matching_manifest((game/"iPeel.toc").read_bytes()), "This helper requires iPeel 1.0.0-rc.1, 1.0.0-apps.1, 1.0.0-apps.2, 1.0.0-apps.3 or 1.0.0-apps.4.")
    require(0 < len(args.files) <= LIMIT and all(PATTERN.fullmatch(f) for f in args.files), "Choose 1 to 20 exact screenshot filenames.")
    selected = [base/name for name in args.files]
    for source in selected:
        GUARDS["inspect"](source)
        require(source.is_file(), "A selected image is missing.")
    if not args.apply:
        print("Preview only.", len(selected), "selected. The roll displays the last 20 imports.")
        return
    GUARDS["closed"]()
    size = write_index(game, selected, True)
    print("Verified", size, "private tiles. Launch Forever and open Photos.")


if __name__ == "__main__":
    main()
