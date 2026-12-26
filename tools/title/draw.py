#!/usr/bin/env python3
"""Draws the title screen's pictures: the label's ship at sunset, in layers.

    python3 tools/title/draw.py [<folder>]    (default: adv_across_the_sea/art/title)

src/TitlePainter.lua puts them together, and says where each one goes. Every
pixel is made here: nothing comes from a game. Needs what tools/label/draw.py
does: numpy, Pillow and the font Caladea Bold.
"""
import os
import sys

from canvas import HORIZON, blank, save
from land import land
import sea
import words

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "adv_across_the_sea", "art", "title")


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else ART
    os.makedirs(folder, exist_ok=True)
    back = blank()
    land(back)
    save([back], folder, "land", (0, 0, 240, HORIZON))
    frames = range(sea.FRAMES)
    save([sea.water(frame) for frame in frames], folder, "sea", (0, HORIZON, 240, 160))
    save([sea.smoke(frame) for frame in frames], folder, "smoke", (40, 72, 120, 96))
    save([sea.liner()], folder, "ship", (60, 84, 184, 140))
    save([sea.foam(frame) for frame in frames], folder, "foam", (24, 134, 184, 152))
    save([words.small_line()], folder, "small_line", (0, 0, 240, 20))
    save([words.big_line()], folder, "big_line", (0, 14, 240, 54))
    save([words.shine(frame) for frame in range(words.SHINE_FRAMES)], folder, "shine", (0, 14, 240, 54))
    save([words.press_start()], folder, "press_start", (40, 140, 200, 160))


if __name__ == "__main__":
    main()
