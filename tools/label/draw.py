#!/usr/bin/env python3
"""Draws the cartridges' labels: the title screen's sunset, pagoda and ship.

    python3 tools/label/draw.py [<folder>]    (default: carts/)

They are put together from the title's layers (adv_across_the_sea/art/title,
which tools/title/draw.py makes) on a wider and lower canvas. across_the_sea
sails at sunset, and across_the_sea_complete at night (moonlight.py). Needs
numpy and Pillow.
"""
import os
import sys

import numpy as np
from PIL import Image

import moonlight
from pixels import HEIGHT, WIDTH, rgb, save

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
CARTS, ART = os.path.join(ROOT, "carts"), os.path.join(ROOT, "adv_across_the_sea", "art", "title")
sys.path.insert(0, os.path.join(ROOT, "tools", "title"))
import letters  # noqa: E402

SIDE = (WIDTH - 240) // 2
HORIZON, SKY_CUT = 86, 8  # the row of the horizon, and how many of the title's sky do not fit
SHIP, FOAM = (136 + SIDE, HORIZON), (110 + SIDE, HORIZON + 34)
SMALL_CUT, BIG_LINE = 3, 9
FLAT_SKY = 78  # the title's rows with nothing but clouds at the sides
PLATE = (24, 106, 108, 121)
WORD = {
    **letters.SMALL,
    "C": "1 .####.|1 ##..##|3 ##....|1 ##..##|1 .####.",
    "O": "1 .####.|5 ##..##|1 .####.",
    "M": "1 ##...##|1 ###.###|1 #######|1 ##.#.##|3 ##...##",
}


def layer(name, height=None):
    """The title's picture, or the first of its frames."""
    return np.asarray(Image.open(os.path.join(ART, name + ".png")).convert("RGBA"))[:height]


def widen(picture, flat=0):
    """As wide as the label: the sides go on as in a mirror, or level in the first `flat` rows."""
    sides = ((0, 0), (SIDE, SIDE), (0, 0))
    return np.concatenate([np.pad(picture[:flat], sides, "edge"), np.pad(picture[flat:], sides, "symmetric")])


def put(canvas, picture, x, y):
    part = canvas[y:y + picture.shape[0], x:x + picture.shape[1]]
    picture = picture[:part.shape[0], :part.shape[1]]
    full = picture[..., 3] > 0
    part[full] = picture[full][:, :3]


def background():
    canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    put(canvas, widen(layer("land"), FLAT_SKY)[SKY_CUT:], 0, 0)
    put(canvas, widen(layer("sea", 66)), 0, HORIZON)
    return canvas


def sail(canvas):
    put(canvas, layer("ship"), *SHIP)
    put(canvas, layer("foam", 8), *FOAM)


def name(canvas):
    put(canvas, layer("small_line")[SMALL_CUT:], SIDE, 0)
    put(canvas, layer("big_line"), SIDE, BIG_LINE)


def complete(canvas):
    """COMPLETE on a dark plate with a thin rim and its corners cut."""
    left, top, right, bottom = PLATE
    rim, dark, cream = rgb("ffcf6e"), rgb("1a203a"), rgb("fff1c8")
    canvas[top - 1:bottom + 2, left + 1:right] = canvas[top + 1:bottom, left - 1:right + 2] = dark
    canvas[[top, bottom], left + 1:right] = rim
    canvas[top + 1:bottom, [left, right]] = rim
    mask = letters.line(WORD, "COMPLETE", 3, 0)
    rows, columns = np.where(mask)
    x, y = (left + right + 1 - mask.shape[1]) // 2, top + 4
    canvas[rows + y, columns + x] = cream


def sunset():
    canvas = background()
    sail(canvas)
    name(canvas)
    return canvas


def night():
    canvas = moonlight.scene(background(), HORIZON)
    ship = np.zeros_like(canvas)
    sail(ship)
    full = ship.any(2)
    canvas[full] = moonlight.ship(ship)[full]
    name(canvas)
    complete(canvas)
    return canvas


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else CARTS
    for cart, scene in (("across_the_sea", sunset), ("across_the_sea_complete", night)):
        os.makedirs(os.path.join(folder, cart), exist_ok=True)
        save(scene(), os.path.join(folder, cart, "label.png"))


if __name__ == "__main__":
    main()
