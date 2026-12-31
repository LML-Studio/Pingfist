"""Exercise the public packager without opening a player installation."""
import sys
import unittest
from pathlib import Path

sys.dont_write_bytecode = True
sys.path.insert(0, str(Path(__file__).resolve().parents[1]))
from tools import kit


class PublicKitTests(unittest.TestCase):
    def test_reviewed_inventory(self):
        files = kit.inventory()
        self.assertEqual(len(files), 738)
        self.assertIn("iPeel/Media/Silence.ogg", files)
        for name in ("Previous", "Play", "Stop", "Next", "Power"):
            self.assertIn(f"iPeel/Media/Phone/sf{name}.tga", files)
        for name in ("Mark", "Laurel", "Wanted", "Note", "Files"):
            self.assertIn(f"iPeel/Media/EQuestFax/{name}.tga", files)
        self.assertEqual(len(kit.MODULES), 56)
        self.assertEqual(sum(name.startswith("iPeel/Media/KekTok/") for name in files), 39)
        self.assertEqual({name for name in files if name.startswith("iPeel/Media/Music/")},
                         {f"iPeel/Media/Music/{kind}.ogg" for kind in ("Chill", "Battle", "Fanfare")})
        self.assertFalse(any(name.startswith("iPeel/Media/Local") for name in files))

    def test_unexpected_sources_fail_before_decoding(self):
        sources = dict.fromkeys(kit.inventory() | {kit.PUBLIC_CUE}, b"unused")
        for path in ("iPeel/Media/LocalMusic/Battle/abc.ogg", "iPeel/Media/Music/fourth.ogg",
                     "iPeel/Media/Local/001.tga", "iPeel/Media/KO.ogg", "iPeel/Media/Music/chill.ogg",
                     "tools/SpotiFight/Chill/input.wav"):
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "Review kit sources"):
                kit.public_kit({**sources, path: b"private"})

    def test_private_manifest_rejected_even_with_empty_tail(self):
        for manifest in (b"local _,P=...\nP.localMusic={{title='Private'}}\n",
                         b"-- Private title\nlocal _,P=...\nP.localMusic={}\n"):
            with self.assertRaisesRegex(ValueError, "Private music index"):
                kit.validate_music({"iPeel/LocalMusic.lua": manifest})

    def test_only_approved_audio_and_icon_bytes(self):
        icon = "iPeel/Media/Phone/music.tga"
        paths = ["iPeel/LocalMusic.lua", icon, *(kit.MEDIA + name for name in kit.MUSIC)]
        sources = {name: (kit.ROOT / name).read_bytes() for name in paths}
        kit.validate_music(sources)
        with self.assertRaisesRegex(ValueError, "SpotiFight icon"):
            kit.validate_music({**sources, icon: sources[icon] + b"x"})
        for name in kit.MUSIC:
            path = kit.MEDIA + name
            with self.subTest(path=path), self.assertRaisesRegex(ValueError, "Unexpected public track bytes"):
                kit.validate_music({**sources, path: sources[path] + b"x"})


if __name__ == "__main__":
    unittest.main()
