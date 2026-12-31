"""Transcode project-owned WebP scenes to single-level 256px and 512px BC1 game textures.
All original 2:3 frames are preserved. The viewer supplies the display aspect.
Requires Pillow 12+ with DDS support. No web assets are read at runtime.
"""
import io
import sys
from pathlib import Path
from struct import pack
from PIL import Image

root = Path(__file__).resolve().parents[1]
out = root / "iPeel/Media/Album"
out.mkdir(exist_ok=True)
files = sorted((root/"storyboard/art/partners").glob("*.webp"))
assert len(files)==192
dates = sorted((root/"storyboard/art/dates").glob("*.webp"))
assert len(dates)==160
originals = [] if "--dates" in sys.argv else [*files,root/"storyboard/art/romance.png"]
for file in [*originals,*dates]:
    sheet = file.suffix == ".png"
    size = 1024 if sheet else 256 if file in dates else 512
    with Image.open(file) as image:
        if size==256:
            assert image.size==(256,256)
        elif not sheet:
            assert image.width*3 == image.height*2
        data=io.BytesIO()
        rgb=image.convert("RGB")
        if rgb.size!=(size,size):
            rgb=rgb.resize((size,size),Image.Resampling.LANCZOS)
        rgb.save(data,"DDS",pixel_format="DXT1")
    blocks=data.getvalue()[128:]
    assert len(blocks)==size*size//2
    header=pack("<4sIBBBBII",b"BLP2",1,2,0,0,0,size,size)+pack("<I",1172)+bytes(60)+pack("<I",len(blocks))+bytes(60+1024)
    (out/(file.stem+".blp")).write_bytes(header+blocks)
print(len(originals), "legacy sheets and scenes,",len(dates),"new square photos transcoded")
