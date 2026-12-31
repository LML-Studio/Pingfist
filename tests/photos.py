"""Exercise the local index without a game, recorder, real screenshot or codec."""
from pathlib import Path
import runpy
import tempfile
from unittest.mock import patch

ROOT = Path(__file__).resolve().parents[1]
api = runpy.run_path(str(ROOT / 'tools/import-photos.py'))
read = api['read_index']
write = api['write_index']
empty = (ROOT / 'iPeel/LocalPhotos.lua').read_bytes()
manifest = (ROOT / "iPeel/iPeel.toc").read_bytes()
matches = api["matching_manifest"]
assert matches(manifest)
version = next(line for line in manifest.splitlines() if line.startswith(b"## Version:"))
for wrong in (manifest + b"\n## Version: other", manifest.replace(version, version + b"0"),
              manifest.replace(b"## Version:", b"-- ## Version:")):
    assert not matches(wrong)
assert read(empty) == [] and read(empty.replace(b'\r\n', b'\n')) == []
for bad in [b'print(1)', (api['HEADER'] + '    {key="../other"},\n}\n').encode()]:
    try:
        read(bad)
    except ValueError:
        continue
    raise AssertionError("Unsafe index")

def example(path):
    key = f"{int(path.name):032x}"
    return key, f'    {{key="{key}",ratio=1.777778,stamp="15:00:00"}},', key.encode()

with tempfile.TemporaryDirectory() as tmp:
    base = Path(tmp)
    (base/'Media').mkdir()
    idx = base/'LocalPhotos.lua'
    idx.write_bytes(empty)
    sources = [base/str(i) for i in range(21)]
    for f in sources:
        f.write_bytes(b"original")
    with patch.dict(write.__globals__, convert=example):
        assert write(base, sources[:-1]) == 20
        assert write(base, [sources[1], sources[-1]]) == 20
        rows = read(idx.read_bytes())
        assert len(set(rows)) == 20
        assert rows[:2] == [example(x)[1] for x in [sources[-1], sources[1]]]
        assert example(sources[0])[1] not in rows
        prior = idx.read_bytes()
        with patch.dict(api['GUARDS'], closed=lambda: api['require'](False, "playing")):
            try:
                write(base, [sources[0]], True)
            except ValueError as e:
                assert str(e) == 'playing'
            else:
                raise AssertionError("Open game accepted")
        names = set(base.iterdir())
        from unittest.mock import Mock
        guard = Mock(side_effect=[None, None, ValueError("client reopened")])
        with patch.dict(api['GUARDS'], closed=guard):
            try:
                write(base, [sources[1]], True)
            except ValueError as e:
                assert str(e) == "client reopened"
            else:
                raise AssertionError("Missed reopening")
        assert set(base.iterdir()) == names
        assert idx.read_bytes() == prior
        assert all(f.read_bytes() == b"original" for f in sources)
print("PASS private photo index, closed game guard, original files, invalid input and 20-photo rotation")

picker = runpy.run_path(str(ROOT / "tools/Camera Roll.pyw"))
with tempfile.TemporaryDirectory() as tmp:
    base = Path(tmp)
    client = base / "_forever_"
    src = client / "Screenshots"
    addon = client / "Interface/AddOns/iPeel"
    src.mkdir(parents=True)
    addon.mkdir(parents=True)
    (addon / "LocalPhotos.lua").write_bytes(empty)
    (addon / "iPeel.toc").write_bytes((ROOT / "iPeel/iPeel.toc").read_bytes())
    name = src / "WoWScrnShot_110125_010000.jpg"
    name.write_bytes(b"illustration")
    assert picker["selection"]([name]) == (addon, [name])
    for paths in [[], [name]*21, [base / name.name], [src / "other.png"], [name, base / name.name]]:
        try:
            picker["selection"](paths)
        except (ValueError, picker["guards"]["Refused"]):
            continue
        raise AssertionError("Accepted invalid camera selection")
    saved = picker["backup"](addon, base / "copies")
    assert (saved / "LocalPhotos.lua").read_bytes() == empty
    import sys
    from unittest.mock import MagicMock
    popup = MagicMock()
    with patch.dict(sys.modules, tkinter=popup), patch("shutil.which", return_value="available"), \
         patch.dict(picker["importer"], write_index=MagicMock()) as engine, \
         patch.dict(picker["guards"], closed=MagicMock(side_effect=ValueError("client open"))) as guards:
        popup.filedialog.askopenfilenames.return_value = []
        picker["start"]()
        guards["closed"].assert_not_called()
        popup.filedialog.askopenfilenames.return_value = [str(name)]
        popup.messagebox.askokcancel.return_value = False
        picker["start"]()
        guards["closed"].assert_not_called()
        popup.messagebox.askokcancel.return_value = True
        picker["start"]()
        guards["closed"].assert_called_once()
        engine["write_index"].assert_not_called()
        popup.messagebox.showerror.assert_called_once()
    assert (addon / "LocalPhotos.lua").read_bytes() == empty
print("PASS camera picker, backup, selection limits, cancel and closure before any write")
