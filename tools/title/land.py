"""What does not move: the sky at sunset, and the three regions on the horizon.

Kanto is on the left and Hoenn on the right, as on the label. Johto is far
away between them, with its tower against the sun.
"""
import numpy as np

from canvas import CENTRE, HEIGHT, HORIZON, WIDTH, X, Y, borrow
import coasts
from hours import SUNSET
from pixels import dither, noise, rgb

HILLS, TOWER = "7a3566", "5a2556"
SUN_ROW = HORIZON - 7
TOWER_COLUMN, TOWER_FOOT = 121, 88
ROOFS = (7, 6, 6, 5, 4)  # half the width of each, from the ground up
TREES = ((100, 88), (104, 86), (110, 86), (134, 86), (139, 87), (145, 89))


def sky(canvas):
    glow = np.clip(1 - np.hypot((X - CENTRE) * .62, Y - HORIZON) / 112, 0, 1)
    height = np.clip(Y / HORIZON, 0, 1) * np.clip(1.12 - abs(X - CENTRE) / 420, 0, 1)
    canvas[:] = dither(.25 * glow + .75 * height, SUNSET["sky"], .7)


def clouds(canvas):
    """Long and flat, fewer behind the name, and lit from below near the sun."""
    streaks = noise(WIDTH, HEIGHT * 6, 70, 9)[::6]
    cloud = (streaks - .5) * 1.7 + (noise(WIDTH, HEIGHT, 60, 5) - .5) * .8
    inside = (Y > 4) & (Y < HORIZON - 14)
    for limit, code in zip((.12, .19, .27), SUNSET["clouds"]):
        canvas[(cloud > limit + np.where(Y < 50, .09, 0)) & inside] = rgb(code)
    low = (cloud > .12) & (Y > 52) & inside
    edge = np.zeros_like(low)
    edge[:-1] = low[:-1] & ~low[1:]
    canvas[edge] = rgb(SUNSET["cloud edge"])


def sun(canvas):
    distance = np.hypot(X - CENTRE, Y - SUN_ROW)
    for radius, code in zip((33, 29, 25), SUNSET["disc"]):
        canvas[(distance < radius) & (Y < HORIZON)] = rgb(code)


def johto(canvas):
    ground = np.interp(np.arange(WIDTH), [86, 96, 108, 118, 128, 140, 150, 158],
                       [94, 91, 88, 87, 87, 89, 92, 94])
    for column in range(86, 158):
        canvas[int(round(ground[column])):HORIZON, column] = rgb(HILLS)
    for x, y in TREES:
        canvas[y:y + 3, x - 1:x + 2] = canvas[y - 1, x] = rgb(HILLS)
    row, middle, dark = TOWER_FOOT, TOWER_COLUMN, rgb(TOWER)
    for half in ROOFS:
        canvas[row - 2:row + 1, middle - half + 3:middle + half - 2] = dark
        canvas[row - 3, middle - half:middle + half + 1] = dark
        canvas[row - 4, middle - half + 1:middle + half] = dark
        canvas[row - 4, [middle - half - 1, middle + half + 1]] = dark
        row -= 5
    canvas[row - 3:row + 1, middle] = dark


def land(canvas):
    for layer in (sky, clouds, sun, johto):
        layer(canvas)
    borrow(canvas, coasts.kanto, 0, 12, HORIZON)
    borrow(canvas, coasts.hoenn, -16, 12, HORIZON)
