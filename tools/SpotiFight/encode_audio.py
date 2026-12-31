"""Local media conversion for SpotiFight Studio. No external media sources."""
import json
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

from midi_render import render_midi


MIN_SECONDS, MAX_SECONDS = 0.5, 600
RATE = 44_100


def _run(tool, args, timeout):
    # Use only configured absolute PATH entries. Never search the drop folder.
    name = tool + (".exe" if os.name == "nt" else "")
    paths = (Path(p.strip('"')) / name for p in os.get_exec_path())
    executable = next((p for p in paths if p.is_absolute() and p.is_file()), None)
    if not executable:
        raise RuntimeError("Install FFmpeg with ffprobe and libvorbis, add it to PATH and reopen Studio.")
    try:
        result = subprocess.run(
            [str(executable), "-v", "error", "-max_alloc", "67108864", *args],
            stdin=subprocess.DEVNULL, stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
            creationflags=getattr(subprocess, "CREATE_NO_WINDOW", 0), timeout=timeout,
        )
    except subprocess.TimeoutExpired:
        raise RuntimeError(f"{tool} timed out. Try a shorter track or export a fresh WAV.") from None
    except OSError:
        raise RuntimeError(f"Could not start {tool}. Check the FFmpeg installation.") from None
    if result.returncode:
        if tool == "ffprobe":
            raise ValueError("Unreadable audio. Check the file type or export a fresh WAV.")
        raise ValueError("Conversion failed. Check the audio file and FFmpeg's libvorbis support.")
    return result.stdout


def _input(path):
    # Force the container before opening any bytes, including for ffprobe.
    return ["-protocol_whitelist", "file", "-f", path.suffix[1:].lower(), "-i", str(path.absolute())]


def _check_ogg(path):
    # FFmpeg will happily decode complete pages before a truncated last page.
    with path.open("rb") as file:
        size = file.seek(0, os.SEEK_END)
        file.seek(max(0, size - (27 + 255 + 255 * 255)))
        tail = file.read()
    last = tail[tail.rfind(b"OggS\x00"):]
    if len(last) >= 27 and last[5] & 4:
        header = 27 + last[26]
        if header + sum(last[27:header]) == len(last):
            return
    raise ValueError("Incomplete Ogg audio. Export a fresh copy.")


def _probe(path):
    if path.suffix.lower() == ".ogg":
        _check_ogg(path)
    fields = ("stream=codec_name,sample_rate,channels,time_base,duration_ts:"
              "stream_tags=title,artist,album:format_tags=title,artist,album")
    raw = _run("ffprobe", ["-select_streams", "a:0", "-show_entries", fields,
                           "-of", "json", *_input(path)], 30)
    info = json.loads(raw)
    if not info.get("streams"):
        raise ValueError("No audio stream found. Export a fresh WAV.")
    stream = info["streams"][0]
    tags = {}
    for scope in (info.get("format", {}), stream):
        for key, value in scope.get("tags", {}).items():
            if key.lower() in ("title", "artist", "album"):
                tags[key.lower()] = value
    return stream, tags


def _duration(stream):
    if (stream.get("codec_name") != "vorbis" or stream.get("channels") != 2
            or stream.get("sample_rate") != str(RATE) or stream.get("time_base") != f"1/{RATE}"):
        raise RuntimeError("Could not verify the converted audio format. Check FFmpeg.")
    samples = stream.get("duration_ts", 0)
    if not MIN_SECONDS * RATE <= samples <= MAX_SECONDS * RATE:
        raise ValueError(f"Choose a track between {MIN_SECONDS} and {MAX_SECONDS} seconds long.")
    return round(samples / RATE, 3)


def convert(source: Path, output: Path) -> tuple[float, dict[str, str]]:
    """Write a new stereo Ogg and return measured seconds and untrusted source tags."""
    suffix = source.suffix.lower()
    if suffix not in (".wav", ".mp3", ".ogg", ".mid", ".midi"):
        raise ValueError("Choose WAV, MP3, Ogg Vorbis or MIDI audio.")
    if output.exists() or output.is_symlink():
        raise ValueError("The converted track already exists. Keep it and choose a fresh output.")
    with tempfile.TemporaryDirectory(dir=output.parent) as work:
        if suffix in (".mid", ".midi"):
            wav = Path(work) / "notes.wav"
            render_midi(source, wav, max_seconds=MAX_SECONDS)
            source = wav
        stream, tags = _probe(source)
        if suffix == ".ogg" and stream.get("codec_name") != "vorbis":
            raise ValueError("Only Vorbis audio is supported in Ogg files. Export a WAV instead.")
        if suffix == ".mp3" and stream.get("codec_name") != "mp3":
            raise ValueError("Expected MP3 audio. Check the file type.")
        encoded = Path(work) / "track.ogg"
        # Short Vorbis cues can start 128 samples late or decode a padded
        # final block. Respect the actual duration from the stream granule.
        align = ""
        if suffix == ".ogg":
            samples, rate = stream.get("duration_ts", 0), int(stream.get("sample_rate", 0))
            if not rate or not MIN_SECONDS * rate <= samples <= MAX_SECONDS * rate:
                raise ValueError(f"Choose an Ogg between {MIN_SECONDS} and {MAX_SECONDS} seconds long.")
            length = round(samples * RATE / rate)
            align = f"aresample={RATE}:first_pts=0,atrim=end_sample={length},"
        # Count decoded samples, independent of container timestamps. Encode one
        # extra second at most so an overlong import fails instead of being cut.
        _run("ffmpeg", [
            "-nostdin", "-n", "-xerror", "-err_detect", "explode", *_input(source),
            "-map", "0:a:0", "-map_metadata", "-1", "-map_metadata:s", "-1",
            "-map_chapters", "-1", "-metadata:s:a:0", "encoder=", "-metadata", "encoder=",
            "-fflags", "+bitexact", "-flags:a", "+bitexact", "-af", align + "asetpts=N/SR/TB",
            "-t", str(MAX_SECONDS + 1), "-ar", str(RATE), "-ac", "2",
            "-c:a", "libvorbis", "-q:a", "4", "-f", "ogg", str(encoded.absolute()),
        ], 180)
        measured, copied_tags = _probe(encoded)
        if copied_tags:
            raise RuntimeError("Converted track still contains source metadata. Check FFmpeg.")
        seconds = _duration(measured)
        with encoded.open("rb") as src, output.open("xb") as dst:
            shutil.copyfileobj(src, dst)
        return seconds, tags
