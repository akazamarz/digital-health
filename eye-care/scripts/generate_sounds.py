"""Generate placeholder WAV chimes for development."""

from __future__ import annotations

import math
import struct
import wave
from pathlib import Path


def write_tone(path: Path, frequency: float, duration: float, volume: float = 0.35) -> None:
    sample_rate = 44100
    sample_count = int(sample_rate * duration)

    with wave.open(str(path), "w") as wav:
        wav.setnchannels(1)
        wav.setsampwidth(2)
        wav.setframerate(sample_rate)

        frames = bytearray()
        for i in range(sample_count):
            t = i / sample_rate
            envelope = min(1.0, t * 8) * max(0.0, 1.0 - (t / duration) * 0.9)
            sample = int(volume * envelope * math.sin(2 * math.pi * frequency * t) * 32767)
            frames.extend(struct.pack("<h", sample))

        wav.writeframes(frames)


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    out_dir = root / "assets" / "sounds"
    out_dir.mkdir(parents=True, exist_ok=True)

    write_tone(out_dir / "look_away.wav", frequency=440, duration=1.5)
    write_tone(out_dir / "look_back.wav", frequency=660, duration=0.4)
    print(f"Generated sounds in {out_dir}")


if __name__ == "__main__":
    main()
