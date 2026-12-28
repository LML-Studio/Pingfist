"""Transcode project-owned WebP scenes to single-level 512px BC1 game textures.
All original 2:3 frames are preserved. The viewer supplies the display aspect.
Requires Pillow 12+ with DDS support. No web assets are read at runtime.
"""
import io
from pathlib import Path
from struct import pack
from PIL import Image

root = Path(__file__).resolve().parents[1]
out = root / "iPeel/Media/Album"
out.mkdir(exist_ok=True)
files = sorted((root/"storyboard/art/partners").glob("*.webp"))
assert len(files)==192
for file in [*files,root/"storyboard/art/romance.png"]:
    sheet = file.suffix == ".png"
    size = 1024 if sheet else 512
    with Image.open(file) as image:
        if not sheet:
            assert image.width*3 == image.height*2
        data=io.BytesIO()
        image.convert("RGB").resize((size,size),Image.Resampling.LANCZOS).save(data,"DDS",pixel_format="DXT1")
    blocks=data.getvalue()[128:]
    assert len(blocks)==size*size//2
    header=pack("<4sIBBBBII",b"BLP2",1,2,0,0,0,size,size)+pack("<I",1172)+bytes(60)+pack("<I",len(blocks))+bytes(60+1024)
    (out/(file.stem+".blp")).write_bytes(header+blocks)
print("192 photos and 16 portraits transcoded")
