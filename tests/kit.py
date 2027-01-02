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
        self.assertEqual(len(files), 855)
        for name in ("Static", "StaticSoft"):
            self.assertIn(f"iPeel/Media/Phone/{name}.ogg", files)
        for name in ("mealSpread", "taxiSpread"):
            self.assertEqual(kit.APP_ART[name + ".tga"], (1024, 512))
        self.assertIn("iPeel/Media/Silence.ogg", files)
        for name in ("Previous", "Play", "Stop", "Next", "Power"):
            self.assertIn(f"iPeel/Media/Phone/sf{name}.tga", files)
        for name in ("Mark", "Laurel", "Wanted", "Note", "Files"):
            self.assertIn(f"iPeel/Media/EQuestFax/{name}.tga", files)
        self.assertEqual(len(kit.MODULES), 69)
        self.assertEqual(len(kit.CITY_ART), 73)
        for group, count in (("Bank", 18), ("Craft", 9), ("News", 20), ("DailyCrit", 6), ("Stats", 16), ("WorldMap", 3)):
            self.assertEqual(sum(name.startswith(f"iPeel/Media/{group}/") for name in files), count)
        for name in ("Phone/stats", "Bank/Icon", "Craft/BonkBay", "News/Icon", "WorldMap/Cab"):
            self.assertEqual(kit.TGA[name + ".tga"], (128, 128))
        for name in ("Day", "Night"):
            self.assertEqual(kit.TGA[f"WorldMap/{name}.tga"], (2048, 2048))
        self.assertEqual(kit.TGA["Stats/Arena.tga"], (512, 256))
        self.assertEqual(kit.TGA["Stats/Ribbon.tga"], (512, 128))
        self.assertEqual(kit.TGA["Stats/Trends.tga"], (64, 64))
        self.assertEqual(sum(name.startswith("iPeel/Media/KekTok/") for name in files), 67)
        self.assertEqual(kit.TGA["KekTok/Creators.tga"], (512, 128))
        for film in range(1, 8):
            for page in range(1, 10):
                self.assertEqual(kit.TGA[f"KekTok/K{film:02}_{page:02}.tga"], (1024, 1024))
        self.assertEqual({name for name in files if name.startswith("iPeel/Media/Music/")},
                         {f"iPeel/Media/Music/{kind}.ogg" for kind in ("Chill", "Battle", "Fanfare")})
        self.assertFalse(any(name.startswith("iPeel/Media/Local") for name in files))

    def test_manifest_order_and_save_ownership(self):
        data = (kit.ROOT / "iPeel/iPeel.toc").read_bytes()
        self.assertEqual(kit.validate_manifest(data), "1.0.0-apps.3")
        for field, changed in (
            ("SavedVariables", data.replace(b", iPeelBankDB", b"")),
            ("SavedVariables", data.replace(b"iPeelBankDB", b"iPeelBankDB, PrivateDB")),
            ("SavedVariablesPerCharacter", data.replace(b"PingfistDB", b"iPeelBankDB")),
            ("SavedVariables", data + b"\n## savedvariables : ExtraDB\n"),
            ("Version", data + b"\n##Version: 1.0.0\n"),
            ("module order", data.replace(b"Pickups.lua", b"Home.lua")),
            ("module order", data.replace(b"BankLedger.lua", b"Bank.lua")),
            ("module order", data.replace(b"CraftScan.lua", b"CraftWire.lua")),
            ("module order", data.replace(b"WorldMapData.lua", b"WorldMap.lua")),
            ("module order", data.replace(b"NewsEdition.lua", b"News.lua")),
            ("module order", data + b"\nApps\\Private.lua\n"),
        ):
            with self.subTest(field=field), self.assertRaisesRegex(ValueError, field):
                kit.validate_manifest(changed)

    def test_reviewed_art_rejects_same_size_replacements(self):
        for name in kit.CITY_ART:
            data = bytearray((kit.ROOT / kit.MEDIA / name).read_bytes())
            kit.validate_art(name, data)
            data[18] ^= 1
            with self.subTest(name=name), self.assertRaisesRegex(ValueError, "Review public art"):
                kit.validate_art(name, data)

    def test_local_news_never_ships(self):
        data = (kit.ROOT / "iPeel/Apps/NewsEdition.lua").read_bytes()
        kit.validate_edition(data)
        for change in (b'-- Private text\n' + data, data + b'P.NewsEdition[1].kind="local"\n'):
            with self.assertRaisesRegex(ValueError, "Review public news edition"):
                kit.validate_edition(change)

    def test_unexpected_sources_fail_before_decoding(self):
        sources = dict.fromkeys(kit.inventory() | {kit.PUBLIC_CUE}, b"unused")
        for path in ("iPeel/Media/LocalMusic/Battle/abc.ogg", "iPeel/Media/Music/fourth.ogg",
                     "iPeel/Media/Local/001.tga", "iPeel/Media/KO.ogg", "iPeel/Media/Music/chill.ogg",
                     "iPeel/Apps/Private.lua", "iPeel/Media/Bank/Private.tga", "iPeel/Media/News/Draft.json",
                     "iPeel/Media/Stats/Private.tga", "iPeel/Media/DailyCrit/Private.tga",
                     "iPeel/Media/Craft/Portrait.tga", "iPeel/Media/WorldMap/day.tga", "iPeel/Media/Widget/Cover.tga",
                     "iPeel/iPeelBankDB.lua", "iPeel/../SavedVariables/iPeel.lua", "tools/SpotiFight/Chill/input.wav"):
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
