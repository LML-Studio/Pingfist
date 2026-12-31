"""SpotiFight Studio transaction, player ZIP and manifest fixtures. No installed game."""
import hashlib
import os
from pathlib import Path
import shutil
import subprocess
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch
from zipfile import ZipFile

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "tools/SpotiFight"))
import build_studio
import studio


TOC = "## Interface: 16001\n## Version: 1.0.0-rc.1\nLocalMusic.lua\nMusic.lua\n"
CHILL = ("Chill",)
BATTLE = ("Battle",)


def fixture_convert(source, output):
    output.write_bytes(b"fixture " + source.read_bytes())
    return 1.25, {}


class ImportTests(unittest.TestCase):
    def setUp(self):
        tmp = tempfile.TemporaryDirectory()
        self.addCleanup(tmp.cleanup)
        self.root = Path(tmp.name)
        self.folder = self.root / "Studio"
        for kind in studio.KINDS:
            (self.folder / kind).mkdir(parents=True)
        self.client = self.root / "_forever_"
        self.base = self.client / "Interface/AddOns/iPeel"
        self.audio = self.base / "Media/LocalMusic"
        self.index = self.base / "LocalMusic.lua"
        (self.base / "Media").mkdir(parents=True)
        (self.client / "Wow.exe").write_bytes(b"fixture")
        (self.base / "Music.lua").write_bytes(b"-- fixture")
        self.toc = self.base / "iPeel.toc"
        self.toc.write_text(TOC, encoding="utf-8")
        self.index.write_bytes(studio.EMPTY)
        self.backups = self.root / "Backups"
        self.chill = self.folder / "Chill/Café - Island - Morning.WAV"
        self.chill.write_bytes(b"chill")
        self.battle = self.folder / "Battle/Action.mid"
        self.battle.write_bytes(b"battle")
        self.guard = self.mock("closed")
        self.mock("BACKUPS", self.backups)
        self.convert = self.mock("convert", side_effect=fixture_convert)

    def mock(self, name, *args, **kwargs):
        p = patch.object(studio, name, *args, **kwargs)
        self.addCleanup(p.stop)
        return p.start()

    def run_import(self, kinds=studio.KINDS, progress=lambda _: None, files=None):
        files = studio.scan(self.folder, kinds) if files is None else files
        return studio.import_tracks(self.client, self.folder, kinds, files, progress)

    def test_linked_playlists_and_dungeon(self):
        def linked(kind, file):
            return studio.Track(kind, "Room  One", "Test", kind, file, 4.123456, "SMBHUD")
        key = "a" * 24
        world = linked("OpenWorld", f"Openworld/t_{key}_q4_v3.ogg")
        boss = linked("Boss", f"Boss/t_{key}_q4_v3.ogg")
        instance = linked("Dungeon", f"Dungeon/t_{key}_q4_v3.ogg")
        win = linked("Fanfare", "Fanfare/Fanfare_23_123456789abc.ogg")
        initial = [world, boss, instance, win]
        data = studio.HEADER + "\n" + "\n".join(t.row() for t in initial) + "\n}\n"
        self.index.write_bytes(data.encode())
        self.assertEqual(studio.read_index(data.encode()), initial)
        for fake in (data.replace("Openworld/", "../"), data.replace("Dungeon/", "Boss/"),
                     data.replace("_23_", "_24_"), data.replace("SMBHUD", "Unknown"),
                     data.replace("One", "One|T"), data.replace("One", 'One"} dofile("a")')):
            with self.assertRaises(ValueError):
                studio.read_index(fake.encode())
        (self.folder / "Dungeon/Room.wav").write_bytes(b"room")
        with self.assertRaisesRegex(ValueError, "Update iPeel"):
            self.run_import(("Dungeon",))
        (self.base / "Music.lua").write_bytes(b"-- mixes.Dungeon")
        self.run_import(("Dungeon",))
        tracks = studio.read_index(self.index.read_bytes())
        self.assertEqual((tracks[0], tracks[1], tracks[3]), (world, boss, win))
        self.assertEqual((tracks[2].kind, tracks[2].source), ("Dungeon", ""))
        self.run_import(CHILL)
        self.run_import(BATTLE)
        tracks = studio.read_index(self.index.read_bytes())
        self.assertEqual([t.kind for t in tracks], ["Chill", "Battle", "Dungeon", "Fanfare"])
        self.assertEqual(tracks[-1], win)

    def test_selection_replacement_and_backup(self):
        (self.folder / "Chill/private.txt").write_bytes(b"skip")
        (self.folder / "Chill/nested").mkdir()
        (self.folder / "Chill/nested/skip.mp3").write_bytes(b"skip")
        self.assertEqual(studio.scan(self.folder, studio.KINDS), [self.chill, self.battle])
        saved = self.run_import()
        self.assertEqual((saved / "LocalMusic.lua").read_bytes(), studio.EMPTY)
        previous = self.index.read_bytes()
        first, second = studio.read_index(previous)
        self.assertEqual((first.title, first.artist, first.album), ("Morning", "Café", "Island"))
        self.assertEqual((second.title, second.artist, second.album), ("Action", "Local artist", "Local music"))
        self.assertEqual((first.kind, second.kind), ("Chill", "Battle"))
        self.assertRegex(first.file, r"^Chill/[a-f0-9]{32}\.ogg$")
        self.assertEqual(first.duration, 1.25)
        self.assertEqual(self.chill.read_bytes(), b"chill")
        self.chill.rename(self.root / "moved.wav")
        self.battle.write_bytes(b"new clip")
        again = self.run_import()
        self.assertEqual((again / "LocalMusic.lua").read_bytes(), previous)
        replacement = studio.read_index(self.index.read_bytes())
        self.assertEqual(replacement[0], first)
        self.assertNotEqual(replacement[1].file, second.file)
        self.assertEqual((self.audio / second.file).read_bytes(), b"fixture battle")
        self.run_import(BATTLE)
        self.assertEqual(len(list(self.audio.rglob("*.ogg"))), 3)
        self.assertGreaterEqual(self.guard.call_count, 6)

    def test_review_drift_and_unsupported_selection(self):
        for kinds in (("..",), ("Fanfare",), ()):
            with self.assertRaises(ValueError):
                self.run_import(kinds)
        paths = studio.scan(self.folder, CHILL)
        (self.folder / "Chill/late.mp3").write_bytes(b"new")
        with self.assertRaisesRegex(ValueError, "selection changed"):
            self.run_import(CHILL, files=paths)
        with self.assertRaisesRegex(ValueError, "input changed"):
            self.run_import(CHILL, lambda _: self.chill.write_bytes(b"different"))
        self.assertFalse(self.audio.exists())
        self.assertFalse(self.backups.exists())

    def test_invalid_client_index_and_running_game(self):
        with self.assertRaises(ValueError):
            studio.verify_client(self.folder)
        for toc in (TOC.replace("16001", "120105"), TOC.replace("rc.1", "beta.4"),
                    TOC.replace("LocalMusic.lua", ""), TOC + "## version: test\n"):
            self.toc.write_text(toc, encoding="utf-8")
            with self.assertRaises(ValueError):
                self.run_import()
        self.toc.write_text(TOC, encoding="utf-8")
        self.index.write_bytes(studio.EMPTY + b"return 1\n")
        with self.assertRaisesRegex(ValueError, "Unknown LocalMusic"):
            self.run_import()
        self.index.write_bytes(studio.EMPTY)
        self.guard.side_effect = ValueError("WoW open")
        with self.assertRaisesRegex(ValueError, "WoW open"):
            self.run_import()
        self.convert.assert_not_called()
        self.assertFalse(self.audio.exists())

    def test_links_git_and_foreign_files(self):
        duplicate = self.chill.parent / "linked.mp3"
        try:
            os.link(self.chill, duplicate)
        except PermissionError:
            # Sandboxes can deny link creation. Exercise the same stat guard.
            linked = SimpleNamespace(st_mode=self.chill.stat().st_mode, st_nlink=2)
            with patch.object(studio, "inspect", return_value=linked), self.assertRaisesRegex(ValueError, "unlinked"):
                studio.ordinary(self.chill)
        else:
            with self.assertRaisesRegex(ValueError, "unlinked"):
                self.run_import()
            duplicate.unlink()
        for path in (self.folder / "Chill", self.base, self.base / "Media", self.audio,
                     self.audio / "Chill", self.backups):
            repo = path / ".git"
            repo.mkdir(parents=True)
            with self.subTest(path=path.name), self.assertRaisesRegex(ValueError, "source control"):
                self.run_import()
            repo.rmdir()
        self.assertEqual(self.index.read_bytes(), studio.EMPTY)
        self.assertFalse(list(self.audio.rglob("*.ogg")))

    def test_corrupt_or_duplicate_input_and_limits(self):
        (self.chill.parent / "copy.wav").write_bytes(self.chill.read_bytes())
        with self.assertRaisesRegex(ValueError, "Duplicate"):
            self.run_import()
        with patch.object(studio, "MAX_TRACKS", 2), self.assertRaisesRegex(ValueError, "100 tracks"):
            self.run_import()
        self.convert.side_effect = ValueError("Damaged file")
        with self.assertRaisesRegex(ValueError, "Damaged file"):
            self.run_import()
        self.assertEqual(self.index.read_bytes(), studio.EMPTY)
        self.assertFalse(self.backups.exists())
        self.assertFalse(self.audio.exists())

    def test_no_overwrite_when_file_differs_or_game_reopens(self):
        audio = self.audio / "Chill"
        audio.mkdir(parents=True)
        dest = audio / (hashlib.sha256(b"fixture chill").hexdigest()[:32] + ".ogg")
        dest.write_bytes(b"unknown")
        with self.assertRaisesRegex(ValueError, "differs"):
            self.run_import(CHILL)
        self.assertEqual(dest.read_bytes(), b"unknown")
        self.guard.side_effect = [None, None, ValueError("Game reopened")]
        with self.assertRaisesRegex(ValueError, "Game reopened"):
            self.run_import(BATTLE)
        self.assertEqual(self.index.read_bytes(), studio.EMPTY)
        self.assertFalse(list(self.base.rglob("tmp*")))

    def test_concurrent_index_and_retained_audio_changes(self):
        self.run_import(CHILL)
        before = self.index.read_bytes()
        with self.assertRaisesRegex(ValueError, "changed"):
            self.run_import(BATTLE, lambda _: self.index.write_bytes(studio.EMPTY))
        self.assertEqual(self.index.read_bytes(), studio.EMPTY)
        self.index.write_bytes(before)
        original = self.audio / studio.read_index(before)[0].file
        with self.assertRaisesRegex(ValueError, "changed"):
            self.run_import(BATTLE, lambda _: original.write_bytes(b"other"))
        self.assertEqual(self.index.read_bytes(), before)
        self.assertEqual(original.read_bytes(), b"other")

    def test_interrupted_copy_and_index_switch(self):
        with patch.object(studio, "digest", side_effect=[hashlib.sha256(b"fixture chill").hexdigest(),
                                                        OSError("Read error")]):
            with self.assertRaisesRegex(OSError, "Read error"):
                self.run_import(CHILL)
        self.assertFalse(list(self.audio.rglob("*.ogg")))
        with patch.object(os, "replace", side_effect=OSError("Locked")), self.assertRaisesRegex(OSError, "Locked"):
            self.run_import(CHILL)
        self.assertEqual(self.index.read_bytes(), studio.EMPTY)
        self.assertFalse(list(self.base.rglob("tmp*")))
        self.run_import(CHILL)
        self.assertEqual(len(studio.read_index(self.index.read_bytes())), 1)

    def test_inert_metadata_and_strict_private_rows(self):
        tags = {"artist": 'Fake"; print("bad") --', "title": "日|本\x00\n  text\\", "album": "🏝" * 200}
        labels = studio.metadata(self.chill, tags)
        self.assertEqual(labels, (tags["title"].replace("|", " ").replace("\x00\n  ", " "),
                                  tags["artist"], "🏝" * 100))
        row = studio.Track("Chill", *labels, "Chill/" + "f" * 32 + ".ogg", 1.0)
        data = studio.HEADER + "\n" + row.row() + "\n}\n"
        self.assertEqual(studio.read_index(data.replace("\n", "\r\n").encode()), [row])
        for invalid in (data + "return 1", data.replace("Chill/", "../"), data.replace("Chill/", "Battle/"),
                        data.replace("1.000", "0.499"), data.replace("1.000", "600.001"),
                        data.replace("text", "|T"), data.replace("text", '"; print(0) --')):
            with self.assertRaises(ValueError):
                studio.read_index(invalid.encode())


class Distribution(unittest.TestCase):
    @unittest.skipUnless(os.name == "nt", "Windows double-click launchers")
    def test_packaged_launchers_from_a_path_with_spaces(self):
        with tempfile.TemporaryDirectory() as tmp:
            dest = Path(tmp) / "studio.zip"
            build_studio.build(dest)
            with ZipFile(dest) as z:
                z.extractall(Path(tmp) / "Studio & test")
            home = Path(tmp) / "Studio & test/SpotiFight"
            # Leave the three launchers unmodified. Capture their actual Python
            # arguments and import the packaged modules without starting a GUI.
            probe = home / "SpotiFight Studio.pyw"
            probe.write_text("import sys\nfrom pathlib import Path\n"
                             "sys.path.insert(0, str(Path(__file__).resolve().parent))\n"
                             "import studio\nassert sys.argv[1] in studio.KINDS\n"
                             "Path('selection.txt').write_text(sys.argv[1], encoding='ascii')\n",
                             encoding="utf-8")
            for kind in studio.KINDS:
                subprocess.run([os.environ["COMSPEC"], "/d", "/c", f"Import {kind}.cmd"],
                               cwd=home / kind, timeout=20, check=True, stdin=subprocess.DEVNULL,
                               capture_output=True, creationflags=subprocess.CREATE_NO_WINDOW)
                self.assertEqual((home / "selection.txt").read_text(encoding="ascii"), kind)
            self.assertFalse((home / "__pycache__").exists())

    @unittest.skipUnless(os.name == "nt", "Windows process list")
    def test_closure_check_distinguishes_game_from_launchers_and_fails_closed(self):
        with patch.object(studio.subprocess, "run") as run:
            for client in studio.CLIENTS:
                run.return_value.stdout = f'"{client.upper()}","123","Console","1","42 K"\n'.encode()
                with self.assertRaisesRegex(ValueError, "Close all"):
                    studio.closed()
            run.return_value.stdout = b'"WowUp.exe","123","Console","1","42 K"\n'
            studio.closed()
            self.assertIn("tasklist.exe", run.call_args.args[0][0])
            for bad in (b"", b"ERROR: list unavailable", b'"unknown","not a pid","x","y","z"'):
                run.return_value.stdout = bad
                with self.assertRaisesRegex(ValueError, "verify"):
                    studio.closed()

    def test_public_assets_and_index(self):
        addon = ROOT / "iPeel"
        self.assertEqual((addon / "LocalMusic.lua").read_bytes().replace(b"\r\n", b"\n"), studio.EMPTY)
        self.assertFalse((addon / "Media/LocalMusic").exists())
        folder = addon / "Media/Music"
        self.assertEqual(sorted(p.name for p in folder.iterdir()), sorted(k + ".ogg" for k in ("Chill", "Battle", "Fanfare")))
        for kind, frames in zip(("Chill", "Battle", "Fanfare"), (1058400, 882000, 211680)):
            data = (folder / (kind + ".ogg")).read_bytes()
            self.assertEqual(data[28:40], b"\x01vorbis\0\0\0\0\x02")
            self.assertEqual(int.from_bytes(data[40:44], "little"), 44100)
            last = data.rindex(b"OggS\x00")
            self.assertEqual(int.from_bytes(data[last+6:last+14], "little"), frames)

    def test_private_inputs_cannot_enter_archive(self):
        with tempfile.TemporaryDirectory() as tmp:
            folder = Path(tmp)
            for name in build_studio.PUBLIC_FILES:
                shutil.copyfile(build_studio.ROOT / name, folder / name)
            for name in ("Chill/song.wav", "Battle/old.MP3", "Fanfare/score.mid", "private/old.ogg",
                         "LocalMusic.lua", "personal.py", "tokens.txt", "Chill/Import Chill.cmd"):
                path = folder / name
                path.parent.mkdir(exist_ok=True)
                path.write_bytes(b"NO PERSONAL DATA")
            destination = folder / "Studio.zip"
            with patch.object(build_studio, "ROOT", folder):
                build_studio.build(destination)
                with self.assertRaises(FileExistsError):
                    build_studio.build(destination)
            with ZipFile(destination) as z:
                self.assertEqual(len(z.namelist()), 9)
                for name in z.namelist():
                    self.assertNotIn(b"NO PERSONAL DATA", z.read(name))
                for kind in studio.KINDS:
                    cmd = z.read(f"SpotiFight/{kind}/Import {kind}.cmd")
                    self.assertIn(f'"SpotiFight Studio.pyw" {kind}\r\n'.encode(), cmd)


if __name__ == "__main__":
    unittest.main()
