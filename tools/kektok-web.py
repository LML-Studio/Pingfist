"""Encode the three silent local films from the same padded cells the native player reads."""
from pathlib import Path
import subprocess

root = Path(__file__).resolve().parents[1]
out = root / "storyboard/phone/films"
out.mkdir(exist_ok=True)
for film in (5, 6, 7):
    frames = bytearray()
    for sheet in range(1, 10):
        data = (root / f"iPeel/Media/KekTok/K{film:02}_{sheet:02}.tga").read_bytes()
        assert len(data) == 18 + 4 * 1024 * 1024 and data[12:18] == bytes((0, 4, 0, 4, 32, 8))
        for cell in range(8):
            x, y = cell % 4 * 256 + 10, cell // 4 * 512 + 56
            for line in range(y, y + 400):
                offset = 18 + ((1023 - line) * 1024 + x) * 4
                frames.extend(data[offset:offset + 235 * 4])
    result = subprocess.run(["ffmpeg", "-nostdin", "-loglevel", "error", "-f", "rawvideo",
                             "-pix_fmt", "bgra", "-s", "235x400", "-r", "12", "-i", "-",
                             "-an", "-vf", "tile=8x9", "-frames:v", "1", "-c:v", "libwebp",
                             "-q:v", "85", "-f", "webp", "-"], input=frames, check=True, stdout=subprocess.PIPE)
    assert result.stdout[:4] == b"RIFF" and result.stdout[8:12] == b"WEBP"
    (out / f"{film}.webp").write_bytes(result.stdout)
    print(film, len(result.stdout))
