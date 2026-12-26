"""The sky, what shines in it and the sea, in the colours of one hour (hours.py)."""
import random

import numpy as np

from pixels import CENTRE, HEIGHT, HORIZON, WIDTH, X, Y, dither, noise, rgb


def sky(canvas, hour):
    glow = np.clip(1 - np.hypot((X - CENTRE) * .62, Y - HORIZON) / 104, 0, 1)
    height = np.clip(Y / HORIZON, 0, 1) * np.clip(1.12 - abs(X - CENTRE) / 420, 0, 1)
    canvas[:] = dither(.25 * glow + .75 * height, hour["sky"], .7)


def stars(canvas, hour):
    """Small ones anywhere above the coasts, and a few that shine as a cross."""
    source = random.Random(23)
    for _ in range(hour["stars"]):
        x, y = source.randrange(WIDTH), int(source.random() ** 1.4 * 62)
        canvas[y, x] = rgb(source.choice(("ffffff", "cfe0ff", "8fa6e0", "8fa6e0")))
    for x, y in hour["bright stars"]:
        canvas[y, x - 1:x + 2] = canvas[y - 1:y + 2, x] = rgb("8fa6e0")
        canvas[y, x] = rgb("ffffff")


def clouds(canvas, hour):
    """Long and flat, lit from below."""
    streaks = noise(WIDTH, HEIGHT * 6, 70, 9)[::6]
    cloud = (streaks - .5) * 1.7 + (noise(WIDTH, HEIGHT, 60, 5) - .5) * .8
    for limit, code in zip((.12, .19, .27), hour["clouds"]):
        canvas[(cloud > limit + np.where(Y < 22, .06, 0)) & (Y > 8) & (Y < 66)] = rgb(code)
    low = (cloud > .12) & (Y < 66) & (Y > 30)
    edge = np.zeros_like(low)
    edge[:-1] = low[:-1] & ~low[1:]
    canvas[edge] = rgb(hour["cloud edge"])


def disc(canvas, hour):
    """The sun or the moon, half in the sea."""
    distance = np.hypot(X - CENTRE, Y - (HORIZON - 4))
    for radius, code in zip((31, 27, 24), hour["disc"]):
        canvas[(distance < radius) & (Y < HORIZON)] = rgb(code)
    for x, y, radius in hour["craters"]:
        canvas[(np.hypot(X - x, Y - y) < radius) & (Y < HORIZON)] = rgb(hour["disc"][1])


def dash(canvas, row, left, length, code):
    canvas[row, max(0, left):max(0, left + length)] = rgb(code)


def glints(canvas, row, depth, half, source, hour):
    """The path of light on one row of the sea."""
    for turn in range(int(9 - 4 * depth)):
        length = source.randint(3, 5 + int(9 * depth))
        left = int(source.gauss(CENTRE, half * .52)) - length // 2
        if (row + turn) % 2 == 0 or depth < .15:
            near = abs(left + length / 2 - CENTRE) < half * .55
            dash(canvas, row, left, length, hour["glints"][0 if near else 1])


def waves(canvas, row, depth, half, source, hour):
    far, close, dark = hour["waves"]
    for _ in range(int(3 + 3 * depth)):
        length = source.randint(3, 5 + int(10 * depth))
        left = source.randint(-5, WIDTH)
        if abs(left - CENTRE) > half:
            light = far if depth < .5 else close
            dash(canvas, row, left, length, light if source.random() < .6 else dark)


def sea(canvas, hour):
    depth = (Y - HORIZON) / (HEIGHT - HORIZON)
    light = np.clip(.98 - depth * .95 - abs(X - CENTRE) / 330, 0, 1)
    canvas[HORIZON:] = dither(light, hour["water"], .55)[HORIZON:]
    source = random.Random(11)
    for row in range(HORIZON, HEIGHT):
        far = (row - HORIZON) / (HEIGHT - HORIZON)
        half = 30 - 10 * far + 22 * far * far
        glints(canvas, row, far, half, source, hour)
        waves(canvas, row, far, half, source, hour)
    canvas[HORIZON, abs(X[0] - CENTRE) < 44] = rgb(hour["disc"][2])
