"""iPeel Camera Roll, a local Windows picker. Double-click with Python 3.10+."""
from pathlib import Path
import runpy
import shutil
from datetime import datetime

kit = Path(__file__).resolve().parent
importer = runpy.run_path(str(kit / "import-photos.py"))
guards = importer["GUARDS"]
require = importer["require"]


def selection(paths):
    files = [Path(p).absolute() for p in paths]
    require(1 <= len(files) <= importer["LIMIT"], "Pick one to twenty screenshots.")
    photos = guards["directory"](files[0].parent)
    client = guards["directory"](photos.parent)
    require(client.name == "_forever_" and photos.name == "Screenshots",
            "Choose files from the Screenshots folder inside _forever_.")
    for f in files:
        require(f.parent == photos and importer["PATTERN"].fullmatch(f.name),
                "Select original WoWScrnShot files from a single folder.")
        require(guards["inspect"](f) and f.is_file(), "Missing screenshot.")
    game = guards["directory"](guards["directory"](guards["directory"](client / "Interface") / "AddOns") / "iPeel")
    toc = game / "iPeel.toc"
    guards["inspect"](toc)
    require(b"## Version: 0.9.0-beta.4" in toc.read_bytes().splitlines(), "Install the matching iPeel beta first.")
    index = game / "LocalPhotos.lua"
    guards["inspect"](index)
    importer["read_index"](index.read_bytes())
    return game, sorted(files, key=lambda p: p.stat().st_mtime_ns)


def backup(game, dest):
    # Existing textures are immutable. Restoring the old index restores the previous selection.
    index = game / "LocalPhotos.lua"
    guards["inspect"](index)
    raw = index.read_bytes()
    importer["read_index"](raw)
    folder = dest / ("Roll-" + datetime.now().strftime("%Y%m%d-%H%M%S-%f"))
    folder.mkdir(parents=True, exist_ok=False)
    copy = folder / index.name
    guards["exclusive"](copy, raw)
    require(copy.read_bytes() == raw, "Camera roll backup could not be verified.")
    return folder


def start():
    import tkinter as tk
    from tkinter import filedialog, messagebox
    root = tk.Tk()
    root.withdraw()
    root.title("iPeel Camera Roll")
    try:
        paths = filedialog.askopenfilenames(parent=root, title="iPeel  /  Pick up to 20 from _forever_ / Screenshots",
             filetypes=[("WoW screenshots", "WoWScrnShot_*.jpg WoWScrnShot_*.jpeg WoWScrnShot_*.png WoWScrnShot_*.tga")])
        if not paths:
            return
        game, files = selection(paths)
        require(shutil.which("ffprobe") and shutil.which("ffmpeg"), "Install FFmpeg with ffprobe and put both on PATH.")
        message = ("Add " + str(len(files)) + " pictures to Photos on this installation?\n\n"
                   "All your characters will see the newest 20 imports. Originals stay in Screenshots. "
                   "Nothing gets uploaded.\n\nClose World of Warcraft first. A copy of your old photo index goes to "
                   "iPeel Camera Rolls in your user folder.\n\n" + "\n".join(p.name for p in files))
        if not messagebox.askokcancel("iPeel  /  Local import", message, parent=root):
            return
        guards["closed"]()
        folder = backup(game, Path.home() / "iPeel Camera Rolls")
        n = importer["write_index"](game, files, True)
        messagebox.showinfo("iPeel  /  Ready", f"{n} photos on the roll. Open Photos on your next login.\n\nPrevious index in {folder}", parent=root)
    except (OSError, ValueError, RuntimeError, guards["Refused"], importer["subprocess"].SubprocessError) as err:
        messagebox.showerror("iPeel  /  Could not finish", str(err)[:380], parent=root)
    finally:
        root.destroy()


if __name__ == "__main__":
    start()
