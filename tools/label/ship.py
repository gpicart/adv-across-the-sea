"""The liner between the two regions, sailing right with the sun behind it."""
import random

import numpy as np
from PIL import Image, ImageDraw

from pixels import X, Y, grow, rgb

LEFT, WATERLINE = 76, 113
KEEL = 50  # the waterline's row in the ship's own picture
TOP = WATERLINE - KEEL
FUNNELS = (30, 46)
GOLD, CREAM, DARK = "ffd76b", "fff3d0", "3a2358"


class Pencil:
    """ImageDraw with colours written as RRGGBB."""

    def __init__(self, image):
        self.draw = ImageDraw.Draw(image)

    def box(self, area, code):
        self.draw.rectangle(area, fill=rgb(code) + (255,))

    def line(self, points, code):
        self.draw.line(points, fill=rgb(code) + (255,))

    def shape(self, points, code):
        self.draw.polygon(points, fill=rgb(code) + (255,))

    def windows(self, columns, row, code):
        for x in columns:
            self.box((x, row, x + 1, row + 1), code)


def hull(pencil):
    pencil.shape([(2, 33), (100, 33), (112, 30), (104, KEEL), (8, KEEL), (4, 42)], "e9dbe8")
    pencil.shape([(3, 39), (108, 39), (104, KEEL), (8, KEEL), (4, 43)], "c9b0d2")
    pencil.shape([(4, 42), (107, 42), (104, KEEL), (8, KEEL)], "2f6f86")
    pencil.shape([(5, 46), (105, 46), (104, KEEL), (8, KEEL)], "235068")
    pencil.box((7, KEEL - 1, 104, KEEL), "a63352")
    pencil.line([(2, 33), (100, 33), (112, 30)], CREAM)
    pencil.line([(3, 41), (107, 41)], "ffcf6e")
    pencil.windows(range(12, 98, 6), 36, GOLD)


def deck(pencil, area, windows):
    left, top, right, bottom = area
    pencil.box(area, "efe4ef")
    pencil.line([(left - 1, top - 1), (right + 1, top - 1)], CREAM)
    columns, row, code = windows
    pencil.windows(columns, row, code)


def decks(pencil):
    deck(pencil, (12, 27, 90, 32), (range(16, 88, 4), 28, GOLD))
    pencil.box((12, 31, 90, 32), "b79cc4")
    pencil.line([(12, 26), (91, 26)], CREAM)
    deck(pencil, (20, 21, 82, 25), (range(24, 80, 4), 22, "ffb34f"))
    pencil.box((20, 25, 82, 25), "b79cc4")
    deck(pencil, (62, 15, 80, 19), ((), 16, GOLD))
    pencil.line([(81, 14), (82, 14)], CREAM)
    pencil.box((66, 16, 80, 17), "3d3570")
    for x in range(68, 80, 3):
        pencil.box((x, 16, x, 17), GOLD)
    for x in (28, 38, 48):
        pencil.box((x, 18, x + 6, 19), "d6573f")
        pencil.box((x, 18, x + 6, 18), "ffb066")


def funnel(pencil, x):
    pencil.shape([(x, 18), (x - 2, 5), (x + 7, 5), (x + 9, 18)], "d9485a")
    pencil.shape([(x + 5, 18), (x + 4, 5), (x + 7, 5), (x + 9, 18)], "8d2c55")
    pencil.shape([(x - 1, 11), (x - 2, 8), (x + 7, 8), (x + 8, 11)], "fff0d0")
    pencil.box((x - 2, 4, x + 7, 5), DARK)


def masts(pencil):
    for points in ([(72, 14), (72, 2)], [(69, 6), (75, 6)], [(14, 26), (12, 12)], [(100, 33), (103, 20)]):
        pencil.line(points, DARK)
    pencil.shape([(72, 2), (79, 4), (72, 6)], "ffcf6e")
    pencil.shape([(12, 12), (5, 14), (12, 16)], "d9485a")


def smoke(canvas):
    for x in FUNNELS:
        for puff in range(7):
            across = (X - (LEFT + x - 1 - puff * 5)) * .8
            down = Y - (TOP + 1 - puff * 1.1)
            canvas[np.hypot(across, down) < 1.6 + puff * .55] = rgb("a65a8c")
            canvas[np.hypot(across, down - 1) < .8 + puff * .5] = rgb("ea9184")


def stamp(canvas, image):
    """The ship on the canvas, with a dark outline down to the water."""
    pixels = np.pad(np.asarray(image), ((1, 1), (1, 1), (0, 0)))
    solid = pixels[..., 3] > 0
    outline = grow(solid, 1) & ~solid
    outline[KEEL + 1:] = False
    height, width = solid.shape
    area = canvas[TOP - 1:TOP - 1 + height, LEFT - 1:LEFT - 1 + width]
    solid, outline, pixels = (part[:area.shape[0], :area.shape[1]] for part in (solid, outline, pixels))
    area[outline] = rgb("2a1650")
    area[solid] = pixels[solid][:, :3]


def ropes(canvas):
    for (x, y), (to_x, to_y) in (((72, 3), (102, 20)), ((13, 13), (29, 6))):
        length = to_x - x
        for step in range(1, length):
            sag = 1.5 * np.sin(np.pi * step / length)
            row = TOP + round(y + (to_y - y) * step / length + sag)
            canvas[row, LEFT + x + step] = rgb("5a2f74")


def foam(canvas):
    """The white water along the hull, its shade on the sea, the wake and the bow wave."""
    source = random.Random(5)
    for x in range(LEFT + 2, LEFT + 112):
        canvas[WATERLINE + 1, x] = rgb("ffe9c9" if x * 3 % 7 < 5 else "e9a6a0")
        if source.random() < .5:
            canvas[WATERLINE + 2, x] = rgb("ffd0a8")
    for _ in range(26):
        length = source.randint(6, 20)
        x = LEFT + source.randint(4, 96)
        row = WATERLINE + 3 + source.randint(0, 9)
        canvas[row, x:x + length] = rgb(source.choice(("241d5c", "241d5c", "6b4b9a")))
    for step in range(0, 16, 3):
        canvas[WATERLINE + 1 + step // 5, LEFT - 30 + step * 2 - step // 4:LEFT + 2] = rgb("ffd0a8")
    for x, row in ((106, 1), (107, 0), (108, 1), (109, 1), (110, 2), (108, 0), (109, 0)):
        canvas[WATERLINE + row, LEFT + x] = rgb("fff6e6")


def picture():
    """The ship alone, on a see-through picture of its own."""
    image = Image.new("RGBA", (120, 60), (0, 0, 0, 0))
    pencil = Pencil(image)
    hull(pencil)
    decks(pencil)
    for x in FUNNELS:
        funnel(pencil, x)
    masts(pencil)
    return image


def sail(canvas):
    smoke(canvas)
    stamp(canvas, picture())
    ropes(canvas)
    foam(canvas)
