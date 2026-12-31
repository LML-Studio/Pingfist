"""Small offline synthesizer for player-supplied Standard MIDI files.

Use a WAV export from the original instruments when their exact sound matters.
This renders notes with simple local voices. It never sends MIDI to a device.
"""
from array import array
from dataclasses import dataclass
from fractions import Fraction
from functools import cache
from io import BytesIO
from itertools import cycle
from math import exp, sin, tau
from pathlib import Path
from random import Random
import wave


RATE = 32_000
MAX_BYTES = 4 * 1024 * 1024
MAX_EVENTS = 200_000


class _Reader(BytesIO):
    def take(self, size):
        data = self.read(size)
        if len(data) != size:
            raise ValueError("Incomplete MIDI file.")
        return data

    def number(self, size=1):
        return int.from_bytes(self.take(size), "big")

    def variable(self):
        value = 0
        for _ in range(4):
            byte = self.number()
            value = (value << 7) | (byte & 127)
            if byte < 128:
                return value
        raise ValueError("Invalid variable-length MIDI value.")


def _track(data, events):
    track = _Reader(data)
    tick = running = 0
    while track.tell() < len(data):
        if len(events) >= MAX_EVENTS:
            raise ValueError("MIDI files can contain up to 200,000 events.")
        tick += track.variable()
        first = track.number()
        if first == 0xFF:
            running = 0
            kind = track.number()
            if kind >= 128:
                raise ValueError("Invalid MIDI meta event.")
            body = track.take(track.variable())
            if kind == 0x2F:
                if body or track.tell() != len(data):
                    raise ValueError("Invalid MIDI track ending.")
                events.append((tick, 0, 0, 0))
                return
            if kind == 0x51:
                if len(body) != 3 or not any(body):
                    raise ValueError("Invalid MIDI tempo.")
                events.append((tick, 0xFF, int.from_bytes(body, "big"), 0))
                continue
        elif first in (0xF0, 0xF7):
            running = 0
            track.take(track.variable())  # Discard SysEx, including device commands.
        else:
            if 0x80 <= first <= 0xEF:
                running = first
                first = track.number()
            second = 0 if 0xC0 <= running <= 0xDF else track.number()
            if not running or first >= 128 or second >= 128:
                raise ValueError("Invalid MIDI channel message.")
            events.append((tick, running, first, second))
            continue
        # Count even ignored messages against the work limit.
        events.append((tick, 0, 0, 0))
    raise ValueError("Missing MIDI track ending.")


def _events(data):
    src = _Reader(data)
    if src.take(4) != b"MThd" or src.number(4) != 6:
        raise ValueError("Expected a Standard MIDI file.")
    form, count, division = src.number(2), src.number(2), src.number(2)
    if form not in (0, 1) or not 1 <= count <= 128 or (form == 0 and count != 1):
        raise ValueError("Use MIDI format 0 or 1 with up to 128 tracks.")
    if not 1 <= division < 0x8000:
        raise ValueError("Use MIDI ticks per beat instead of SMPTE time.")
    events = []
    for _ in range(count):
        if src.take(4) != b"MTrk":
            raise ValueError("Missing MIDI track.")
        _track(src.take(src.number(4)), events)
    if src.tell() != len(data):
        raise ValueError("Unexpected data after the MIDI tracks.")
    events.sort(key=lambda event: event[0])  # Preserve track and message order at each tick.
    return division, events


@dataclass(slots=True, eq=False)
class _Note:
    channel: int
    key: int
    program: int
    level: float
    start: int
    end: int = 0
    held: bool = True


def _score(division, events, max_seconds):
    programs, volume, expression, pedal = [0] * 16, [127] * 16, [127] * 16, [False] * 16
    notes, active = [], []
    tempo = 500_000  # Microseconds per quarter note until a tempo event.
    previous = elapsed = frame = 0
    for tick, status, key, value in events:
        elapsed += (tick - previous) * tempo
        previous = tick
        if elapsed > max_seconds * division * 1_000_000:
            raise ValueError(f"MIDI exceeds {max_seconds} seconds.")
        frame = elapsed * RATE // (division * 1_000_000)
        op, ch = status >> 4, status & 15
        if status == 0xFF:
            tempo = key
        elif op == 0xC:
            programs[ch] = key
        elif op == 0x9 and value:
            level = value * volume[ch] * expression[ch] / 127**3
            note = _Note(ch, key, programs[ch], level, frame)
            notes.append(note)
            if ch == 9:  # Channel 10 percussion uses short one-shot sounds.
                note.end = frame + RATE // 5
            else:
                active.append(note)
                if len(active) > 128:
                    raise ValueError("MIDI exceeds 128 simultaneous melodic voices.")
        elif op in (0x8, 0x9, 0xB):
            if op != 0xB:  # Note off, including note on with velocity zero.
                for note in active:
                    if note.channel == ch and note.key == key and note.held:
                        note.held = False
                        break
            elif key == 7:
                volume[ch] = value
            elif key == 11:
                expression[ch] = value
            elif key == 64:
                pedal[ch] = value >= 64
            elif key == 121:
                expression[ch], pedal[ch] = 127, False
            elif key in (120, 123):
                for note in active:
                    if note.channel == ch:
                        note.held = False
            cut = op == 0xB and key == 120
            for note in active.copy():
                if note.channel == ch and not note.held and (cut or not pedal[ch]):
                    note.end = frame
                    active.remove(note)
    for note in active:
        note.end = frame
    for note in notes:
        note.end = min(note.end, frame)
    if sum(note.end - note.start for note in notes) > RATE * 4800:
        raise ValueError("MIDI is too dense. Export it to WAV first.")
    return frame, notes


# Harmonics for keys, plucked instruments, sustained voices and synths.
_PARTIALS = ((1, .26, .09), (1, .50, .22, .12), (1, .08, .31), (1, .36, .08, .24))


@cache
def _tone(family, key):
    frequency = 440 * 2 ** ((key - 69) / 12)
    # Fit a whole number of cycles in a small repeating table.
    ratio = Fraction(frequency / RATE).limit_denominator(8192)
    harmonics = [(n * tau * float(ratio), amp)
                 for n, amp in enumerate(_PARTIALS[family], 1) if n * frequency < RATE / 2]
    return array("f", (sum(amp * sin(step * i) for step, amp in harmonics)
                       for i in range(ratio.denominator)))


@cache
def _drum(key):
    noise = Random(key)
    pitch, hiss, decay = (75, .04, 21) if key in (35, 36) else (165, .6, 28)
    if key in (42, 44, 46, 49, 51):
        pitch, hiss, decay = 3600, .9, 43
    samples = array("f")
    for i in range(RATE // 5):
        t = i / RATE
        tone = sin(tau * pitch * t + 4 * (1 - exp(-70 * t)))
        samples.append(((1 - hiss) * tone + hiss * noise.uniform(-1, 1)) * exp(-decay * t))
    return samples


def _mix(pcm, note):
    length = note.end - note.start
    if length <= 0 or not note.level:
        return
    if note.channel == 9:
        # The track can end before the drum decays. Taper only this voice.
        samples = _drum(note.key)[:length]
        for i in range(min(length, RATE // 1000)):
            samples[i] *= i / (RATE // 1000)
        for i in range(min(length, RATE // 125)):
            samples[-1 - i] *= i / (RATE // 125)
        for i, sample in enumerate(samples):
            pcm[note.start + i] += note.level * sample
        return
    family = sum(note.program >= threshold for threshold in (24, 40, 80))
    source = cycle(_tone(family, note.key))
    attack, release = min(RATE // 250, length // 3), min(RATE // 80, length // 3)
    sustain = (.42, .24, .96, .75)[family]
    decay = min(RATE // 4, length - attack - release)
    for i in range(attack):
        pcm[note.start + i] += next(source) * note.level * i / attack
    for i in range(decay):
        pcm[note.start + attack + i] += next(source) * note.level * (1 - (1 - sustain) * i / decay)
    level = note.level * sustain
    for pos in range(note.start + attack + decay, note.end - release):
        pcm[pos] += next(source) * level
    for i in range(release):
        pcm[note.end - release + i] += next(source) * level * (release - i - 1) / release


def render_midi(source: Path, destination: Path, *, max_seconds: int = 600) -> None:
    """Render a local MIDI 0/1 file to a new mono PCM16 WAV. Reject invalid files."""
    with source.open("rb") as handle:
        data = handle.read(MAX_BYTES + 1)
    if len(data) > MAX_BYTES:
        raise ValueError("MIDI exceeds 4 MiB.")
    frames, notes = _score(*_events(data), min(600, max_seconds))
    pcm = array("f", [0]) * frames
    for note in notes:
        _mix(pcm, note)
    peak = max(map(abs, pcm), default=0)
    if peak == 0:
        raise ValueError("No audible MIDI notes found.")
    gain = 27_000 / peak
    with destination.open("xb") as handle, wave.open(handle, "wb") as writer:
        writer.setparams((1, 2, RATE, frames, "NONE", "not compressed"))
        for start in range(0, frames, RATE):
            writer.writeframesraw(array("h", (round(sample * gain) for sample in pcm[start:start + RATE])))
