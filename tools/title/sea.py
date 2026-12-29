"""What moves without end: the water and the ship's foam, FRAMES pictures of each.

Everything is where it was after the last picture, so the first can follow it.
"""
import random

import numpy as np

from canvas import HEIGHT, HORIZON, WIDTH, blank, painted, picture, rgb
from liner import LEFT, WATERLINE, liner

FRAMES = 8
MIRROR = 241  # the sun's path is in the middle: column x has the light of 241 - x
FLECKS = ((17, 14, 1), (24, 7, 2), (45, 9, 1), (72, 12, 1), (68, 7, 2), (92, 8, 1))  # column, how wide, rows down
REACH = (12, 2)  # how far around a pixel its water is looked for: columns, rows


def turn(frame, start):
    """From -1 to 1 and back in FRAMES pictures; `start` is from 0 to 1."""
    return np.sin(2 * np.pi * (frame / FRAMES + start))


def open_sea():
    """The picture's water without the ship and its wake, filled from the other side of the sun."""
    source = picture()
    gone = painted(liner())
    gone[WATERLINE:WATERLINE + 3, LEFT:LEFT + 112] = True
    gone[103:WATERLINE, LEFT + 25:LEFT + 107] = True
    rows, columns = np.where(gone)
    other = np.clip(MIRROR - columns, 0, WIDTH - 1)
    rows_from = np.where(gone[rows, other], WATERLINE + 4, rows)
    filled = source.copy()
    filled[rows, columns] = source[rows_from, other]
    return filled


def still(water):
    """The water under the glints: the commonest colour around each pixel."""
    colors, index = np.unique(water.reshape(-1, 3), axis=0, return_inverse=True)
    index = index.reshape(HEIGHT, WIDTH)
    base = water.copy()
    for row in range(HORIZON, HEIGHT):
        for column in range(WIDTH):
            around = index[max(HORIZON, row - REACH[1]):row + REACH[1] + 1,
                           max(0, column - REACH[0]):column + REACH[0] + 1]
            base[row, column] = colors[np.bincount(around.ravel()).argmax()]
    return base


def glints(water, base):
    """Each run of pixels unlike the water under it: row, first and last column, colours."""
    unlike = abs(water.astype(int) - base).sum(2) > 45
    found = []
    for row in range(HORIZON + 1, HEIGHT):
        edges = np.flatnonzero(np.diff(np.r_[0, unlike[row].astype(int), 0]))
        for first, after in zip(edges[::2], edges[1::2]):
            if after - first >= 2:
                found.append((row, first, after, water[row, first:after].copy()))
    return found


def sway(canvas, glint, start, frame):
    """The glint moved to a side, wider the nearer it is, and a pixel shorter at its narrowest."""
    row, first, after, colors = glint
    aside = int(round((1 + (row - HORIZON) / 66) * turn(frame, start)))
    less = int(after - first > 4 and turn(frame, start + .25) < -.3)
    for column in range(first + less, after - less):
        if 0 <= column + aside < WIDTH:
            canvas[row, column + aside] = colors[column - first]


def water():
    """The FRAMES pictures: the calm sea, and every glint swaying on its own."""
    calm, source = open_sea(), random.Random(11)
    base = still(calm)
    moving = [(glint, source.random()) for glint in glints(calm, base)]
    for (row, first, after, _), _ in moving:
        calm[row, first:after] = base[row, first:after]
    frames = [calm.copy() for _ in range(FRAMES)]
    for frame, canvas in enumerate(frames):
        for glint, start in moving:
            sway(canvas, glint, start, frame)
    return frames


def foam(frame):
    """The white water along the hull, the wake behind it and the wave at the bow."""
    canvas = blank()
    back = int(round(3 * turn(frame, 0)))
    canvas[WATERLINE, LEFT + 5 - back:LEFT + 105] = rgb("fbeebf")
    for number, (first, wide, below) in enumerate(FLECKS):
        left = LEFT + first + int(round(2 * turn(frame, number / 6)))
        wide += int(round(2 * turn(frame, number / 6 + .3)))
        canvas[WATERLINE + below, left:left + wide] = rgb("fbeebf")
    high = int(turn(frame, .1) > 0)
    for column, row in ((103, 0), (104, 0), (105, 0), (106, 0), (104, -1), (105, -high)):
        canvas[WATERLINE + row, LEFT + column] = rgb("fbeebf")
    return canvas
