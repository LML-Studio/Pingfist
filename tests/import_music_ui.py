"""Run with python -B tests/import_music_ui.py. No client, personal files or network."""
from importlib.machinery import SourceFileLoader
from importlib.util import module_from_spec, spec_from_loader
from pathlib import Path
from queue import SimpleQueue
import runpy
import shutil
import sys
import tempfile
from threading import Event, current_thread, main_thread
import time
from types import SimpleNamespace
import unittest
from unittest.mock import Mock, patch
import wave

try:
    import tkinter as tk
except ImportError:
    tk = None

SCRIPT = Path(__file__).resolve().parents[1] / "tools/SpotiFight/SpotiFight Studio.pyw"
KINDS = ("Chill", "Battle", "Dungeon", "Fanfare")
CLIENT = Path("Fixture") / "_forever_"
TARGET = CLIENT / "Interface/AddOns/iPeel"
FILES = [Path("Chill") / "First.mp3", Path("Fanfare") / "Finale.mid"]


def load_ui():
    loader = SourceFileLoader("studio_ui", str(SCRIPT))
    module = module_from_spec(spec_from_loader(loader.name, loader))
    modules = {"studio": SimpleNamespace(KINDS=KINDS)}
    if tk is None:
        modules["tkinter"] = Mock()
    with patch.dict(sys.modules, modules), patch.object(sys, "path", sys.path.copy()), \
            patch.object(sys, "dont_write_bytecode", True):
        loader.exec_module(module)
    return module


ui = load_ui()


class Workflow(unittest.TestCase):
    def setUp(self):
        self.backend = Mock(KINDS=KINDS)
        self.backend.scan.return_value = FILES
        self.backend.directory.side_effect = lambda path: path
        self.backend.ordinary.return_value = (1, 2, 3, 4)
        self.backend.verify_client.return_value = TARGET
        self.picker = Mock(return_value=str(CLIENT))
        self.confirm = Mock(return_value=True)
        self.messages = Mock()
        for change in (patch.object(ui, "studio", self.backend), patch.object(ui, "confirm", self.confirm),
                       patch.object(ui, "messagebox", self.messages),
                       patch.object(ui.filedialog, "askdirectory", self.picker)):
            change.start()
            self.addCleanup(change.stop)
        self.app = ui.Studio.__new__(ui.Studio)
        self.app.root = Mock()
        self.app.buttons = [Mock(), Mock()]
        self.app.status = Mock()
        self.app.counts = {name: Mock() for name in KINDS}
        self.app.events = SimpleQueue()
        self.app.busy = False

    def test_empty_and_damaged_inputs(self):
        self.backend.scan.return_value = []
        self.app.review(("Battle",))
        self.assertIn("Battle", self.messages.showinfo.call_args.args[1])
        self.backend.scan.side_effect = ValueError("Invalid source")
        self.app.refresh()
        self.assertEqual(self.app.counts["Battle"].configure.call_args.kwargs["text"], "Check folder")
        self.app.review(("Battle",))
        self.assertIn("Invalid source", self.messages.showerror.call_args.args)
        self.picker.assert_not_called()
        self.backend.import_tracks.assert_not_called()

    def test_picker_cancel_wrong_installation_and_preview_cancel(self):
        self.picker.return_value = ""
        self.app.review(KINDS)
        self.backend.verify_client.assert_not_called()
        self.picker.return_value = str(CLIENT)
        self.backend.verify_client.side_effect = ValueError("Wrong installation")
        self.app.review(KINDS)
        self.messages.showerror.assert_called_once()
        self.confirm.assert_not_called()
        self.backend.verify_client.side_effect = None
        self.confirm.return_value = False
        self.app.review(KINDS)
        self.confirm.assert_called_once_with(self.app.root, TARGET, FILES)
        self.backend.import_tracks.assert_not_called()

    def test_open_only_the_selected_folder(self):
        # Match Studio's resolved script directory even with a short Windows TEMP alias.
        with tempfile.TemporaryDirectory() as tmp, patch.object(ui, "HERE", Path(tmp).resolve()), \
                patch.object(ui.os, "startfile", create=True) as opener:
            directory = ui.HERE / "Fanfare"
            self.app.open_folder("Fanfare")
            opener.assert_not_called()
            directory.mkdir()
            (directory / "empty.wav").touch()
            self.backend.scan.side_effect = ValueError("Empty file")
            self.app.open_folder("Fanfare")
            opener.assert_called_once_with(directory)
            self.backend.directory.assert_called_with(directory)
            self.backend.scan.assert_not_called()
            self.backend.private_folder.side_effect = ValueError("Extract outside source control.")
            self.app.open_folder("Fanfare")
            opener.assert_called_once_with(directory)
            self.assertIn("source control", self.messages.showerror.call_args.args[1])

    def test_changed_selection_or_same_name_with_new_contents(self):
        self.backend.scan.side_effect = [FILES, FILES[:1]]
        self.app.review(KINDS)
        self.assertIn("selection changed", self.messages.showerror.call_args.args[1])
        self.backend.scan.side_effect = None
        self.backend.ordinary.side_effect = [(1, 2, 3, 4)] * 3 + [(1, 2, 3, 5)]
        self.app.review(KINDS)
        self.assertEqual(self.messages.showerror.call_count, 2)
        self.assertFalse(self.app.busy)
        self.backend.import_tracks.assert_not_called()

    def test_import_worker_busy_guard_progress_and_backup(self):
        entered, proceed = Event(), Event()

        def import_tracks(client, folder, kinds, files, progress):
            self.assertIsNot(current_thread(), main_thread())
            progress("Processing First.mp3")
            entered.set()
            proceed.wait(5)
            return Path("Backup") / "Fixture"

        self.backend.import_tracks.side_effect = import_tracks
        self.app.review(KINDS)
        try:
            self.assertTrue(entered.wait(5))
            self.app.poll()
            self.app.status.configure.assert_called_with(text="Processing First.mp3")
            self.app.review(KINDS)
            self.app.close()
            self.app.root.destroy.assert_not_called()
            self.assertTrue(self.app.busy)
            self.app.buttons[0].configure.assert_called_with(state="disabled")
            self.assertEqual(self.backend.import_tracks.call_count, 1)
            self.assertEqual(self.backend.import_tracks.call_args.args[:4], (CLIENT, ui.HERE, KINDS, FILES))
        finally:
            proceed.set()
        terminal = self.app.events.get(timeout=5)
        self.app.events.put(terminal)
        self.app.poll()
        self.assertFalse(self.app.busy)
        self.app.buttons[0].configure.assert_called_with(state="normal")
        self.assertIn(str(Path("Backup") / "Fixture"), self.messages.showinfo.call_args.args[1])
        self.app.close()
        self.app.root.destroy.assert_called_once()

    def test_failure_is_actionable(self):
        self.backend.import_tracks.side_effect = RuntimeError("Close WoW first.")
        self.app.set_busy(True)
        self.app.work(CLIENT, ("Chill",), FILES[:1])
        self.app.poll()
        self.messages.showinfo.assert_not_called()
        self.assertIn("Close WoW first.", self.messages.showerror.call_args.args)
        self.assertFalse(self.app.busy)


@unittest.skipIf(tk is None, "Tk unavailable")
class Window(unittest.TestCase):
    def setUp(self):
        try:
            self.root = tk.Tk()
        except tk.TclError as exc:
            self.skipTest(str(exc))
        self.root.withdraw()
        self.addCleanup(self.root.destroy)
        self.backend = Mock(KINDS=KINDS)
        self.backend.scan.side_effect = lambda _, kinds: [p for p in FILES if p.parent.name in kinds]

    def test_widgets_and_per_folder_buttons(self):
        with patch.object(ui, "studio", self.backend):
            app = ui.Studio(self.root)
            self.assertEqual([app.counts[k]["text"] for k in KINDS], ["1 track", "0 tracks", "0 tracks", "1 track"])
            self.assertEqual(len(app.buttons), 10)
            self.assertTrue(all(b.bind("<Return>") and b["takefocus"] for b in app.buttons))
            self.assertTrue(self.root.bind("<F5>") and self.root.bind("<Escape>"))
            app.open_folder, app.review = Mock(), Mock()
            for i, kind in enumerate(KINDS):
                app.buttons[i*2].invoke()
                app.open_folder.assert_called_with(kind)
                app.buttons[i*2 + 1].invoke()
                app.review.assert_called_with((kind,))
            app.buttons[-1].invoke()
            app.review.assert_called_with(KINDS)

    def test_preview_lists_all_files_and_only_populated_playlists(self):
        files = FILES + [Path("Chill") / (("A" * 120) + " é.mp3")]

        def choose(dialog):
            dialog.withdraw()
            children = dialog.winfo_children()
            labels = [x["text"] for x in children if isinstance(x, tk.Label)]
            self.assertIn("Replace playlists for Chill, Fanfare?", labels)
            preview = next(c for x in children for c in x.winfo_children() if isinstance(c, tk.Text))
            display = preview.get("1.0", "end")
            self.assertIn(str(TARGET), display)
            for path in files:
                self.assertIn(path.name, display)
            self.assertEqual(preview["state"], "disabled")
            self.assertTrue(preview["takefocus"] and preview.bind("<Tab>"))
            self.assertTrue(dialog.bind("<Escape>"))
            next(x for x in children if isinstance(x, tk.Button) and x["text"] == action).invoke()

        with patch.object(self.root, "wait_window", choose):
            for action in ("Cancel", "Import 3 tracks"):
                self.assertEqual(ui.confirm(self.root, TARGET, files), action != "Cancel")

    def test_folder_launcher_starts_review_only(self):
        with patch.dict(sys.modules, {"studio": self.backend}), patch.object(tk, "Tk", return_value=self.root), \
                patch.object(self.root, "after") as schedule, patch.object(self.root, "mainloop"), \
                patch.object(sys, "path", sys.path.copy()), patch.object(sys, "dont_write_bytecode", True), \
                patch.object(sys, "argv", [str(SCRIPT), "Battle"]):
            namespace = runpy.run_path(str(SCRIPT), run_name="__main__")
            self.assertEqual(schedule.call_args.args[1:], (namespace["app"].review, ("Battle",)))
            self.backend.import_tracks.assert_not_called()

    @unittest.skipUnless(shutil.which("ffmpeg") and shutil.which("ffprobe"), "FFmpeg unavailable")
    def test_all_folders_through_real_converter(self):
        # Copy the Studio outside the checkout. The test controls only the picker,
        # dialog clicks, process guard, backup location and notification sinks.
        with tempfile.TemporaryDirectory() as work, patch.dict(sys.modules), \
                patch.object(sys, "path", sys.path.copy()), patch.object(sys, "dont_write_bytecode", True):
            home = Path(work) / "Studio"
            client, target = Path(work) / CLIENT, Path(work) / TARGET
            (target / "Media").mkdir(parents=True)
            (client / "Wow.exe").write_bytes(b"Plain text fixture")
            (target / "iPeel.toc").write_text(
                "## Version: 1.0.0-rc.1\n## Interface: 16001\nLocalMusic.lua\nMusic.lua\n", encoding="utf-8")
            (target / "Music.lua").write_bytes(b"-- Fixture\n")
            (target / "LocalMusic.lua").write_bytes(b"local _,P=...\nP.localMusic={}\n")
            for kind in KINDS:
                (home / kind).mkdir(parents=True)
            shutil.copyfile(SCRIPT, home / SCRIPT.name)
            for module in ("studio", "encode_audio", "midi_render"):
                sys.modules.pop(module, None)
                shutil.copyfile(SCRIPT.parent / (module + ".py"), home / (module + ".py"))
            with wave.open(str(home / "Battle" / "Alert.wav"), "wb") as audio:
                audio.setparams((1, 2, 16000, 16000, "NONE", ""))
                audio.writeframes(bytes(32000))
            namespace = runpy.run_path(str(home / SCRIPT.name))
            app = namespace["Studio"](self.root)
            backend = namespace["studio"]
            self.assertEqual(app.counts["Battle"]["text"], "1 track")

            def accept(dialog):
                next(b for b in dialog.winfo_children()
                     if isinstance(b, tk.Button) and b["text"] == "Import 1 track").invoke()

            backups = Path(work) / "Backups"
            with patch.object(self.root, "wait_window", accept), patch.object(backend, "closed"), \
                    patch.object(backend, "BACKUPS", backups), \
                    patch.object(namespace["filedialog"], "askdirectory", return_value=str(client)), \
                    patch.object(namespace["messagebox"], "showinfo") as success, \
                    patch.object(namespace["messagebox"], "showerror") as failure:
                app.buttons[-1].invoke()
                end = time.monotonic() + 30
                while app.busy and time.monotonic() < end:
                    self.root.update()
                    time.sleep(.03)
                self.assertFalse(app.busy)
                failure.assert_not_called()
                success.assert_called_once()
            track, = backend.read_index((target / "LocalMusic.lua").read_bytes())
            self.assertEqual((track.kind, track.title, track.duration), ("Battle", "Alert", 1.0))
            self.assertTrue((target / "Media/LocalMusic" / track.file).is_file())
            self.assertEqual(next(backups.glob("*/LocalMusic.lua")).read_bytes(), backend.EMPTY)
            self.assertFalse((home / "__pycache__").exists())


if __name__ == "__main__":
    unittest.main()
