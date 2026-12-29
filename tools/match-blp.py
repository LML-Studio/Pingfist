"""Encode the 25 original portrait and class contact sheets. No personal files."""
import io
from pathlib import Path
from struct import pack
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]


def transcode(src, dest):
    # Artwork uses 4 x 5 positions. The phone samples a UV cell and restores its aspect.
    stream = io.BytesIO()
    with Image.open(src) as image:
        if image.size != (1024, 1280):
            raise ValueError("Expected a portrait contact sheet")
        image.convert("RGB").resize((1024,1024), Image.Resampling.LANCZOS).save(stream,"DDS",pixel_format="DXT1")
    blocks = stream.getvalue()[128:]
    if len(blocks) != 524288:
        raise ValueError("Unexpected block count")
    header = pack("<4sIBBBBII",b"BLP2",1,2,0,0,0,1024,1024) + pack("<I",1172) + bytes(60)
    dest.write_bytes(header + pack("<I", len(blocks)) + bytes(1084) + blocks)


if __name__ == "__main__":
    target = ROOT / "iPeel/Media/Match"
    target.mkdir(exist_ok=True)
    for index in range(25):
        transcode(ROOT / f"storyboard/art/match/{index:02}.webp", target / f"{index:02}.blp")
    print("Encoded 320 character and 180 class scenes in 25 BC1 sheets")
