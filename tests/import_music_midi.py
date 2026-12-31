"""Single-note MIDI fixtures for SpotiFight Studio. No player data or devices."""
from array import array
from pathlib import Path
import struct
import sys
import tempfile
import unittest
import wave


sys.path.insert(0, str(Path(__file__).resolve().parents[1] / "tools" / "SpotiFight"))
from midi_render import MAX_BYTES, RATE, render_midi


def midi(*tracks, form=0, division=96):
    header = struct.pack(">4sIHHH", b"MThd", 6, form, len(tracks), division)
    return header + b"".join(struct.pack(">4sI", b"MTrk", len(t)) + t for t in tracks)


ON = b"\x00\x90\x45\x60"
OFF = b"\x60\x80\x45\x00"
END = b"\x00\xff\x2f\x00"


class MidiRender(unittest.TestCase):
    def setUp(self):
        folder = tempfile.TemporaryDirectory()
        self.addCleanup(folder.cleanup)
        self.source = Path(folder.name) / "one note.midi"
        self.target = self.source.with_suffix(".wav")

    def samples(self, data):
        self.source.write_bytes(data)
        render_midi(self.source, self.target)
        self.assertEqual(self.source.read_bytes(), data)
        with wave.open(str(self.target)) as audio:
            self.assertEqual(audio.getparams()[:3], (1, 2, RATE))
            pcm = array("h", audio.readframes(audio.getnframes()))
        self.target.unlink()
        self.assertEqual(max(map(abs, pcm)), 27000)
        return pcm

    def test_note_and_running_status(self):
        pcm = self.samples(midi(ON + OFF + END))
        self.assertEqual(len(pcm), RATE // 2)
        self.assertEqual(pcm, self.samples(midi(ON + b"\x60\x45\x00" + END)))
        self.assertEqual((pcm[0], pcm[-1]), (0, 0))
        crossings = sum(a <= 0 < b for a, b in zip(pcm, pcm[1:]))
        self.assertAlmostEqual(crossings, 220, delta=1)  # A4 over half a second.

    def test_tempo_track_and_simultaneous_voices(self):
        # One beat at the default tempo, then one beat at 1,000,000 us per beat.
        conductor = b"\x60\xff\x51\x03\x0f\x42\x40" + END
        held = ON + b"\x81\x40\x45\x00" + END
        other = b"\x00\xc1\x30\x00\x91\x45\x40\x60\x81\x45\x00" + END
        solo = self.samples(midi(conductor, held, form=1))
        mixed = self.samples(midi(conductor, held, other, form=1))
        self.assertEqual(len(mixed), RATE * 3 // 2)
        self.assertNotEqual(mixed[:5000], solo[:5000])
        self.assertTrue(any(mixed[-1000:]))

    def test_percussion_and_programs(self):
        keys = self.samples(midi(ON + OFF + END))
        strings = self.samples(midi(b"\x00\xc0\x30" + ON + OFF + END))
        self.assertNotEqual(keys, strings)
        drum = self.samples(midi(b"\x00\x99\x24\x70\x60\x89\x24\x00" + END))
        self.assertTrue(any(drum[:1000]))
        self.assertFalse(any(drum[RATE // 5:]))
        short = self.samples(midi(b"\x00\x99\x24\x70\x04\xff\x2f\x00"))
        self.assertEqual((short[0], short[-1]), (0, 0))

    def test_sustain_and_release(self):
        pressed = b"\x00\xb0\x40\x7f" + ON + OFF
        for event in (b"\x40\x00", b"\x78\x00", b"\x79\x00"):
            pcm = self.samples(midi(pressed + b"\x60\xb0" + event + b"\x60\xff\x2f\x00"))
            self.assertTrue(any(pcm[RATE // 2:RATE]))
            self.assertFalse(any(pcm[RATE:]))

    def test_skip_inert_metadata_and_sysex(self):
        data = b"\x00\xff\x01\x05hello\x00\xf0\x04\x7d\x01\x02\xf7"
        self.assertEqual(self.samples(midi(data + ON + OFF + END)),
                         self.samples(midi(ON + OFF + END)))

    def test_protect_existing_output(self):
        self.source.write_bytes(midi(ON + OFF + END))
        self.target.write_bytes(b"keep")
        with self.assertRaises(FileExistsError):
            render_midi(self.source, self.target)
        self.assertEqual(self.target.read_bytes(), b"keep")

    def test_reject_invalid_or_excessive_files(self):
        cases = {
            "junk": b"no file",
            "format 2": midi(ON + OFF + END, form=2),
            "bad track count": midi(ON + OFF + END, END),
            "SMPTE": midi(ON + OFF + END, division=0xE728),
            "zero ticks": midi(ON + OFF + END, division=0),
            "missing end": midi(ON + OFF),
            "truncated": midi(ON + OFF + END)[:-1],
            "trailing data": midi(ON + OFF + END) + b"extra",
            "trailing track data": midi(ON + OFF + END + b"extra"),
            "zero tempo": midi(b"\x00\xff\x51\x03\x00\x00\x00" + ON + OFF + END),
            "bad meta": midi(b"\x00\xff\xff\x00" + ON + OFF + END),
            "event limit": midi(b"\x00\xc0\x00" * 200_000 + ON + OFF + END),
            "running status": midi(b"\x00\x45\x70" + ON + OFF + END),
            "invalid data": midi(b"\x00\x90\x45\x89" + ON + OFF + END),
            "bad delta": midi(b"\x81\x81\x81\x81" + ON + OFF + END),
            "silent": midi(END),
            "muted": midi(b"\x00\xb0\x07\x00" + ON + OFF + END),
            "size": bytes(MAX_BYTES + 1),
            "duration": midi(ON + b"\x82\x00\x80\x45\x00" + END),
            "polyphony": midi(ON * 129 + OFF + END),
            "density": midi(ON * 128 + b"\xbc\x00\x80\x45\x00" + END),
        }
        for name, data in cases.items():
            with self.subTest(name=name):
                self.source.write_bytes(data)
                with self.assertRaises(ValueError):
                    render_midi(self.source, self.target, max_seconds=1 if name == "duration" else 600)
                self.assertFalse(self.target.exists())
                self.assertEqual(self.source.read_bytes(), data)


if __name__ == "__main__":
    unittest.main()
