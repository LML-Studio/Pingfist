"""Import player-selected local music into one closed Forever installation."""
import csv
from dataclasses import dataclass
from datetime import datetime
import hashlib
import json
import os
from pathlib import Path
import re
import stat
import subprocess
from tempfile import NamedTemporaryFile, TemporaryDirectory
from time import monotonic
from typing import Callable
import unicodedata

from encode_audio import convert

KINDS = ("Chill", "Battle", "Dungeon", "Fanfare")
FORMATS = {".wav", ".mp3", ".ogg", ".mid", ".midi"}
BACKUPS = Path.home() / "SpotiFight Backups"
MAX_TRACKS = 100
MAX_BYTES = 256 * 1024 * 1024
CLIENTS = {"wow.exe", "wowb.exe", "wowt.exe", "wowclassic.exe", "wowclassict.exe",
           "wowclassicb.exe", "wowf.exe", "wow-64.exe", "wowclassic-64.exe"}
HEADER = "local _,P=...\nP.localMusic={"
EMPTY = (HEADER + "}\n").encode()
TEXT = r'("(?:[^"\\\x00-\x1f|]|\\["\\]){1,200}")'
ROW = re.compile(
    r'    \{kind="(Chill|Battle|Dungeon|Fanfare)",title=' + TEXT + ',artist=' + TEXT + ',album=' + TEXT +
    r',file="(\1/[0-9a-f]{32}\.ogg)",duration=([0-9]{1,3}\.[0-9]{3})\},'
)


# Local references stay outside the addon's audio tree. Parse them as data only.
LIBRARY_ROW = re.compile(
    r'    \{kind="(Boss|OpenWorld|Dungeon|Fanfare)",source="SMBHUD",file="'
    r'((?:Boss|Openworld|Dungeon)/t_[0-9a-f]{24}_q4_v3\.ogg|Fanfare/Fanfare_(?:0[1-9]|1[0-9]|2[0-3])_[0-9a-f]{12}\.ogg)",'
    'title=' + TEXT + ',artist=' + TEXT + ',album=' + TEXT + r',duration=([0-9]{1,3}\.[0-9]{6})\},'
)


def require(ok, message):
    if not ok:
        raise ValueError(message)


def inspect(path):
    try:
        info = path.lstat()
    except FileNotFoundError:
        return None
    require(not stat.S_ISLNK(info.st_mode)
            and not getattr(info, "st_file_attributes", 0) & stat.FILE_ATTRIBUTE_REPARSE_POINT,
            "Use local files and folders without links or redirects.")
    return info


def directory(path: Path) -> Path:
    path = path.absolute()
    require(".." not in path.parts and not path.drive.startswith("\\\\"), "Choose a local folder.")
    for part in (*reversed(path.parents), path):
        info = inspect(part)
        require(info and stat.S_ISDIR(info.st_mode), f"Missing folder: {part.name}. Extract the entire ZIP.")
    return path


def private_folder(path):
    for part in (path, *path.parents):
        require(not (part / ".git").exists(), "Extract Studio and keep music outside source control.")


def ordinary(path, max_bytes=MAX_BYTES):
    info = inspect(path)
    require(info and stat.S_ISREG(info.st_mode) and info.st_nlink == 1,
            f"Expected an ordinary, unlinked file: {path.name}")
    require(0 < info.st_size <= max_bytes, f"Empty or oversized file: {path.name}")
    return info.st_dev, info.st_ino, info.st_size, info.st_mtime_ns


def closed():
    require(os.name == "nt", "Import requires Windows to verify that WoW is closed.")
    tool = Path(os.environ["SystemRoot"]) / "System32" / "tasklist.exe"
    try:
        result = subprocess.run([str(tool), "/FO", "CSV", "/NH"], check=True, capture_output=True,
                                creationflags=subprocess.CREATE_NO_WINDOW, timeout=15)
        rows = list(csv.reader(result.stdout.decode("oem", "replace").splitlines(), strict=True))
    except (OSError, csv.Error, subprocess.SubprocessError) as exc:
        raise RuntimeError("Could not verify that WoW is closed.") from exc
    require(rows and all(len(row) == 5 and row[1].isdigit() for row in rows),
            "Could not verify running applications.")
    require(not any(row[0].casefold() in CLIENTS for row in rows),
            "Close all World of Warcraft clients before importing.")


def scan(folder: Path, kinds: tuple[str, ...]) -> list[Path]:
    require(kinds and set(kinds) <= set(KINDS), "Choose Chill, Battle, Dungeon or Fanfare.")
    folder = directory(folder)
    files = []
    for kind in KINDS:
        if kind in kinds:
            for path in sorted(directory(folder / kind).iterdir(), key=lambda p: p.name.casefold()):
                if path.suffix.casefold() in FORMATS:
                    ordinary(path)
                    files.append(path)
    return files


def clean(text):
    # Strip formatting commands, line separators and invisible control characters.
    text = unicodedata.normalize("NFC", text).replace(chr(0x2014), "-")
    text = "".join(" " if c == "|" or unicodedata.category(c).startswith("C") else c for c in text)
    return " ".join(text.split())[:100].strip()


def metadata(path, tags):
    parts = path.stem.split(" - ", 2)
    title = parts[-1]
    artist = parts[0] if len(parts) > 1 else ""
    album = parts[1] if len(parts) == 3 else ""
    return tuple(clean(tags.get(key, "")) or clean(name) or fallback for key, name, fallback in (
        ("title", title, "Untitled"), ("artist", artist, "Local artist"), ("album", album, "Local music")))


@dataclass(frozen=True)
class Track:
    kind: str
    title: str
    artist: str
    album: str
    file: str
    duration: float
    source: str = ""

    @property
    def playlist(self):
        return {"OpenWorld": "Chill", "Boss": "Battle"}.get(self.kind, self.kind)

    def row(self):
        title, artist, album = (json.dumps(s, ensure_ascii=False) for s in (self.title, self.artist, self.album))
        if self.source == "SMBHUD":
            return (f'    {{kind="{self.kind}",source="SMBHUD",file="{self.file}",title={title},'
                    f'artist={artist},album={album},duration={self.duration:.6f}}},')
        return (f'    {{kind="{self.kind}",title={title},artist={artist},album={album},'
                f'file="{self.file}",duration={self.duration:.3f}}},')


def read_index(raw):
    """Parse only the exact data rows Studio writes. Never load or execute Lua."""
    raw = raw.replace(b"\r\n", b"\n")
    if raw == EMPTY:
        return []
    invalid = "Unknown LocalMusic.lua format. Keep a private copy and check the installed version."
    lines = raw.decode("utf-8").split("\n")
    require(lines[:2] == HEADER.splitlines() and lines[-2:] == ["}", ""]
            and 1 <= len(lines) - 4 <= MAX_TRACKS, invalid)
    tracks = []
    for line in lines[2:-2]:
        match = ROW.fullmatch(line)
        if match:
            kind, title, artist, album, file, seconds = match.groups()
            source = ""
        else:
            match = LIBRARY_ROW.fullmatch(line)
            require(match, invalid)
            kind, file, title, artist, album, seconds = match.groups()
            require(file.split("/")[0] == ("Openworld" if kind == "OpenWorld" else kind), invalid)
            source = "SMBHUD"
        labels = [json.loads(s) for s in (title, artist, album)]
        # A library tag may contain repeated spaces. Preserve those bytes across imports.
        require(all(s and len(s) <= 100 and clean(s) == (re.sub(" +", " ", s) if source else s)
                    for s in labels), invalid)
        track = Track(kind, *labels, file, float(seconds), source)
        require(0.5 <= track.duration <= 600 and track.row() == line, invalid)
        tracks.append(track)
    require(len({t.file for t in tracks}) == len(tracks), invalid)
    return tracks


def index_bytes(base):
    path = base / "LocalMusic.lua"
    ordinary(path, 256 * 1024)
    return path.read_bytes()


def verify_client(client: Path) -> Path:
    client = directory(client)
    require(client.name.casefold() == "_forever_", "Select the _forever_ game folder.")
    ordinary(client / "Wow.exe", 1024 ** 3)
    base = directory(client / "Interface" / "AddOns" / "iPeel")
    private_folder(base)
    private_folder(directory(base / "Media"))
    toc = base / "iPeel.toc"
    ordinary(toc, 64 * 1024)
    lines = toc.read_text(encoding="utf-8-sig").splitlines()
    versions = [line.strip() for line in lines if re.match(r"^\s*##\s*version\s*:", line, re.I)]
    require(versions in (["## Version: 1.0.0-rc.1"], ["## Version: 1.0.0-apps.1"], ["## Version: 1.0.0-apps.2"], ["## Version: 1.0.0-apps.3"], ["## Version: 1.0.0-apps.4"]) and "## Interface: 16001" in lines
            and lines.count("LocalMusic.lua") == lines.count("Music.lua") == 1
            and lines.index("LocalMusic.lua") < lines.index("Music.lua"),
            "Install iPeel 1.0.0-rc.1, 1.0.0-apps.1, 1.0.0-apps.2, 1.0.0-apps.3 or 1.0.0-apps.4 with SpotiFight for Forever first.")
    ordinary(base / "Music.lua", 2 * 1024 * 1024)
    read_index(index_bytes(base))
    return base


def digest(path):
    ordinary(path)
    h = hashlib.sha256()
    with path.open("rb") as stream:
        for block in iter(lambda: stream.read(1024 * 1024), b""):
            h.update(block)
    return h.hexdigest()


def backup(raw, client):
    require(not BACKUPS.is_relative_to(client), "Keep backups outside WoW.")
    directory(BACKUPS.parent)
    inspect(BACKUPS)
    private_folder(BACKUPS)
    BACKUPS.mkdir(exist_ok=True)
    folder = directory(BACKUPS) / datetime.now().strftime("%Y%m%d-%H%M%S-%f")
    folder.mkdir()
    copy = folder / "LocalMusic.lua"
    with copy.open("xb") as stream:
        stream.write(raw)
    require(copy.read_bytes() == raw, "Backup verification failed. No changes applied.")
    return folder


def install_audio(root, track, source, checksum):
    # Keep files named by content. The previous index remains usable throughout.
    for parent in (root, root / track.kind):
        parent.mkdir(exist_ok=True)
        private_folder(directory(parent))
    dest = root / track.file
    if inspect(dest) is None:
        output = NamedTemporaryFile(dir=dest.parent, delete=False)
        pending = Path(output.name)
        try:
            with output, source.open("rb") as stream:
                for block in iter(lambda: stream.read(1024 * 1024), b""):
                    output.write(block)
            require(digest(pending) == checksum, "Incomplete audio copy. Check available disk space.")
            if os.name == "nt":
                pending.rename(dest)  # Windows rename refuses an existing destination.
            else:
                os.link(pending, dest)  # Same no-overwrite guarantee for POSIX fixture runs.
        finally:
            pending.unlink(missing_ok=True)
    require(digest(dest) == checksum, f"Local audio differs. Keep the original for review: {dest.name}")


def replace_index(base, original, payload):
    path = base / "LocalMusic.lua"
    output = NamedTemporaryFile(dir=base, delete=False)
    pending = Path(output.name)
    try:
        with output:
            output.write(payload)
        closed()
        require(pending.read_bytes() == payload and index_bytes(base) == original,
                "The music index changed during import. Review the library before retrying.")
        os.replace(pending, path)
        require(index_bytes(base) == payload, "Index readback failed. Check the backup before launching WoW.")
    finally:
        pending.unlink(missing_ok=True)


def verify_audio(root, tracks):
    for track in tracks:
        if track.source:
            continue
        private_folder(directory(root / track.kind))
        require(digest(root / track.file)[:32] == Path(track.file).stem,
                f"Reimport {track.kind} too. Its existing audio has changed.")


def import_tracks(client: Path, folder: Path, kinds: tuple[str, ...], files: list[Path],
                  progress: Callable[[str], None]) -> Path:
    """Convert the reviewed selection first, then switch one private manifest."""
    client, folder = directory(client), directory(folder)
    private_folder(folder)
    require(not folder.is_relative_to(client), "Extract Studio outside WoW.")
    base = verify_client(client)
    require(files and files == scan(folder, kinds), "The selection changed. Review the folders again.")
    original = index_bytes(base)
    selected = {p.parent.name for p in files}
    for kind in selected:
        private_folder(directory(folder / kind))
    if "Dungeon" in selected:
        require(b"mixes.Dungeon" in (base / "Music.lua").read_bytes(),
                "Update iPeel to a version with Dungeon playback first.")
    tracks = [t for t in read_index(original) if t.playlist not in selected]
    require(len(files) + len(tracks) <= MAX_TRACKS, "Keep up to 100 tracks across the four playlists.")
    snapshots = {p: ordinary(p) for p in files}
    root = base / "Media" / "LocalMusic"
    if inspect(root) is not None:
        private_folder(directory(root))
        for kind in selected:
            if inspect(root / kind) is not None:
                private_folder(directory(root / kind))
    verify_audio(root, tracks)
    closed()
    with TemporaryDirectory(prefix="SpotiFight-") as work:
        staged = {}
        for i, path in enumerate(files, 1):
            progress(f"Converting {i} of {len(files)}  /  {path.name}")
            output = Path(work) / f"{i}.ogg"
            try:
                seconds, tags = convert(path, output)
            except (ValueError, RuntimeError, OSError) as exc:
                raise ValueError(f"{path.name}\n{exc}") from exc
            checksum = digest(output)
            kind = path.parent.name
            file = f"{kind}/{checksum[:32]}.ogg"
            require(file not in staged, f"Duplicate audio in {kind}. Keep one copy of {path.name}.")
            tracks.append(Track(kind, *metadata(path, tags), file, seconds))
            staged[file] = (output, checksum)
        tracks.sort(key=lambda track: KINDS.index(track.playlist))
        payload = (HEADER + "\n" + "\n".join(t.row() for t in tracks) + "\n}\n").encode()
        require(read_index(payload) == tracks, "Could not verify the playlist.")
        require(files == scan(folder, kinds) and all(ordinary(p) == snapshots[p] for p in files),
                "An input changed. Review the folders again.")
        progress("Backing up your library and verifying audio...")
        closed()
        require(verify_client(client) == base and index_bytes(base) == original,
                "iPeel changed during import. Review the library again.")
        saved = backup(original, client)
        checked = monotonic()
        for track in tracks:
            if track.file in staged:
                if monotonic() - checked >= 1:
                    closed()
                    checked = monotonic()
                install_audio(root, track, *staged[track.file])
        verify_audio(root, tracks)
        closed()
        replace_index(base, original, payload)
    return saved
