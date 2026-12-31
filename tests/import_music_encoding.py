"""Offline SpotiFight codec fixtures. Run with Python 3.10+ and FFmpeg on PATH."""
from array import array
import json
import os
from pathlib import Path
import subprocess
import sys
import tempfile
import unittest
from unittest.mock import patch

sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "SpotiFight"))
import encode_audio as codec


TAGS = {"title": 'A "tone" |c or \\', "artist": "Épreuve", "album": "Private record"}


def tone(path, length="1.235", encoder=None):
    # A single test oscillator. Never read music from a library or a client.
    cmd = ["ffmpeg", "-nostdin", "-v", "error", "-n", "-f", "lavfi",
           "-i", f"sine=frequency=343:sample_rate=32000:duration={length}"]
    for name, value in TAGS.items():
        cmd += ["-metadata", f"{name}={value}"]
    cmd += ["-metadata", "comment=Keep this private"]
    if encoder:
        cmd += ["-c:a", encoder]
    subprocess.run([*cmd, str(path)], check=True, timeout=20)


class Encoding(unittest.TestCase):
    def setUp(self):
        work = tempfile.TemporaryDirectory()
        self.addCleanup(work.cleanup)
        self.root = Path(work.name)
        self.output = self.root / "result.ogg"

    def check_audio(self, path, seconds):
        info = json.loads(subprocess.check_output(
            ["ffprobe", "-v", "error", "-show_entries",
             "stream=codec_name,channels,sample_rate,duration:stream_tags:format_tags",
             "-of", "json", str(path)], timeout=10))
        self.assertEqual(len(info["streams"]), 1)
        stream = info["streams"][0]
        self.assertEqual(stream["codec_name"], "vorbis")
        self.assertEqual((stream["sample_rate"], stream["channels"]), ("44100", 2))
        self.assertEqual(round(float(stream["duration"]), 3), seconds)
        self.assertFalse(info["format"].get("tags"))
        self.assertFalse(stream.get("tags"))
        samples = array("h", subprocess.check_output(
            ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", str(path),
             "-ac", "1", "-f", "s16le", "pipe:1"], timeout=10))
        self.assertGreater(max(map(abs, samples)), 1000)
        self.assertLess(abs(len(samples) / 44100 - seconds), .015)

    def test_audio_inputs_tags_and_repeatable_output(self):
        for suffix, encoder in ((".WAV", None), (".mp3", "libmp3lame"), (".ogg", "libvorbis")):
            with self.subTest(suffix=suffix):
                source = self.root / ("- tone #1 (café) & 2" + suffix)
                output = self.root / (suffix[1:] + ".ogg")
                tone(source, encoder=encoder)
                original = source.read_bytes()
                seconds, tags = codec.convert(source, output)
                self.assertEqual(tags, TAGS)
                self.assertEqual(seconds, 1.235)
                self.assertEqual(source.read_bytes(), original)
                self.check_audio(output, seconds)
                if suffix == ".WAV":
                    codec.convert(source, self.output)
                    self.assertEqual(output.read_bytes(), self.output.read_bytes())

    def test_one_second_midi(self):
        # SMF 0 with one isolated note held for 192 ticks at 96 ticks per quarter.
        for suffix in (".mid", ".MIDI"):
            source = self.root / ("note" + suffix)
            track = bytes.fromhex("00 90 45 50 81 40 80 45 00 00 ff 2f 00")
            data = b"MThd" + bytes.fromhex("00000006 0000 0001 0060") + b"MTrk"
            source.write_bytes(data + len(track).to_bytes(4, "big") + track)
            output = self.root / (source.name + ".ogg")
            self.assertEqual(codec.convert(source, output), (1.0, {}))
            self.check_audio(output, 1.0)
        self.assertFalse(list(self.root.rglob("*.wav")))

    def test_duration_bounds_and_failure_cleanup(self):
        stream = dict(codec_name="vorbis", sample_rate="44100", channels=2, time_base="1/44100")
        shortest = self.root / "short.ogg"
        tone(shortest, "0.5", "libvorbis")
        self.assertEqual(codec.convert(shortest, self.root / "short-copy.ogg"), (.5, TAGS))
        for frames, expected in ((22050, .5), (26460000, 600)):
            self.assertEqual(codec._duration(dict(stream, duration_ts=frames)), expected)
        for frames in (22049, 26460001):
            with self.assertRaises(ValueError):
                codec._duration(dict(stream, duration_ts=frames))
        for length in ("0.4", "2.5"):
            source = self.root / f"{length}.wav"
            tone(source, length)
            with patch.object(codec, "MAX_SECONDS", 1), self.assertRaisesRegex(ValueError, "seconds"):
                codec.convert(source, self.output)
            self.assertFalse(self.output.exists())
        self.assertFalse(any(p.is_dir() for p in self.root.iterdir()))

    def test_reject_bad_audio_disguised_playlists_and_unsupported_ogg(self):
        for ext in ("wav", "mp3", "ogg", "mid", "m3u8"):
            source = self.root / f"private.{ext}"
            source.write_bytes(b"#EXTM3U\n#EXTINF:5,\nfile:another.wav\n")
            with self.assertRaises(ValueError) as error:
                codec.convert(source, self.output)
            self.assertNotIn("private", str(error.exception))
            self.assertFalse(self.output.exists())
        for ext in ("ogg", "wav"):
            source = self.root / f"truncated.{ext}"
            tone(source, "2.4")
            source.write_bytes(source.read_bytes()[:-120])
            with self.assertRaises(ValueError):
                codec.convert(source, self.output)
        source = self.root / "opus.ogg"
        tone(source, encoder="libopus")
        with self.assertRaisesRegex(ValueError, "Vorbis"):
            codec.convert(source, self.output)
        self.assertFalse(self.output.exists())

    def test_preserve_existing_output_and_handle_tool_failures(self):
        source = self.root / "tone.wav"
        tone(source)
        self.output.write_bytes(b"keep")
        with self.assertRaisesRegex(ValueError, "already exists"):
            codec.convert(source, self.output)
        self.assertEqual(self.output.read_bytes(), b"keep")
        new = self.root / "new.ogg"
        with patch.dict(os.environ, PATH=""), self.assertRaisesRegex(RuntimeError, "PATH"):
            codec.convert(source, new)
        with patch.object(subprocess, "run", side_effect=subprocess.TimeoutExpired("ffprobe", 30)):
            with self.assertRaisesRegex(RuntimeError, "timed out"):
                codec.convert(source, new)
        self.assertFalse(new.exists())


if __name__ == "__main__":
    unittest.main()
