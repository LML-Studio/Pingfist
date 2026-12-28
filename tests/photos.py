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
        assert idx.read_bytes() == prior
        assert all(f.read_bytes() == b"original" for f in sources)
print("PASS private photo index, closed game guard, original files, invalid input and 20-photo rotation")
