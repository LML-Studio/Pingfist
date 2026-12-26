"""Optional release check. Decode only the committed public studio assets."""
from array import array
import math
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
CUES = "TapA TapB TapC Focus Blocked Call Shield Cleanse Mend KO Double Surge".split()


def measure(name):
    # Never resolve KO against the installed client or local voice slot.
    path = "tools/assets/Knockout.ogg" if name == "KO" else f"Pingfist/Media/{name}.ogg"
    blob = subprocess.check_output(["git", "show", "HEAD:" + path], cwd=ROOT)
    audio = subprocess.run(
        ["ffmpeg", "-nostdin", "-v", "error", "-xerror", "-i", "pipe:0",
         "-map", "0:a:0", "-ac", "1", "-ar", "44100", "-f", "f32le", "pipe:1"],
        input=blob, stdout=subprocess.PIPE, check=True, timeout=30,
    )
    samples = array("f", audio.stdout)
    if sys.byteorder != "little":
        samples.byteswap()
    if not samples or any(not math.isfinite(v) or abs(v) >= 1 for v in samples):
        raise ValueError(f"{name} has missing, invalid or full-scale samples")
    rms = math.sqrt(sum(v * v for v in samples) / len(samples))
    if not rms:
        raise ValueError(f"{name} is silent")
    return rms, len(samples), 20 * math.log10(max(map(abs, samples)))


def main():
    for name in CUES:
        full, n, peak = measure(name)
        soft, m, _ = measure(name + "Soft")
        delta = 20 * math.log10(soft / full)
        if abs(n - m) > 441 or not -11 <= delta <= -7:
            raise ValueError(f"{name} has mismatched variants ({n}, {m}, {delta:.2f} dB)")
        print(f"{name:10} {n/44100:.3f} s  peak {peak:.2f} dBFS  soft {delta:.2f} dB RMS")


if __name__ == "__main__":
    main()
