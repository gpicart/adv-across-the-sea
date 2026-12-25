"""The canvas of the cartridge's label and the ways of filling it.

A canvas is a numpy array of HEIGHT x WIDTH colours. Colours are written as
RRGGBB, and a palette is a line of them, dark to light.
"""
import numpy as np
from PIL import Image

WIDTH, HEIGHT = 256, 130
HORIZON = 82
CENTRE = 128
SCALE = 4  # 1024 x 520: the shape the launcher gives a GBA label
X, Y = np.meshgrid(np.arange(WIDTH), np.arange(HEIGHT))
BAYER = np.array([[0, 8, 2, 10], [12, 4, 14, 6], [3, 11, 1, 9], [15, 7, 13, 5]]) / 16 + 1 / 32


def rgb(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))


def palette(codes):
    return np.array([rgb(code) for code in codes.split()], np.uint8)


def dither(values, codes, softness):
    """Values from 0 to 1 as colours; the lower the softness, the flatter the bands."""
    colours = palette(codes)
    height, width = values.shape
    threshold = np.tile(BAYER, (height // 4 + 1, width // 4 + 1))[:height, :width]
    place = np.clip(values, 0, .9999) * (len(colours) - 1)
    step = place.astype(int)
    rest = np.clip((place - step - .5) / softness + .5, 0, 1)
    return colours[np.minimum(step + (rest > threshold), len(colours) - 1)]


def noise(width, height, size, seed, octaves=4):
    """Smooth noise from 0 to 1 with spots of about that size."""
    source = np.random.default_rng(seed)
    total, weight, sum_of_weights = np.zeros((height, width)), 1, 0
    for octave in range(octaves):
        cells = [max(2, int(side / size * 2 ** octave) + 2) for side in (height, width)]
        grid = Image.fromarray((source.random(cells) * 255).astype(np.uint8))
        total += np.asarray(grid.resize((width, height), Image.BICUBIC)) / 255 * weight
        sum_of_weights += weight
        weight /= 2
    return total / sum_of_weights


def grow(mask, times):
    """The mask, that many pixels wider: a cross first, then a square, in turns."""
    for turn in range(times):
        wide = mask.copy()
        wide[1:] |= mask[:-1]
        wide[:-1] |= mask[1:]
        wide[:, 1:] |= mask[:, :-1]
        wide[:, :-1] |= mask[:, 1:]
        if turn % 2:
            wide[1:, 1:] |= mask[:-1, :-1]
            wide[:-1, :-1] |= mask[1:, 1:]
            wide[1:, :-1] |= mask[:-1, 1:]
            wide[:-1, 1:] |= mask[1:, :-1]
        mask = wide
    return mask


def dots(canvas, places, code):
    for x, y in places:
        if 0 <= x < WIDTH and 0 <= y < HEIGHT:
            canvas[y, x] = rgb(code)


def save(canvas, path):
    size = (WIDTH * SCALE, HEIGHT * SCALE)
    Image.fromarray(canvas).resize(size, Image.NEAREST).save(path)
