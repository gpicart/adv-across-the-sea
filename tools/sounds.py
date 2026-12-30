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


def soft(phase):
    """A round tone: a sine with a little of the next two above it."""
    turn = 2 * math.pi * phase
    return math.sin(turn) + 0.18 * math.sin(2 * turn) + 0.08 * math.sin(3 * turn)


def alarm():
    """The alarm of TEAM ROCKET's hideout: two low notes in turn, three times."""
    times, each, notes = 3, 0.3, (587.33, 440.0)
    out = []
    for step in range(times * len(notes)):
        phase, count = 0.0, int(each * RATE)
        for at in range(count):
            phase += notes[step % len(notes)] / RATE
            turn = at / count
            gate = min(1, turn / 0.06) * min(1, (1 - turn) / 0.35)
            out.append(soft(phase) * gate * 0.13)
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
