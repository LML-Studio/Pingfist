"""Build an offline iPeel test kit from one committed revision and public assets."""
import hashlib
import io
import re
import struct
import subprocess
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PREFIX = "iPeel/"
MEDIA = PREFIX + "Media/"
PUBLIC_CUE = "tools/assets/Knockout.ogg"
CUE_DIGEST = "13c1d986864a48755568692c3388329dd7eaba4177cf4b4fc10aa5ba0b8c78d9"
SOUNDS_DIGEST = "9a2a399bfb8cd9a8ba54bc8c73e8ab6fbfa6b8258627f661f87720f8785ab50b"
FONT_DIGEST = "e476562ec9c1e16cf16475895b511f08c804f438cc9a9f80a44ea50a0eeb5b65"
MUSIC_ICON_DIGEST = "47ec189355cf6ef1c72f26cbb631e941dff5efaf6389b442f6934232de4f90d5"
# Only the approved public edition may ship. Player editions stay local.
NEWS_DIGEST = "fec11de4b0b25c91981f44f27237ad3ba1576c522450426983e1490eb035e311"
# Reviewed public art. A matching filename and geometry alone cannot establish provenance.
CITY_ART = {
    "DailyCrit/Alarm.tga": (512, 256, "ec946266866cbf91d58904435d57d83b6f57b726f56a207aa91f3dfcd110a5f2"),
    "DailyCrit/Clue.tga": (512, 256, "535398a9ab7cbb100ee180fc6aebc6a20357be3e63e5224b21e2b488ef9b91b2"),
    "DailyCrit/Hound.tga": (512, 256, "15b1eaa8207d22a476396072af413b32a3de99774a8b713156e4e694118d7c0a"),
    "DailyCrit/Seal.tga": (512, 256, "857211cd1eb20f58e3c0fd52549404857997fa32d4dd82fe78732408afc60c0b"),
    "DailyCrit/Wanted.tga": (512, 256, "65362d72b97e885387bd6932fc1808b3b31e78b74636d33cc4c601e6432aa338"),
    "DailyCrit/Witness.tga": (512, 256, "cfe603e1db104990d5175b508b62eb93c54126e8c9c752b85a1a5cafda0de26e"),
    "Bank/Activity.tga": (64, 64, "8749c487ebfaa411a09b597188a9df2a299f806b36bf908ebf50d28969213a3d"),
    "Bank/Coin.tga": (64, 64, "f92d25413052f9a641d581624cd936c4846879ce418c5f611444fe94693cf73c"),
    "Bank/Crew.tga": (64, 64, "4c1a3c314c3786729391542a61a547be8316e8778eaf9b8ee90b52217b7d9ff5"),
    "Bank/Dot.tga": (32, 32, "68de1c0a4088232555461142c7920ffb27232098b9e25e553d416f88fac35ba3"),
    "Bank/Icon.tga": (128, 128, "7f3d627394f435bb2a242742126d019917371db25bdf0276f89535177e7cb5a0"),
    "Bank/In.tga": (64, 64, "8323fa918ca2d5387e5027371d1541345fd0228b6de76f8bfc4b4711e2411884"),
    "Bank/Loot.tga": (64, 64, "4b42dcf6fc9825ecd36ec8e0faed9978546b83fbe30c07d4e893a3773d65688b"),
    "Bank/Mail.tga": (64, 64, "3281482c8b8e9624924cdf63e445012b8c59e9b0e5580487d61296da41e75671"),
    "Bank/Mob.tga": (64, 64, "a32fb2aee3fd29263df5e9240af9e668a62751a1070701ef056c4a6e4d64fcf6"),
    "Bank/Next.tga": (64, 64, "77d321975d145336c16344a0e14386a4128606a7986a73780d9ffdd2d2535653"),
    "Bank/Out.tga": (64, 64, "63a2a0572a361a6102c45de5b8c6774a0cbfa8f16e6f73495a0e33391285cb55"),
    "Bank/Quest.tga": (64, 64, "3dc42a165373695773893ad0beb91af37ab0b25abe576014382f7a3884b8964e"),
    "Bank/Reef.tga": (512, 256, "e4ed2d224d8bcca8aab4f30c0efc47260655a4b495624de492b1ca6a2c0e8c86"),
    "Bank/Sale.tga": (64, 64, "9c94e59a46a6ac4955b5b7cecc33d002389f1550577f4ebbee02b5d97af76b08"),
    "Bank/Sigh.tga": (512, 256, "b3604404142a29bfbd1efc6ecf9b7fd3c4475924179025200ca72dad1fd6c6d0"),
    "Bank/Trade.tga": (64, 64, "a41212f673d0f031e6c49c9fc0eee4fa1e315800ed22f634d008ab7f4f853763"),
    "Bank/Vendor.tga": (64, 64, "a051490fb3d99cf56af39c80b37ec59c0eafac044e3f3cd956f4abeeb88fbdbc"),
    "Bank/Wallet.tga": (64, 64, "a80bd7375e887d937200e8f1293f395ce4bdd0e42306b46f2de44d4899dd92e3"),
    "Craft/Backdrop.tga": (512, 256, "6319eea656b9e6674b3d778fec25c385c962f453e0fecf99f0b7c9b9207ebdbc"),
    "Craft/BonkBay.tga": (128, 128, "5eecb04488eba122991cab127e116328a4297a609cd14fb0ee7dc4344aed4490"),
    "Craft/Clink.tga": (256, 256, "644d499b44ef25a96da9dd5993568cbaa5e7d6d8ed4799444aaa56805e6e6ad2"),
    "Craft/Deal.tga": (256, 256, "a9f80db8095993322ccac74518e8cab37dac7b310dd6170d5c11debc255e0652"),
    "Craft/Enchant.tga": (128, 128, "689cc9a61d5ee49dcd59853db3f77bd7bab480e5ba7611253b6ae75c7767d79f"),
    "Craft/Find.tga": (128, 128, "7e53f3890b31c62f01c67526c5cdff3ce030226862d0cda72ef0f014413d2fd9"),
    "Craft/Nap.tga": (256, 256, "0028284ce0886a0f389c0fd316790891da16622ad2524d45416baff91be6a5aa"),
    "Craft/Smith.tga": (128, 128, "77b4e86b0c22f87cb7a39f758e301a9ebcb2a48245d4166e620da1ade31aaebe"),
    "Craft/Stall.tga": (128, 128, "1e373d50d12033cb6b09824c4c97001fcb814f54b12688ef851b3f56ed237b6d"),
    "News/Icon.tga": (128, 128, "43b85c9c39890aaf6ad4cdb28736648f2f05c2ace9f4505ca5bb6966015482af"),
    "News/Mast.tga": (512, 128, "41659a58c0b3b57e58f7105722d8073d98a0afcdfc1b5a0d96167931d9021737"),
    "News/Paper.tga": (128, 256, "d40190031439957bf6f5a6bf5a37a4a2b7c43f7498a002ba3bfcaa0b60998204"),
    "News/chest.tga": (512, 256, "3c19c6014987bfee5263e42b6657a58b49436b753560201634f599f79f447a4d"),
    "News/fish.tga": (512, 256, "5571d979d16679a568efce197eaea963ac441816adb2bf7bf3ef9da8691d8381"),
    "News/forge.tga": (512, 256, "f27977db2aec054173ccf0de1b156dbac7a5fb498a173d75a8b1bbdf2647d282"),
    "News/gate.tga": (512, 256, "d81db0c4d3bb1e2c3f3aa4a41a82973b9865bdf00c0205f7dbd48bf346e2538b"),
    "News/harbor.tga": (512, 256, "84f24b3a37ecc528ba166824ed262af5cc60de3a6521b0aaec6578bcc92c13db"),
    "News/press.tga": (512, 256, "66cb8b2c0c2865edcfe6d856e47e458377caf9b5692622febaadbaa318a77ba0"),
    "News/sheep.tga": (512, 256, "f3f3664bed96fdebd39d48ab4f273b32d4d3e599a8c72ed5f17c11d489c1f9fd"),
    "News/bounty.tga": (512, 256, "eeed14078fda56761cdd3d2ee246f3bfe86d28b878d2e06201ecf955d22a0956"),
    "News/chili.tga": (512, 256, "52fe0b7d7ec877595306d8cad781244e16a71aaa74597c195cf3fb8d274bfe77"),
    "News/comet.tga": (512, 256, "338b09410fb97863ddc36ea781605fcbef624bedb76333cbe34627c6560c8622"),
    "News/daggers.tga": (512, 256, "7ce507b013603935a7bf6bf8baef7d05ecd5d813b72a424966e8849851fecfde"),
    "News/haste.tga": (512, 256, "a3a0b6ca357c491a93fde1ee2fd804e1618947e54da410d801d310e8cee72df5"),
    "News/lock.tga": (512, 256, "7b87f6b332a62c7c028fc230fd52e1f668e4c9608d7b678b53bd9da44c768f33"),
    "News/moose.tga": (512, 256, "800cad02996efe91b99da0d7672e469a80d1ebbd66a7e12d739bfd9bce93047a"),
    "News/orb.tga": (512, 256, "202729d927bc965da504054311f33672c3d38934e41e37b5fc5a73cb8c8bb9ca"),
    "News/tier.tga": (512, 256, "1db3e4149340ca8815b68d518602a9da65bc39e3fdaa5dbf92090aebfe4e9713"),
    "News/venom.tga": (512, 256, "7d4640eff6a5f8c4d1a38fac0dc3ffd338552de927cee8f360c6e2cad3c4da1f"),
    "Phone/stats.tga": (128, 128, "70eacf0f842161bfd19cdea8e1e032c69acc6922bc81e9e75174e8d96dd1926f"),
    "Stats/Arena.tga": (512, 256, "258e49bf5ada0e551b5c0be60415e772ec194d6821bbe41cb97b158f7751a8de"),
    "Stats/Best.tga": (64, 64, "39b60f72d192536c1a2d31a370063188274a6dede32aef64e99f5a16cf02d23e"),
    "Stats/Factions.tga": (64, 64, "b78567fcdc6eaf88d622941c86c663a9ecd1cce3db9a23d33f3bf1d32e7c78d0"),
    "Stats/Filter.tga": (64, 64, "c047900ed2299899858967bea344a32479aa2b6064cd9caa850d8e3ee994c789"),
    "Stats/History.tga": (64, 64, "72cdbf5b6e95a781c316784db566db6af5fd28d460f2a061b85a3990c89c04d3"),
    "Stats/Honor.tga": (64, 64, "815805d0f9a4062554902d92f1cdfd1d0d84e84977e0c5fde200bf98f1dc6d81"),
    "Stats/Maps.tga": (64, 64, "ec9a870a8d792fc293a53d44d9ad5f3b5f4710448bb0cd3cff05ccb55745d0f3"),
    "Stats/Rank.tga": (64, 64, "df96c7461b2192db0a44640d512b3f03a842f4d206279f546a20e6e07adba975"),
    "Stats/Report.tga": (64, 64, "6095d5453e800b86225fce1acc25a6a95e62e81c9387e4e464f0708047c12915"),
    "Stats/Results.tga": (64, 64, "0539ff0db4b839c01aa18701663701c79ee8aafd4afa9b5b966a6d60f040a620"),
    "Stats/Ribbon.tga": (512, 128, "8a66bab1fd4c1538754837031d102e9ec1d787f28532705648877d32d1cbe7e9"),
    "Stats/Session.tga": (64, 64, "7844fdf3c845bd2fd020f0ee52d6b9892cd1c1b9b1afb57777a1b7a3ce62c40c"),
    "Stats/Settings.tga": (64, 64, "00d6879376206819219f53d361ddbba34c5a04d91af4e7903f98705e079bffe5"),
    "Stats/Source.tga": (64, 64, "7a92b58568dbafc8b3d88d0905b2d384be30184fa24307cfe0589f2b378f9a5c"),
    "Stats/Trends.tga": (64, 64, "1f03e5748e51b0802fa16e258d7b851752c743f0a63575f3df147556347d4f30"),
    "Stats/Trophy.tga": (64, 64, "4cb9bdd2eb0d97b880de5069d26617120b07d60d6c4b236e50dc07984a95cfe1"),
    "WorldMap/Cab.tga": (128, 128, "191c6fea74e186434fa7735ba9c3aa65ee0a1453af63c725cc7b3f18fef29f20"),
    "WorldMap/Day.tga": (2048, 2048, "bb3c2fff657083760e34a67f731a3bf179637762b9d573ae4812de12ccefe121"),
    "WorldMap/Night.tga": (2048, 2048, "57d67dd993ffc9c52582a74ad2ab00ed748dedbc425ab4ee310b16f94e35077d"),
}
# Never accept a personal recording just because it has a bundled filename.
MUSIC = {
    # A silent stream owns the music channel while the transport is stopped.
    "Silence.ogg": "5f7ecbdb8abe2b204edc969648ef124e6c4106e948f4c79ca5d73998e01d69e2",
    "Music/Chill.ogg": "676b48a93d38876c54c34ea9bba590618bceb6df9904619e221884e1f01689e1",
    "Music/Battle.ogg": "7a07c163a8aa3b55df8426916b0d866adf49c04bdde01d1dedf162cd49801615",
    "Music/Fanfare.ogg": "9aecbc6d663742de670cf53b910d1f9428844a62f934712dcd2043b75d404127",
}

# Keep this independent of the manifest and artwork generators. A new module,
# renamed asset or extra file in the committed add-on requires explicit review.
MODULES = [name + ".lua" for name in (
    "Language Locales ReportLocales PhoneLocales Core Calls Messages Ledger Signals Readings Effects "
    "Field Board Dashboard Panels Integration Alerts Phone Texts Courtship Heart Pickups Home WarTalk "
    "LocalMusic Music MusicUI Factions Insights Inbox Dial Atlas "
    "Social Contacts Clock LocalPhotos Camera Launchers Device FieldCheck "
    "Apps/Core Apps/Network Apps/Driver Apps/Bell Apps/ExtrasRoutes Apps/Extras Apps/ExtrasMeals "
    "Apps/ExtrasField Apps/Rider Apps/World Apps/Journey Apps/Legacy Apps/Provider Apps/TravelTools "
    "Apps/Passport Apps/WorldMapData Apps/WorldMapLocales Apps/WorldMap Apps/Native "
    "Apps/BankLedger Apps/BankLocales Apps/Bank Apps/CraftLocales Apps/CraftScan Apps/CraftWire "
    "Apps/Craft Apps/NewsEdition Apps/News Main"
).split()]
APP_ART = {f"{name}.tga": (64, 64) for name in (
    "bag bell bolt box bread cloche clock close coin compass crew dot flight map meal more "
    "pin portal receipt rune search shield star ticket tram water"
).split()}
APP_ART.update({f"{name}.tga": (128, 128) for name in ("doughdash", "folder", "soulber", "tile")})
APP_ART.update({f"{name}.tga": (512, 128) for name in ("routes", "kitchen", "counter")})
APP_ART["button.tga"] = (256, 64)
APP_ART.update({f"{name}Spread.tga": (1024, 512) for name in ("taxi", "meal")})
SOUNDS = [name + suffix + ".ogg"
          for name in "Blocked Call Cleanse Mend Shield TapA TapB TapC Focus Double Surge Buzz".split()
          for suffix in ("", "Soft")] + ["KOSoft.ogg", "Phone/Static.ogg", "Phone/StaticSoft.ogg"]
REPLACEMENTS = {
    "Warhorn": "Shield", "Charge": "Call", "touch": "TapA", "incmsg": "Focus",
    "sentmsg": "Mend", "camerashutter": "TapC",
}
ALBUM = {f"Album/{name}-{index:02d}.blp": 512
         for name in "alden bram dex drog hanu hildi kora mira muna selene silas thalen tilly vera zalo zina".split()
         for index in range(12)}
ALBUM.update({f"Album/{name}-{index:02d}.blp": 256
              for name in "alden bram dex drog hanu hildi kora mira muna selene silas thalen tilly vera zalo zina".split()
              for index in range(12, 22)})
ALBUM["Album/romance.blp"] = 1024
ALBUM.update({f"Match/{i:02}.blp": 1024 for i in range(25)})


def require(condition, message):
    if not condition:
        raise ValueError(message)


def textures():
    sizes = {
        (64, 64): "Logo Phone/Dot Phone/Key Phone/Peel64 Phone/Spark Phone/Chevron Phone/Locked Phone/Unlocked "
                  "Phone/sfPrevious Phone/sfPlay Phone/sfStop Phone/sfNext Phone/sfPower",
        (128, 128): "ABA ABH AVA AVH DSA DSH WSGA WSGH EQuestFax/Mark EQuestFax/Laurel EQuestFax/Wanted",
        (256, 64): "DashSelected DashTab Plate",
        (256, 128): "Alive Hot Key Sky",
        (256, 256): "DashGlyphs DashRing Keys Moves Sites Phone/Peel256",
        (512, 16): "DashGauge Phone/Rail",
        (512, 128): "Call DashFlash Portrait Phone/Row",
        (512, 256): "KO0 KO1 KO2 Atlas/Glyphs EQuestFax/Note Phone/Card Phone/Pill",
        (512, 512): "AB AV DashPane DS Edge Heat WSG Phone/DialFace Phone/App",
        (512, 1024): "Speech EQuestFax/Files Phone/Back Phone/Boot Phone/Dusk Phone/Lagoon Phone/Lake Phone/Light Phone/Lock Phone/Night",
        (1024, 512): "DashHeroes",
        (1024, 1024): "DashFrame DashSlices",
    }
    result = {f"{name}.tga": size for size, names in sizes.items() for name in names.split()}
    for name in "call camera clock contacts map match messages music photos reputation settings media wartalk".split():
        result[f"Phone/{name}.tga"] = (128, 128)
    result.update({name: (width, height) for name, (width, height, _) in CITY_ART.items()})
    for index in range(1, 11):
        result[f"Social/Face{index}.tga"] = (256, 256)
    for field, count in {"AB": 5, "AV": 21, "DS": 5, "WSG": 17}.items():
        for suffix in ("", "Simple"):
            result[f"Atlas/{field}{suffix}.tga"] = (512, 512)
        for index in range(1, count + 1):
            result[f"Atlas/{field}{index}.tga"] = (512, 256)
    result.update({
        "Phone/Ridge.tga": (512,256), "Phone/Flare.tga": (256,256),
        "Tablet/Lead.tga": (512,1024), "Tablet/Buds.tga": (512,256), "Tablet/Home.tga": (128,128),
        "Tablet/Shell.tga": (1024,1024), "Tablet/Icons.tga": (256,256),
        "Tablet/Aurora.tga": (512,128), "Tablet/Tile.tga": (512,256),
        "Tablet/Focus.tga": (256,64), "Tablet/Tab.tga": (256,64),
        "Letters/Bubble.tga": (256,128), "Letters/Avatar.tga": (128,128),
        "Letters/Pill.tga": (256,128), "Factions/Veil.tga": (256,128),
    })
    result.update({f"WarTalk/{index:02d}.tga": (256,512) for index in range(1,21)})
    result.update({f"KekTok/K{slot:02d}_{page:02d}.tga": (1024,1024)
                   for slot in range(1,8) for page in range(1,10)})
    result["KekTok/Creators.tga"]=(512,128)
    result.update({"KekTok/Veil.tga": (128,256), "KekTok/Marks.tga": (512,512),
                   "KekTok/Sheet.tga": (256,256)})
    result.update({"WarTalk/Cast.tga": (1024,1024), "WarTalk/Props.tga": (1024,1024),
                   "MatchUI/Bloom.tga": (512,1024), "MatchUI/Veil.tga": (512,512),
                   "MatchUI/Marks.tga": (256,256), "MatchUI/Voucher.tga": (512,64),
                   "Phone/Radio.tga": (128,128), "Phone/Violet.tga": (512,1024),
                   "Phone/Optics.tga": (256,256)})
    return result


TGA = textures()


def inventory():
    files = {PREFIX + name for name in ["iPeel.toc", "Bindings.xml", *MODULES]}
    files.update(MEDIA + name for name in [*TGA, *ALBUM, *SOUNDS, *MUSIC, "BarlowCondensed-Bold.ttf", "BarlowCondensed-OFL.txt"])
    files.update(PREFIX + "Apps/Art/" + name for name in APP_ART)
    files.update(PREFIX + "Apps/" + name for name in ("LICENSE", "NOTICE.txt"))
    require(len(files) == len({name.casefold() for name in files}) == 855, "Review file inventory")
    return files


def committed_files():
    """Read only blobs named by the pinned commit, never local recordings."""
    def git(*args, **kwargs):
        return subprocess.check_output(["git", *args], cwd=ROOT, **kwargs)

    sha = git("rev-parse", "--verify", "HEAD^{commit}").decode().strip()
    tree = git("ls-tree", "-rz", sha, "--", PREFIX, PUBLIC_CUE)
    entries = {}
    for row in tree.rstrip(b"\0").split(b"\0"):
        info, name = row.split(b"\t", 1)
        mode, kind, oid = info.split()
        require(mode == b"100644" and kind == b"blob", "Unexpected entry type in kit sources")
        entries[name.decode("utf-8")] = oid
    expected = inventory() | {PUBLIC_CUE}
    require(set(entries) == expected, f"Review runtime changes: {sorted(set(entries) ^ expected)}")

    # A single batch avoids starting a separate Git process for every portrait.
    query = b"".join(oid + b"\n" for oid in entries.values())
    contents = {}
    with io.BytesIO(git("cat-file", "--batch", input=query)) as stream:
        for path, expected_oid in entries.items():
            oid, kind, length = stream.readline().split()
            require(oid == expected_oid and kind == b"blob", path)
            contents[path] = stream.read(int(length))
            require(len(contents[path]) == int(length) and stream.read(1) == b"\n", path)
        require(not stream.read(1), "Unexpected Git output")
    return sha, contents


def validate_music(contents):
    require(contents[PREFIX + "LocalMusic.lua"].decode("utf-8-sig").splitlines() == [
        "local _,P=...", "P.localMusic={}",
    ], "Private music index is not distributable")
    icon = contents[MEDIA + "Phone/music.tga"]
    require(hashlib.sha256(icon).hexdigest() == MUSIC_ICON_DIGEST, "Review SpotiFight icon")
    for name, digest in MUSIC.items():
        data = contents[MEDIA + name]
        require(data.startswith(b"OggS") and data[28:35] == b"\x01vorbis", name)
        require(hashlib.sha256(data).hexdigest() == digest, f"Unexpected public track bytes in {name}")


def validate_manifest(data):
    toc = data.decode("utf-8-sig").splitlines()
    require([line.replace("\\", "/") for line in toc if line and not line.startswith("#")] == MODULES, "Review module order")
    for key, value in {
        "Interface": "16001",
        "AllowLoadGameType": "camelot",
        "SavedVariables": "PingfistWelcomeDB, iPeelBankDB",
        "SavedVariablesPerCharacter": "PingfistDB",
        "IconTexture": r"Interface\AddOns\iPeel\Media\Phone\Key.tga",
    }.items():
        fields = [line for line in toc if re.match(rf"##\s*{key}\s*:", line, re.I)]
        require(fields == [f"## {key}: {value}"], key)
    versions = [line for line in toc if re.match(r"##\s*Version\s*:", line, re.I)]
    require(len(versions) == 1 and re.fullmatch(r"## Version: \d+\.\d+\.\d+(?:-[\w.]+)?", versions[0]), "Version")
    return versions[0][12:]


def validate_edition(data):
    require(hashlib.sha256(data).hexdigest() == NEWS_DIGEST, "Review public news edition")


def validate_art(name, data):
    require(hashlib.sha256(data).hexdigest() == CITY_ART[name][2], f"Review public art: {name}")


def validate(contents):
    expected = inventory() | {PUBLIC_CUE}
    require(set(contents) == expected, f"Review kit sources: {sorted(set(contents) ^ expected)}")
    require(all(contents.values()), "Empty file")
    validate_music(contents)
    version = validate_manifest(contents[PREFIX + "iPeel.toc"])
    validate_edition(contents[PREFIX + "Apps/NewsEdition.lua"])
    for name in CITY_ART:
        validate_art(name, contents[MEDIA + name])
    for name in MODULES:
        body = contents[PREFIX + name].decode("utf-8-sig")
        require(body.strip() and "\x00" not in body and chr(8212) not in body, name)
    require(contents[PREFIX + "LocalPhotos.lua"].decode("utf-8-sig").splitlines() == [
        "-- Empty on distribution. tools/import-photos.py supplies local entries only.",
        "local _,P=...", "P.LocalPhotos={}",
    ], "Private camera index is not distributable")
    bindings = ET.fromstring(contents[PREFIX + "Bindings.xml"])
    ids = "TOGGLE INDEX NEXT PREV FOCUS USE BACK REPORT".split()
    require([node.get("name") for node in bindings] == ["PINGFIST_" + key for key in ids] +
            ["CLICK iPeelRitualButton:LeftButton"], "Review binding IDs")

    textures = {MEDIA + name: size for name, size in TGA.items()}
    textures.update({PREFIX + "Apps/Art/" + name: size for name, size in APP_ART.items()})
    for name, (width, height) in textures.items():
        data = contents[name]
        require(len(data) == 18 + width * height * 4, name)
        require(struct.unpack_from("<BBB9xHHBB", data) == (0, 0, 2, width, height, 32, 8), name)
        require(any(data[21::4]), f"Empty alpha channel in {name}")
    portraits = set()
    for name, size in ALBUM.items():
        data = contents[MEDIA + name]
        payload = size * size // 2
        require(len(data) == 1172 + payload, name)
        require(struct.unpack_from("<4sI4BII", data) == (b"BLP2", 1, 2, 0, 0, 0, size, size), name)
        require(struct.unpack_from("<16I", data, 20) == (1172,) + (0,) * 15, name)
        require(struct.unpack_from("<16I", data, 84) == (payload,) + (0,) * 15, name)
        portraits.add(hashlib.sha256(data[1172:]).digest())
    require(len(portraits) == len(ALBUM), "Duplicate album art")
    require(hashlib.sha256(contents[MEDIA + "BarlowCondensed-Bold.ttf"]).hexdigest() == FONT_DIGEST, "Font")
    require(b"SIL OPEN FONT LICENSE Version 1.1" in contents[MEDIA + "BarlowCondensed-OFL.txt"], "Font license")
    cues = hashlib.sha256()
    for name in sorted(SOUNDS):
        data = contents[MEDIA + name]
        require(data.startswith(b"OggS") and data[29:35] == b"vorbis", name)
        cues.update(name.encode() + b"\0" + data)
    require(cues.hexdigest() == SOUNDS_DIGEST, "Unexpected public cue bytes")
    require(hashlib.sha256(contents[PUBLIC_CUE]).hexdigest() == CUE_DIGEST, "Unexpected knockout effect")
    return version


def public_kit(sources):
    version = validate(sources)
    contents = dict(sources)
    contents[MEDIA + "KO.ogg"] = contents.pop(PUBLIC_CUE)
    for slot, original in REPLACEMENTS.items():
        for suffix in (".ogg", "Soft.ogg"):
            contents[MEDIA + slot + suffix] = sources[MEDIA + original + suffix]
    require(len(contents) == len({name.casefold() for name in contents}) == 868, "Review public kit")
    require(sum(map(len,contents.values())) < 1_000_000_000, "Runtime exceeds the 1 GB budget")
    return version, contents


def write_archive(dest, contents):
    with zipfile.ZipFile(dest, "w") as archive:
        for path, data in sorted(contents.items()):
            item = zipfile.ZipInfo(path, (1980, 1, 1, 0, 0, 0))
            item.create_system = 3
            item.external_attr = 0o100644 << 16
            archive.writestr(item, data, compress_type=zipfile.ZIP_DEFLATED, compresslevel=9)
    with zipfile.ZipFile(dest) as archive:
        require(archive.namelist() == sorted(contents), "Unexpected archive layout")
        for name, expected in contents.items():
            require(archive.read(name) == expected, name)


def build():
    sha, sources = committed_files()
    version, contents = public_kit(sources)
    dest = ROOT / "dist" / f"iPeel-{version}-{sha[:8]}-test.zip"
    dest.parent.mkdir(exist_ok=True)
    write_archive(dest, contents)
    print(f"{dest.name} · {len(contents)} files · {len(MODULES)} Lua modules · 13 public audio replacements")
    # Keep a comparable per-build record without inspecting private installations.
    import json
    sizes = {group: sum(len(data) for name,data in contents.items() if name.startswith(MEDIA+group+"/"))
             for group in ("Album", "Match", "WarTalk", "KekTok", "Music", "Phone", "EQuestFax", "MatchUI",
                           "Tablet", "Atlas", "Bank", "Craft", "News", "DailyCrit", "WorldMap")}
    report = dict(revision=sha, version=version, runtimeBytes=sum(map(len,contents.values())),
                  archiveBytes=dest.stat().st_size, limitBytes=1_000_000_000, mediaGroups=sizes)
    dest.with_suffix(".sizes.json").write_text(json.dumps(report, indent=2)+"\n", encoding="utf8")
    print(f"Installed {report['runtimeBytes']:,} bytes, download {report['archiveBytes']:,} bytes")
    print("SHA256", hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == "__main__":
    build()
