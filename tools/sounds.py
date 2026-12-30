#!/usr/bin/env python3
"""Makes the sounds of our own (adv_across_the_sea/src/OwnSounds.lua).

    tools/sounds.py            writes adv_across_the_sea/art/sounds/*.ogg

Every wave is computed here, as a Game Boy's square channels would play it:
nothing comes from a game.  It needs ffmpeg.
"""
import math
import pathlib
import subprocess
import tempfile
import wave

RATE = 32000
OUT = pathlib.Path(__file__).resolve().parent.parent / "adv_across_the_sea" / "art" / "sounds"


def square(phase, duty):
    """A square with its corners rounded, softer to the ear."""
    turn = phase % 1
    return math.tanh(6 * math.sin(2 * math.pi * turn) + 6 * (0.5 - duty))


def alarm():
    """The siren of TEAM ROCKET's hideout: it climbs five times, not loud."""
    times, each, low, high = 5, 0.44, 620, 1240
    phase, out = 0.0, []
    for at in range(int(times * each * RATE)):
        turn = at / RATE % each / each
        rise = min(1, turn / 0.62)
        phase += low * (high / low) ** rise / RATE
        gate = min(1, turn / 0.02) * min(1, (1 - turn) / 0.14)
        voice = 0.7 * square(phase, 0.5) + 0.3 * square(phase * 1.5, 0.25)
        out.append(voice * gate * 0.1)
    return out


def write(name, samples):
    with tempfile.TemporaryDirectory() as folder:
        source = pathlib.Path(folder) / "sound.wav"
        with wave.open(str(source), "wb") as file:
            file.setnchannels(1)
            file.setsampwidth(2)
            file.setframerate(RATE)
            file.writeframes(b"".join(int(max(-1, min(1, s)) * 32767).to_bytes(2, "little", signed=True)
                                      for s in samples))
        subprocess.run(["ffmpeg", "-nostdin", "-v", "error", "-y", "-i", source, "-c:a", "libvorbis", "-q:a", "4",
                        "-map_metadata", "-1", "-fflags", "+bitexact", OUT / (name + ".ogg")], check=True)


if __name__ == "__main__":
    OUT.mkdir(parents=True, exist_ok=True)
    write("alarm", alarm())
