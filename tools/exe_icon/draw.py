#!/usr/bin/env python3
"""Draws the packages' icons: the first labels' ship, without the lettering.

    python3 tools/exe_icon/draw.py [<folder>]    (default: exe/windows/)

Writes icon.ico for the Windows program, icon.png, 64 pixels, for the
window, and ../linux/icon.png, 256 pixels, for the Linux one. Every pixel comes from tools/label. Needs numpy and Pillow.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "label"))

import coasts  # noqa: E402
import scenery  # noqa: E402
import ship  # noqa: E402
from hours import SUNSET  # noqa: E402
from pixels import HEIGHT, WIDTH  # noqa: E402

OUT = os.path.join(HERE, "..", "..", "exe", "windows")
WHOLE = (70, 1, 198, 129)   # the ship from bow to stern
CLOSE = (96, 34, 160, 98)   # its funnels before the sun
SIZES = ((256, WHOLE), (128, WHOLE), (64, WHOLE), (48, CLOSE), (32, CLOSE), (16, CLOSE))
WINDOW = 64
LINUX = 256


def sunset(canvas):
    for layer in (scenery.sky, scenery.clouds, scenery.disc):
        layer(canvas, SUNSET)
    coasts.kanto(canvas)
    coasts.hoenn(canvas)
    scenery.sea(canvas, SUNSET)
    ship.sail(canvas)


def rounded(image):
    """The image with its corners cut round, an eighth of its side."""
    side = image.size[0]
    mask = Image.new("L", image.size, 0)
    ImageDraw.Draw(mask).rounded_rectangle((0, 0, side - 1, side - 1), max(2, side // 8), fill=255)
    image = image.convert("RGBA")
    image.putalpha(mask)
    return image


def icon(scene, size, part):
    """That part of the scene at that size: whole pixels when it grows."""
    cut = scene.crop(part)
    grows = size >= cut.size[0]
    return rounded(cut.resize((size, size), Image.NEAREST if grows else Image.LANCZOS))


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else OUT
    os.makedirs(folder, exist_ok=True)
    canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    sunset(canvas)
    scene = Image.fromarray(canvas)
    icons = [icon(scene, size, part) for size, part in SIZES]
    icons[0].save(os.path.join(folder, "icon.ico"), append_images=icons[1:],
                  sizes=[(size, size) for size, _ in SIZES])
    icon(scene, WINDOW, WHOLE).save(os.path.join(folder, "icon.png"))
    icon(scene, LINUX, WHOLE).save(os.path.join(folder, "..", "linux", "icon.png"))


if __name__ == "__main__":
    main()
