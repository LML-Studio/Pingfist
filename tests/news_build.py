"""Offline edition checks use only a disposable source tree and synthetic articles."""
import hashlib
import json
from pathlib import Path
import runpy
import shutil
import stat
import subprocess
import sys
import tempfile
from types import SimpleNamespace
import unittest
from unittest.mock import patch


SCRIPT = Path(__file__).resolve().parents[1] / "tools/news/build.py"
API = runpy.run_path(str(SCRIPT))
BUILD = API["build"]
URL = "https://news.blizzard.com/en-us/article/12345678/example"
STORY = dict(id="stamp", date="2024-02-29", kind="news", art="gate",
             title="A gate opens", body=["First paragraph.", "Second paragraph."], source=URL)
SATIRE = dict(id="fish", date="2024-03-01", kind="satire", art="fish",
              title="Fish on strike", body=["No bites today.", "Worms celebrate."])


class Edition(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name)
        self.folder = self.root / "tools/news/edition"
        self.folder.mkdir(parents=True)
        self.item = self.folder / "issue.json"
        self.output = self.root / "iPeel/Apps/NewsEdition.lua"
        self.output.parent.mkdir(parents=True)

    def put(self, items, path=None):
        (path or self.item).write_bytes(json.dumps(items, ensure_ascii=False).encode())

    def test_stable_order_utf8_and_credits(self):
        other = self.folder / "more"
        other.mkdir()
        local = self.folder / "local"
        local.mkdir()
        self.put([dict(SATIRE, kind="local", id="z-3", art="press")], local / "extra.json")
        self.put([dict(STORY, id="a-1", source="https://www.wowhead.com/forever/news/example-123456")],
                 other / "more.json")
        fr = dict(title="À la une", body=["Le jour se lève.", "La porte s’ouvre."])
        zh = dict(title="新闻", body=["天晴。风起。", "第二段。"])
        story = dict(STORY, translations={"zhCN": zh, "frFR": fr})
        self.put([story, SATIRE])
        digest = BUILD(self.root)
        output = self.output.read_bytes()
        self.assertEqual(digest, hashlib.sha256(output).hexdigest())
        self.assertNotIn(b"\r", output)
        text = output.decode()
        self.assertEqual([line.split('"')[1] for line in text.splitlines() if "{id=" in line],
                         ["fish", "z-3", "a-1", "stamp"])
        self.assertIn('credit="Wowhead"', text)
        self.assertIn('credit="Blizzard"', text)
        self.assertEqual(text.count("credit="), 2)
        self.assertNotIn("https", text)
        self.assertNotIn("source", text)
        self.assertIn('frFR={title="À la une"', text)
        self.assertIn('zhCN={title="新闻"', text)
        # Different file names, JSON ordering, and mapping insertion order.
        self.put([SATIRE, dict(story, translations={"frFR": fr, "zhCN": zh})])
        self.item.rename(self.folder / "renamed.json")
        self.assertEqual(BUILD(self.root, check=True), digest)
        with patch("os.replace", side_effect=AssertionError("Unchanged edition rewritten")):
            self.assertEqual(BUILD(self.root), digest)

    def test_cli_check_is_read_only(self):
        tool = self.folder.parent / "build.py"
        shutil.copyfile(SCRIPT, tool)

        def run(*args):
            return subprocess.run([sys.executable, "-B", str(tool), *args],
                                  cwd=self.root, capture_output=True, timeout=15)

        self.put([STORY])
        self.assertNotEqual(run("--check").returncode, 0)
        self.assertFalse(self.output.exists())
        self.assertEqual(run().returncode, 0)
        self.assertEqual(run("--check").returncode, 0)
        old = self.output.read_bytes()
        self.put([SATIRE])
        self.assertNotEqual(run("--check").returncode, 0)
        self.assertEqual(old, self.output.read_bytes())
        self.assertEqual(run().returncode, 0)
        self.assertNotEqual(old, self.output.read_bytes())
        self.assertNotEqual(run("--output", "../bad").returncode, 0)
        self.assertEqual(run("--check", "--public").returncode, 0)
        local = self.folder / "local"
        local.mkdir()
        self.put([dict(STORY, kind="local", source=None)])  # Dirty input may not bypass --public.
        self.assertNotEqual(run("--public").returncode, 0)
        self.put([STORY])
        self.put([dict(SATIRE, kind="local")], local / "extra.json")
        self.assertNotEqual(run("--public").returncode, 0)
        self.assertEqual(run().returncode, 0)
        self.assertNotEqual(run("--check", "--public").returncode, 0)
        self.assertEqual(run("--check").returncode, 0)

    def test_quoted_data_and_codepoint_limits(self):
        self.put([dict(STORY, title='"]; crash() --', body=['"first"', "é"*106, "abc"]),
                  dict(SATIRE, title="界"*42)])
        BUILD(self.root)
        text = self.output.read_text(encoding="utf-8")
        self.assertIn('title="\\"]; crash() --"', text)
        self.assertIn('body={"\\"first\\""', text)
        self.assertIn('title="' + "界"*42 + '"', text)

    def test_invalid_article_preserves_last_good_edition(self):
        self.put([STORY])
        BUILD(self.root)
        old = self.output.read_bytes()
        for change in (
                dict(kind="fake"), dict(kind="satire"), dict(kind=[]), dict(id="../name"),
                dict(id="a--b"), dict(id="CAPS"), dict(date="2025-02-29"), dict(date="2024-2-1"),
                dict(date="20240201"), dict(art="unknown"), dict(art="../press"), dict(body="a"),
                dict(body=["one"]), dict(body=["a"]*4), dict(body=["yes", ""]), dict(body=["a", "b"*107]),
                dict(title="é"*43), dict(title=" "), dict(title=False), dict(title="no "),
                dict(source=None), dict(extra={}), dict(translations=[]), dict(translations={"xx": {}}),
                dict(translations={"deDE": {"title": "Neu"}}),
                dict(translations={"frFR": dict(title="Un", body=["|cff", "Deux"])})):
            with self.subTest(change=change), self.assertRaises(ValueError):
                self.put([dict(STORY, **change)])
                BUILD(self.root)
            self.assertEqual(old, self.output.read_bytes())

    def test_invalid_links_paths_and_game_markup(self):
        for bad in ("|Hitem:1|h", "|Ttexture|t", "|cffffffff", "|A", "||", "a\\b", "a\x00b",
                    "a\nb", "a\rb", "a\tb", "a\u202eb", "a\u200bb", "a" + chr(8212) + "b",
                    "a\u2028b", "../data", "www.test", "example.com", "https://example",
                    "EXAMPLE.NET/path", "127.0.0.1", "ftp://example", "see //example",
                    "例子.测试", "example．com", "example。com", "example&#46;com", "&#124;Hitem"):
            with self.subTest(copy=bad), self.assertRaises(ValueError):
                self.put([dict(STORY, title=bad)])
                BUILD(self.root)
        for bad in (URL.replace("https:", "http:"), URL.replace(".com", ".com.test"),
                    URL.replace(".com", ".com@another.test"), URL + "#ref", URL + "?track=1",
                    URL + "/../story", URL + "%2F", "https://www.wowhead.com/news/",
                    "https://worldofwarcraft.blizzard.com/en-us/forums/123456",
                    "https://www.wowhead.com/classic/news/other-game-123456"):
            with self.subTest(source=bad), self.assertRaises(ValueError):
                self.put([dict(STORY, source=bad)])
                BUILD(self.root)
        self.assertFalse(self.output.exists())

    def test_json_only_and_strict_schema(self):
        for raw in (b'print("not an edition")',
                    b'[{}]', b'{}', b'[]', b'[null]', b'\xff', b'['*4000 + b']'*4000,
                    b" " * (API["MAX_FILE"]+1)):
            with self.subTest(length=len(raw)), self.assertRaises(ValueError):
                self.item.write_bytes(raw)
                BUILD(self.root)
        self.item.write_bytes(json.dumps([STORY]).replace("A gate opens", "\\ud800").encode())
        with self.assertRaises(ValueError):
            BUILD(self.root)
        self.item.rename(self.item.with_suffix(".lua"))
        with self.assertRaisesRegex(ValueError, "No JSON"):
            BUILD(self.root)

    def test_duplicate_keys_never_override_previous_values(self):
        for fragment in ('"id": "stamp", "id": "override"', '"id": "stamp", "translations": {"frFR":{}, "frFR":{}}'):
            self.item.write_bytes(json.dumps([STORY]).replace('"id": "stamp"', fragment).encode())
            with self.assertRaisesRegex(ValueError, "Duplicate JSON key"):
                BUILD(self.root)

    def test_edition_byte_budget(self):
        for n in range(8):
            raw = json.dumps([dict(STORY, id=f"story-{n}")]).encode()
            (self.folder / f"{n}.json").write_bytes(raw.ljust(API["MAX_FILE"]))
        BUILD(self.root)
        self.put([SATIRE])
        with self.assertRaisesRegex(ValueError, "2 MiB"):
            BUILD(self.root)

    def test_bounds_and_local_separation(self):
        limit = API["MAX_STORIES"]
        self.put([dict(STORY, id=str(i)) for i in range(limit)])
        BUILD(self.root)
        self.put([dict(STORY, id=str(i)) for i in range(limit+1)])
        with self.assertRaisesRegex(ValueError, "48"):
            BUILD(self.root)
        self.put([dict(SATIRE, kind="local")])
        with self.assertRaisesRegex(ValueError, "local"):
            BUILD(self.root)
        self.put([STORY])
        second = self.folder / "second.json"
        self.put([STORY], second)
        with self.assertRaisesRegex(ValueError, "Duplicate article"):
            BUILD(self.root)
        (self.folder / "local").mkdir()
        second.rename(self.folder / "local/second.json")
        with self.assertRaisesRegex(ValueError, "local"):
            BUILD(self.root)
        (self.folder / "local/sub").mkdir()
        with self.assertRaisesRegex(ValueError, "one subdirectory"):
            BUILD(self.root)

    def test_no_redirected_paths_or_foreign_output(self):
        self.put([STORY])
        self.output.write_bytes(b"preserve this file")
        with self.assertRaisesRegex(ValueError, "overwrite"):
            BUILD(self.root)
        self.assertEqual(self.output.read_bytes(), b"preserve this file")
        for mode, attr in ((stat.S_IFLNK, 0), (stat.S_IFDIR, stat.FILE_ATTRIBUTE_REPARSE_POINT),
                           (stat.S_IFREG, stat.FILE_ATTRIBUTE_REPARSE_POINT), (stat.S_IFREG, 0)):
            fake = SimpleNamespace(st_mode=mode, st_file_attributes=attr, st_nlink=2)
            with patch.object(Path, "lstat", return_value=fake), self.assertRaises(ValueError):
                API["inspect"](self.item)

    def test_partial_write_is_never_published(self):
        self.put([STORY])
        BUILD(self.root)
        old = self.output.read_bytes()
        self.put([SATIRE])
        with patch("os.replace", side_effect=OSError("busy")), self.assertRaises(OSError):
            BUILD(self.root)
        self.assertEqual(self.output.read_bytes(), old)
        self.assertEqual(list(self.output.parent.iterdir()), [self.output])


if __name__ == "__main__":
    unittest.main()
