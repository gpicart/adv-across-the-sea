"""What moves without end: the water, the smoke and the foam, FRAMES pictures of each.

Everything is where it was after the last picture, so the first can follow it.
"""
import random

import numpy as np

from canvas import CENTRE, HEIGHT, HORIZON, WIDTH, X, Y, blank, borrow
from hours import SUNSET
from pixels import dither, rgb
import ship

FRAMES = 8
SHIP_ACROSS, SHIP_DOWN = -12, 25  # from the label's place to the title's
LEFT, TOP = ship.LEFT + SHIP_ACROSS, ship.TOP + SHIP_DOWN
WATERLINE = ship.WATERLINE + SHIP_DOWN
PUFFS = 7


def turn(frame, start):
    """From -1 to 1 and back in FRAMES pictures; `start` is from 0 to 1."""
    return np.sin(2 * np.pi * (frame / FRAMES + start))


def dash(canvas, row, middle, length, code):
    left = int(round(middle - length / 2))
    canvas[row, max(0, left):max(0, left + length)] = rgb(code)


def depth_of(row):
    return (row - HORIZON) / (HEIGHT - HORIZON)


def glints(canvas, row, half, source, frame):
    """The sun's path on one row: each glint grows, shrinks and sways."""
    depth = depth_of(row)
    for number in range(int(9 - 4 * depth)):
        length, middle = source.randint(3, 5 + int(9 * depth)), source.gauss(CENTRE, half * .52)
        start = source.random()
        if (row + number) % 2 == 0 or depth < .15:
            code = SUNSET["glints"][0 if abs(middle - CENTRE) < half * .55 else 1]
            dash(canvas, row, middle + turn(frame, start + .25), round(length * (.75 + .4 * turn(frame, start))), code)


def waves(canvas, row, half, source, frame):
    depth = depth_of(row)
    far, near, dark = SUNSET["waves"]
    for _ in range(int(3 + 3 * depth)):
        length, middle = source.randint(3, 5 + int(10 * depth)), source.randint(-5, WIDTH + 5)
        start, code = source.random(), dark
        if source.random() < .6:
            code = far if depth < .5 else near
        size = round(length * (.7 + .5 * turn(frame, start)))
        if abs(middle - CENTRE) > half and size > 0:
            dash(canvas, row, middle + 1.5 * turn(frame, start + .25), size, code)


def water(frame):
    canvas, depth = blank(), depth_of(Y)
    light = np.clip(.98 - depth * .95 - abs(X - CENTRE) / 330, 0, 1)
    canvas[HORIZON:] = dither(light, SUNSET["water"], .55)[HORIZON:]
    source = random.Random(11)
    for row in range(HORIZON, HEIGHT):
        far = depth_of(row)
        half = 30 - 10 * far + 22 * far * far
        glints(canvas, row, half, source, frame)
        waves(canvas, row, half, source, frame)
    # Still water, for PRESS START to be read on.
    calm = (abs(X - CENTRE) < 58) & (Y > 142) & (Y < 158)
    canvas[calm] = dither(light * .75, SUNSET["water"], .55)[calm]
    canvas[HORIZON, abs(X[0] - CENTRE) < 44] = rgb(SUNSET["disc"][2])
    return canvas


def smoke(frame):
    """Each puff goes to the place of the next one, and the last one thins out."""
    canvas = blank()
    for x in ship.FUNNELS:
        for number in range(PUFFS + 1):
            puff = number + frame / FRAMES
            left = max(0, min(1, PUFFS + 1 - puff))
            across = (X - (LEFT + x - 1 - puff * 5)) * .8
            down = Y - (TOP + 1 - puff * 1.1)
            canvas[np.hypot(across, down) < (1.6 + puff * .55) * left] = rgb("a65a8c")
            canvas[np.hypot(across, down - 1) < (.8 + puff * .5) * left - .3 * (left < 1)] = rgb("ea9184")
    return canvas


def liner():
    def layer(canvas):
        ship.stamp(canvas, ship.picture())
        ship.ropes(canvas)
    canvas = blank()
    borrow(canvas, layer, SHIP_ACROSS, SHIP_DOWN)
    return canvas


def shade(canvas, frame):
    """The hull on the water under it."""
    source = random.Random(5)
    for _ in range(26):
        length, start = source.randint(6, 20), source.random()
        middle, row = LEFT + source.randint(4, 96) + length / 2, WATERLINE + 3 + source.randint(0, 9)
        code = source.choice(("241d5c", "241d5c", "6b4b9a"))
        if row <= 142 or abs(middle - CENTRE) > 70:
            dash(canvas, row, middle + 1.5 * turn(frame, start), length, code)


def foam(frame):
    """The white water along the hull, the wake behind it and the wave at the bow."""
    canvas = blank()
    shade(canvas, frame)
    source = random.Random(5)
    for x in range(LEFT + 2, LEFT + 112):
        light = (x * 3 + frame * 7 // FRAMES) % 7 < 5
        canvas[WATERLINE + 1, x] = rgb("ffe9c9" if light else "e9a6a0")
        if turn(frame, source.random()) > 0:
            canvas[WATERLINE + 2, x] = rgb("ffd0a8")
    for step in range(0, 16, 3):
        sway = int(round(2 * turn(frame, step / 16)))
        canvas[WATERLINE + 1 + step // 5, LEFT - 30 + step * 2 - step // 4 + sway:LEFT + 2] = rgb("ffd0a8")
    high = int(turn(frame, 0) > 0)
    for x, row in ((106, 1), (107, 0), (108, 1), (109, 1), (110, 2), (108, 0), (109, 0), (109, -high), (111, 1 - high)):
        canvas[WATERLINE + row, LEFT + x] = rgb("fff6e6")
    return canvas
