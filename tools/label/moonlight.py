"""Turns the sunset of the title screen into a night with a moon.

Each colour becomes one of the night's by how light it is: the sun is the
moon, and its path on the sea is silver.
"""
import random

import numpy as np

from pixels import WIDTH, palette, rgb

NIGHT = "070b26 0a1233 101c48 18306a 23508c 3f7cb0 7fb2d4 cfe4ee fdfbe8"
GLASS, LAMP = "3e6e82", "ffd76b"  # a window of the ship, and what it is at night
MOON = "f6f8ea"
COAST = 5  # rows above the horizon with the lights of the towns


def light(canvas):
    return canvas @ np.array((.35, .45, .2)) / 255


def by_night(canvas, bright, own):
    """In the night's colours, but for a share of its own."""
    colours = palette(NIGHT).astype(float)
    step = np.round(np.clip(light(canvas) * bright, 0, 1) * (len(colours) - 1)).astype(int)
    return np.clip(colours[step] * (1 - own) + canvas * own, 0, 255).astype(np.uint8)


def stars(canvas, sky, horizon):
    source = random.Random(7)
    for _ in range(170):
        x, y = source.randrange(WIDTH), int(source.random() ** 1.2 * (horizon - 32))
        if sky[y, x] < .55:
            canvas[y, x] = rgb(source.choice(("ffffff", "cfe0ff", "8fa6e0", "8fa6e0")))


def scene(canvas, horizon):
    dark, coast = by_night(canvas, .9, 0), slice(horizon - COAST, horizon - 1)
    dark[light(canvas) > .88] = rgb(MOON)
    lamps = (light(canvas[coast]) > .7) & (np.abs(np.arange(WIDTH) - WIDTH / 2) > 50)
    dark[coast][lamps] = rgb(LAMP)
    stars(dark, light(canvas), horizon)
    return dark


def ship(canvas):
    dark = by_night(canvas, .85, .3)
    dark[(canvas == rgb(GLASS)).all(2)] = rgb(LAMP)
    return dark
