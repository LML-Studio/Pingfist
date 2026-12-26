"""Build an offline developer test kit from a single committed revision."""
import hashlib
import re
import subprocess
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PREFIX = "Pingfist/"
PUBLIC_CUE = "tools/assets/Knockout.ogg"
CUE_DIGEST = "13c1d986864a48755568692c3388329dd7eaba4177cf4b4fc10aa5ba0b8c78d9"


def git(*args):
    return subprocess.check_output(["git", *args], cwd=ROOT)


def require(condition, message):
    if not condition:
        raise ValueError(message)


def build():
    sha = git("rev-parse", "HEAD").decode().strip()
    # Only allow the manifest, its code and the reviewed media inventory.
    # Never walk an installation or the worktree, even for optional audio.
    def blob(path):
        return git("show", f"{sha}:{path}")

    toc = blob(PREFIX + "Pingfist.toc").decode("utf-8-sig")
    version = re.search(r"^## Version: ([\w.-]+)$", toc, re.M)[1]
    modules = re.findall(r"^\w+\.lua$", toc, re.M)
    require(len(modules) == 17, "Review module inventory")
    textures = "Alive Edge Call Hot KO0 KO1 KO2 Key Keys Logo Moves Plate Portrait Sites Sky Speech Heat".split()
    textures.extend("Dash" + part for part in "Frame Pane Tab Selected Flash Gauge Ring Glyphs Slices Heroes".split())
    textures.extend(code + faction for code in ("AB", "AV", "DS", "WSG") for faction in ("", "A", "H"))
    sounds = "Blocked Call Cleanse Mend Shield TapA TapB TapC Focus Double Surge".split()
    sounds.extend([name + "Soft" for name in sounds + ["KO"]])
    media = [f"{name}.tga" for name in textures] + [f"{name}.ogg" for name in sounds]
    media += ["BarlowCondensed-Bold.ttf", "BarlowCondensed-OFL.txt"]
    files = {PREFIX + name for name in ["Pingfist.toc", "Bindings.xml", *modules]}
    files.update(PREFIX + "Media/" + item for item in media)
    tree = git("ls-tree", "-r", "--name-only", sha, "--", PREFIX).decode().splitlines()
    require(set(tree) == files, f"Review runtime changes: {sorted(set(tree) ^ files)}")
    contents = {path: blob(path) for path in files}
    cue = blob(PUBLIC_CUE)
    require(cue.startswith(b"OggS") and hashlib.sha256(cue).hexdigest() == CUE_DIGEST,
            "Unrecognized public effect")
    contents[PREFIX + "Media/KO.ogg"] = cue
    # Reserve the same playback slots in the public test kit. Personal
    # recordings never enter Git or this build, even on a developer machine.
    for slot, original in (("Warhorn", "Shield"), ("Charge", "Call")):
        for suffix in (".ogg", "Soft.ogg"):
            contents[PREFIX + "Media/" + slot + suffix] = contents[PREFIX + "Media/" + original + suffix]
    dest = ROOT / "dist" / f"Pingfist-{version}-{sha[:8]}-test.zip"
    dest.parent.mkdir(exist_ok=True)
    with zipfile.ZipFile(dest, "w") as archive:
        for path, data in sorted(contents.items()):
            require(data, path)
            item = zipfile.ZipInfo(path, (1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = 0o100644 << 16
            archive.writestr(item, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    with zipfile.ZipFile(dest) as archive:
        require(archive.namelist() == sorted(contents), "Unexpected archive layout")
        for name, expected in contents.items():
            require(archive.read(name) == expected, name)
    print(f"{dest.name} · {len(contents)} files · studio effects only")
    print("SHA256", hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == "__main__":
    build()
