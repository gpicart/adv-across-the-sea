#!/usr/bin/env python3
"""Makes the sounds of our own (adv_across_the_sea/src/OwnSounds.lua).

    tools/sounds.py            writes adv_across_the_sea/art/sounds/*.ogg

Every wave is computed here: nothing comes from a game.  It needs ffmpeg.
"""
import math
import pathlib
import subprocess
import tempfile
import wave

RATE = 32000
OUT = pathlib.Path(__file__).resolve().parent.parent / "adv_across_the_sea" / "art" / "sounds"


PARTIALS = (1, 0.45, 0.28, 0.16, 0.09, 0.05)


def reed(phase):
    """The tone of a siren: brighter than a sine, without the edge of a square."""
    turn = 2 * math.pi * phase
    return sum(loud * math.sin((i + 1) * turn) for i, loud in enumerate(PARTIALS))


def rise(low, high, seconds):
    """One cry of a siren, that climbs from a note to another."""
    phase, out, count = 0.0, [], int(seconds * RATE)
    for at in range(count):
        phase += low * (high / low) ** ((at / count) ** 0.8) / RATE
        gate = min(1, at / RATE / 0.02, (count - at) / RATE / 0.05)
        out.append(reed(phase) * gate * 0.127)
    return out


def alarm():
    """The alarm of TEAM ROCKET's hideout: a siren that climbs, three times."""
    return (rise(420, 980, 0.5) + [0.0] * int(0.08 * RATE)) * 3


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
