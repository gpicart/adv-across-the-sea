#!/usr/bin/env python3
"""Draws the cartridge's label: the ship at sunset between Kanto and Hoenn.

    python3 tools/label/draw.py [<file>]    (default: carts/across_the_sea/label.png)

Every pixel is made here: nothing comes from a game. Needs numpy, Pillow and
the font Caladea Bold (lettering.py).
"""
import os
import random
import sys

import numpy as np

import coasts
import lettering
import ship
from pixels import CENTRE, HEIGHT, HORIZON, WIDTH, X, Y, dither, noise, rgb, save

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..")
LABEL = os.path.join(ROOT, "carts", "across_the_sea", "label.png")


def sky(canvas):
    glow = np.clip(1 - np.hypot((X - CENTRE) * .62, Y - HORIZON) / 104, 0, 1)
    height = np.clip(Y / HORIZON, 0, 1) * np.clip(1.12 - abs(X - CENTRE) / 420, 0, 1)
    canvas[:] = dither(.25 * glow + .75 * height,
                       "1d1b4b 2c2466 4a2d7c 76358a a8427f d9566a f47a55 fda457 ffcf6e", .7)


def clouds(canvas):
    """Long and flat, lit from below."""
    streaks = noise(WIDTH, HEIGHT * 6, 70, 9)[::6]
    cloud = (streaks - .5) * 1.7 + (noise(WIDTH, HEIGHT, 60, 5) - .5) * .8
    for limit, code in ((.12, "5b2f7d"), (.19, "8b3b83"), (.27, "c14f77")):
        canvas[(cloud > limit + np.where(Y < 22, .06, 0)) & (Y > 8) & (Y < 66)] = rgb(code)
    low = (cloud > .12) & (Y < 66) & (Y > 30)
    edge = np.zeros_like(low)
    edge[:-1] = low[:-1] & ~low[1:]
    canvas[edge] = rgb("ffb066")


def sun(canvas):
    distance = np.hypot(X - CENTRE, Y - (HORIZON - 4))
    for radius, code in ((31, "ffc062"), (27, "ffdc83"), (24, "fff3b8")):
        canvas[(distance < radius) & (Y < HORIZON)] = rgb(code)


def dash(canvas, row, left, length, code):
    canvas[row, max(0, left):max(0, left + length)] = rgb(code)


def glints(canvas, row, depth, half, source):
    """The sun's path on one row of the sea."""
    for turn in range(int(9 - 4 * depth)):
        length = source.randint(3, 5 + int(9 * depth))
        left = int(source.gauss(CENTRE, half * .52)) - length // 2
        if (row + turn) % 2 == 0 or depth < .15:
            near = abs(left + length / 2 - CENTRE) < half * .55
            dash(canvas, row, left, length, "ffe08a" if near else "ffb066")


def waves(canvas, row, depth, half, source):
    for _ in range(int(3 + 3 * depth)):
        length = source.randint(3, 5 + int(10 * depth))
        left = source.randint(-5, WIDTH)
        if abs(left - CENTRE) > half:
            light = "7d4a96" if depth < .5 else "3f4596"
            dash(canvas, row, left, length, light if source.random() < .6 else "171c50")


def sea(canvas):
    depth = (Y - HORIZON) / (HEIGHT - HORIZON)
    light = np.clip(.98 - depth * .95 - abs(X - CENTRE) / 330, 0, 1)
    water = dither(light, "141a4a 1f2563 34317c 5c3b8a 914882 c95c74 f08261", .55)
    canvas[HORIZON:] = water[HORIZON:]
    source = random.Random(11)
    for row in range(HORIZON, HEIGHT):
        far = (row - HORIZON) / (HEIGHT - HORIZON)
        half = 30 - 10 * far + 22 * far * far
        glints(canvas, row, far, half, source)
        waves(canvas, row, far, half, source)
    canvas[HORIZON, abs(X[0] - CENTRE) < 44] = rgb("fff3b8")


def main():
    canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    for layer in (sky, clouds, sun, coasts.kanto, coasts.hoenn, sea, ship.sail,
                  lettering.small_line, lettering.big_line):
        layer(canvas)
    save(canvas, sys.argv[1] if len(sys.argv) > 1 else LABEL)


if __name__ == "__main__":
    main()
