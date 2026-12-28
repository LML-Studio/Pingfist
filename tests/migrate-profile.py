"""Synthetic fixtures only. Run python tests/migrate-profile.py from any directory."""
import contextlib
import io
import re
import runpy
import tempfile
import unittest
from pathlib import Path
from types import SimpleNamespace
from unittest.mock import patch

script = Path(__file__).resolve().parents[1] / "tools" / "migrate-profile.py"
main = runpy.run_path(str(script))["main"]
module = main.__globals__


class ProfileTests(unittest.TestCase):
    def setUp(self):
        temp = tempfile.TemporaryDirectory()
        self.addCleanup(temp.cleanup)
        self.root = Path(temp.name).resolve()
        self.client = self.root / "_forever_"
        self.account = self.client / "WTF" / "Account" / "TestAccount"
        self.source = self.account / "SavedVariables" / "Pingfist.lua"
        self.char = self.account / "TestRealm" / "TestCharacter" / "SavedVariables" / "Pingfist.lua"
        self.source.parent.mkdir(parents=True)
        self.char.parent.mkdir(parents=True)
        self.source.write_bytes(b"\xef\xbb\xbf\r\nPingfistWelcomeDB = {}\r\n")
        self.char.write_bytes(b'PingfistDB = {["name"]="TestCharacter"}\nerror("never executed")\n')
        self.originals = {path: path.read_bytes() for path in (self.source, self.char)}
        self.dest = self.source.with_name("iPeel.lua")
        self.other = self.char.with_name("iPeel.lua")
        self.receipts = self.root / "receipts"
        self.running = []
        sandbox = patch.dict(module, RECEIPTS=self.receipts, processes=lambda: self.running)
        sandbox.start()
        self.addCleanup(sandbox.stop)

    def call(self, *opts, ok=True):
        text = io.StringIO()
        with contextlib.redirect_stdout(text), contextlib.redirect_stderr(text):
            result = main([str(self.client), *opts])
        message = text.getvalue()
        self.assertEqual(result, 0 if ok else 1, message)
        for sensitive in ("TestAccount", "TestRealm", "TestCharacter", str(self.root), "PingfistDB"):
            self.assertNotIn(sensitive, message)
        return message

    def apply(self):
        output = self.call("--apply")
        return re.search(r"Recovery code ([a-f0-9]{16})", output)[1]

    def test_preview_exact_scope_and_idempotence(self):
        backup = self.source.with_suffix(".lua.bak")
        backup.write_bytes(b"unchanged")
        wrong = self.char.parent.parent / "Pingfist.lua"
        wrong.write_bytes(b"ignore")
        self.assertIn("2 missing", self.call())
        self.assertIn("2 missing", self.call("--dry-run"))
        self.assertFalse(self.receipts.exists() or self.dest.exists() or self.other.exists())
        code = self.apply()
        self.assertIn("0 missing", self.call("--apply"))
        for path, expected in self.originals.items():
            self.assertEqual(path.read_bytes(), expected)
            self.assertEqual(path.with_name("iPeel.lua").read_bytes(), expected)
        self.assertEqual(backup.read_bytes(), b"unchanged")
        self.assertFalse(wrong.with_name("iPeel.lua").exists())
        self.assertEqual(len(list(self.receipts.iterdir())), 1)
        for record in (self.receipts / code).iterdir():
            for sensitive in ("TestCharacter", "TestAccount", "TestRealm", "PingfistDB"):
                self.assertNotIn(sensitive, record.read_text())
        self.call("--recover", code)
        self.assertFalse(self.dest.exists() or self.other.exists())
        self.assertIn("Recovered 0", self.call("--recover", code))
        for path, expected in self.originals.items():
            self.assertEqual(path.read_bytes(), expected)

    def test_conflict_stops_all_and_existing_identical_is_not_owned(self):
        self.other.write_bytes(b"new")
        self.assertIn("1 conflicts", self.call("--apply", ok=False))
        self.assertFalse(self.dest.exists())
        self.assertEqual(self.other.read_bytes(), b"new")
        self.other.write_bytes(self.char.read_bytes())
        code = self.apply()
        self.call("--recover", code)
        self.assertFalse(self.dest.exists())
        self.assertEqual(self.other.read_bytes(), self.char.read_bytes())

    def test_running_client_or_failed_process_check(self):
        self.running.append("wow.exe")
        self.call("--apply", ok=False)
        self.assertFalse(self.dest.exists() or self.other.exists() or self.receipts.exists())
        with patch.dict(module, processes=lambda: (_ for _ in ()).throw(OSError("TestCharacter"))):
            self.call("--apply", ok=False)
        self.running.clear()
        code = self.apply()
        self.running.append("wowclassic.exe")
        self.call("--recover", code, ok=False)
        self.assertTrue(self.dest.exists() and self.other.exists())

    def test_changed_recovery_targets_are_protected(self):
        code = self.apply()
        self.other.write_bytes(b"new iPeel activity")
        self.call("--recover", code, ok=False)
        self.assertTrue(self.dest.exists())
        self.assertEqual(self.other.read_bytes(), b"new iPeel activity")
        self.call("--recover", "../bad", ok=False)

    def test_original_drift_blocks_recovery(self):
        code = self.apply()
        self.source.write_bytes(b"PingfistWelcomeDB = {new=true}")
        self.call("--recover", code, ok=False)
        self.assertTrue(self.dest.exists() and self.other.exists())

    def test_interrupted_copy_can_be_recovered(self):
        def fail(temp, dest):
            raise OSError("TestAccount")

        with patch.dict(module, publish=fail):
            output = self.call("--apply", ok=False)
        code = re.search(r"Recovery code ([a-f0-9]{16})", output)[1]
        self.assertEqual(len(list(self.account.rglob("*.tmp"))), 1)
        self.call("--recover", code)
        self.assertFalse(list(self.account.rglob("*.tmp")))
        self.assertFalse(self.dest.exists() or self.other.exists())

    def test_late_destination_is_never_replaced(self):
        original = module["publish"]

        def other_writer(temp, dest):
            dest.write_bytes(b"from another process")
            original(temp, dest)

        with patch.dict(module, publish=other_writer):
            self.call("--apply", ok=False)
        self.assertEqual(self.dest.read_bytes(), b"from another process")

    def test_wrong_scope_and_aliases(self):
        self.source.write_bytes(b"PingfistDB = {}")
        self.call("--apply", ok=False)
        self.source.write_bytes(self.originals[self.source])
        inspect = module["inspect"]

        def shared(path):
            info = inspect(path)
            if path == self.source:
                return SimpleNamespace(st_mode=info.st_mode, st_nlink=2)
            return info

        with patch.dict(module, inspect=shared):
            self.call("--apply", ok=False)
        self.assertFalse(self.other.exists() or self.receipts.exists())

    def test_client_starts_before_publish(self):
        checks = iter([[], [], ["wow.exe"]])
        with patch.dict(module, processes=lambda: next(checks)):
            output = self.call("--apply", ok=False)
        self.assertFalse(self.dest.exists() or self.other.exists())
        self.call("--recover", re.search(r"Recovery code ([a-f0-9]{16})", output)[1])
        self.assertFalse(list(self.account.rglob("*.tmp")))

    def test_wrong_client(self):
        self.client = self.root / "_retail_"
        self.client.mkdir()
        self.call("--apply", ok=False)
        self.assertFalse(self.receipts.exists())


if __name__ == "__main__":
    unittest.main()
