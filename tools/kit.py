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
SOUNDS_DIGEST = "0afa1b51411ca803e199c929aebe13c3d5d4056250270ab3561a19104b4a8988"
FONT_DIGEST = "e476562ec9c1e16cf16475895b511f08c804f438cc9a9f80a44ea50a0eeb5b65"
MUSIC_ICON_DIGEST = "47ec189355cf6ef1c72f26cbb631e941dff5efaf6389b442f6934232de4f90d5"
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
    "Field Board Dashboard Panels Integration Alerts Phone Texts Courtship Heart Home WarTalk "
    "LocalMusic Music MusicUI Factions Insights Inbox Dial Atlas "
    "Social Contacts Clock LocalPhotos Camera Launchers Device FieldCheck "
    "Apps/Core Apps/Network Apps/Driver Apps/Bell Apps/ExtrasRoutes Apps/Extras Apps/ExtrasMeals "
    "Apps/ExtrasField Apps/Rider Apps/World Apps/Journey Apps/Legacy Apps/Provider Apps/TravelTools "
    "Apps/Passport Apps/Native Main"
).split()]
APP_ART = {f"{name}.tga": (64, 64) for name in (
    "bag bell bolt box bread cloche clock close coin compass crew dot flight map meal more "
    "pin portal receipt rune search shield star ticket tram water"
).split()}
APP_ART.update({f"{name}.tga": (128, 128) for name in ("doughdash", "folder", "soulber", "tile")})
APP_ART.update({f"{name}.tga": (512, 128) for name in ("routes", "kitchen", "counter")})
APP_ART["button.tga"] = (256, 64)
SOUNDS = [name + suffix + ".ogg"
          for name in "Blocked Call Cleanse Mend Shield TapA TapB TapC Focus Double Surge Buzz".split()
          for suffix in ("", "Soft")] + ["KOSoft.ogg"]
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
        (128, 64): "Phone/Pill",
        (128, 128): "ABA ABH AVA AVH DSA DSH WSGA WSGH Phone/App EQuestFax/Mark EQuestFax/Laurel EQuestFax/Wanted",
        (256, 64): "DashSelected DashTab Plate Phone/Row",
        (256, 128): "Alive Hot Key Sky Phone/Card",
        (256, 256): "DashGlyphs DashRing Keys Moves Sites Phone/Peel256",
        (512, 16): "DashGauge Phone/Rail",
        (512, 128): "Call DashFlash Portrait",
        (512, 256): "KO0 KO1 KO2 Atlas/Glyphs EQuestFax/Note",
        (512, 512): "AB AV DashPane DS Edge Heat WSG Phone/DialFace",
        (512, 1024): "Speech EQuestFax/Files Phone/Back Phone/Boot Phone/Dusk Phone/Lagoon Phone/Lake Phone/Light Phone/Lock Phone/Night",
        (1024, 512): "DashHeroes",
        (1024, 1024): "DashFrame DashSlices",
    }
    result = {f"{name}.tga": size for size, names in sizes.items() for name in names.split()}
    for name in "call camera clock contacts map match messages music photos reputation settings stats media wartalk".split():
        result[f"Phone/{name}.tga"] = (128, 128)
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
                   for slot in range(1,5) for page in range(1,10)})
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
    require(len(files) == len({name.casefold() for name in files}) == 738, "Review file inventory")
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


def validate(contents):
    expected = inventory() | {PUBLIC_CUE}
    require(set(contents) == expected, f"Review kit sources: {sorted(set(contents) ^ expected)}")
    require(all(contents.values()), "Empty file")
    validate_music(contents)
    toc = contents[PREFIX + "iPeel.toc"].decode("utf-8-sig").splitlines()
    require([line.replace("\\", "/") for line in toc if line and not line.startswith("#")] == MODULES, "Review module order")
    for key, value in {
        "Interface": "16001",
        "AllowLoadGameType": "camelot",
        "SavedVariables": "PingfistWelcomeDB",
        "SavedVariablesPerCharacter": "PingfistDB",
        "IconTexture": r"Interface\AddOns\iPeel\Media\Phone\Key.tga",
    }.items():
        require([line for line in toc if line.startswith(f"## {key}:")] == [f"## {key}: {value}"], key)
    versions = [line[12:] for line in toc if line.startswith("## Version: ")]
    require(len(versions) == 1 and re.fullmatch(r"\d+\.\d+\.\d+(?:-[\w.]+)?", versions[0]), "Version")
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
    return versions[0]


def public_kit(sources):
    version = validate(sources)
    contents = dict(sources)
    contents[MEDIA + "KO.ogg"] = contents.pop(PUBLIC_CUE)
    for slot, original in REPLACEMENTS.items():
        for suffix in (".ogg", "Soft.ogg"):
            contents[MEDIA + slot + suffix] = sources[MEDIA + original + suffix]
    require(len(contents) == len({name.casefold() for name in contents}) == 751, "Review public kit")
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
             for group in ("Album", "Match", "WarTalk", "KekTok", "Music", "Phone", "EQuestFax", "MatchUI", "Tablet", "Atlas")}
    report = dict(revision=sha, version=version, runtimeBytes=sum(map(len,contents.values())),
                  archiveBytes=dest.stat().st_size, limitBytes=1_000_000_000, mediaGroups=sizes)
    dest.with_suffix(".sizes.json").write_text(json.dumps(report, indent=2)+"\n", encoding="utf8")
    print(f"Installed {report['runtimeBytes']:,} bytes, download {report['archiveBytes']:,} bytes")
    print("SHA256", hashlib.sha256(dest.read_bytes()).hexdigest())


if __name__ == "__main__":
    build()
