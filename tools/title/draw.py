#!/usr/bin/env python3
"""Makes the title screen's pictures from the sunset (picture.png), in layers.

    python3 tools/title/draw.py [<folder>]    (default: adv_across_the_sea/art/title)

src/TitlePainter.lua puts them together, and says where each one goes. The
ship is cut out so that it can sail in, and the water moves; the letters are
drawn here (letters.py). Needs numpy and Pillow.
"""
import os
import sys

from canvas import HORIZON, picture, save
from liner import liner
import letters
import sea

ART = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "adv_across_the_sea", "art", "title")


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else ART
    os.makedirs(folder, exist_ok=True)
    save([picture()], folder, "land", (0, 0, 240, HORIZON))
    save(sea.water(), folder, "sea", (0, HORIZON, 240, 160))
    save([liner()], folder, "ship", (136, 100, 226, 140))
    save([sea.foam(frame) for frame in range(sea.FRAMES)], folder, "foam", (110, 134, 226, 142))
    save([letters.small_line()], folder, "small_line", (0, 0, 240, 20))
    save([letters.big_line()], folder, "big_line", (0, 14, 240, 54))
    save([letters.press_start()], folder, "press_start", (40, 140, 200, 160))


if __name__ == "__main__":
    main()
