"""The name, the light that goes over it, and PRESS START."""
import numpy as np

from canvas import CENTRE, HEIGHT, WIDTH, X, Y, blank
from hours import SUNSET
import lettering
from pixels import grow, rgb

SHINE_FRAMES = 20
BAR = 40  # each one beside the small line
SMALL_ROW, BIG_ROW, PRESS_ROW = 5, 21, 145


def place(mask, row, drop=None):
    """The mask in the middle of the canvas, and each pixel's row in its letter."""
    height, width = mask.shape
    full, rows = np.zeros((HEIGHT, WIDTH), bool), np.zeros((HEIGHT, WIDTH), int)
    for j, i in zip(*np.where(mask)):
        at = row + j + (drop(i, width) if drop else 0), CENTRE - width // 2 + i
        full[at], rows[at] = True, j
    return full, rows


def small_line():
    canvas, (codes, bar) = blank(), SUNSET["small line"]
    mask = lettering.letters("A TALE", 13, 2)
    full, rows = place(mask, SMALL_ROW)
    canvas[grow(full, 1)] = rgb(lettering.DARK)
    lettering.paint(canvas, full, rows, mask.shape[0], codes)
    start = CENTRE - mask.shape[1] // 2 - 3
    end = start + mask.shape[1] + 6
    for left in (start - BAR, end):
        canvas[SMALL_ROW + 5, left:left + BAR] = rgb(bar)
        canvas[SMALL_ROW + 6, left:left + BAR] = rgb(lettering.DARK)
    return canvas


def big_letters():
    mask = lettering.letters("ACROSS THE SEA", 28, 1)
    return place(mask, BIG_ROW, lettering.arch) + (mask.shape[0],)


def big_line():
    canvas, (codes, rim) = blank(), SUNSET["big line"]
    full, rows, height = big_letters()
    outline = grow(full, 2)
    around = grow(outline, 1)
    shadow = np.zeros_like(around)
    shadow[2:, 1:] = around[:-2, :-1]
    canvas[shadow] = rgb("1d1b4b")
    canvas[around] = rgb(rim)
    canvas[outline] = rgb(lettering.DARK)
    lettering.paint(canvas, full, rows, height, codes)
    return canvas


def shine(frame):
    """A slanted band of light, only on the letters."""
    canvas, (full, _, _) = blank(), big_letters()
    middle = -20 + (WIDTH + 60) * frame / (SHINE_FRAMES - 1)
    away = abs(X + (Y - BIG_ROW) * .6 - middle)
    canvas[full & (away < 11)] = rgb("fff3c4")
    canvas[full & (away < 6)] = rgb("ffffff")
    return canvas


def press_start():
    canvas = blank()
    mask = lettering.letters("PRESS START", 11, 2)
    full, _ = place(mask, PRESS_ROW)
    canvas[grow(full, 2)] = rgb("1d1b4b")
    canvas[full] = rgb("fff6d8")
    return canvas
