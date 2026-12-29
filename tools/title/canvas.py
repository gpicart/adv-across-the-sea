"""The title screen's canvas, 240 x 160, and how its pictures are written."""
import os

import numpy as np
from PIL import Image

WIDTH, HEIGHT = 240, 160
HORIZON, CENTRE = 94, 120
CLEAR = (255, 0, 255)  # nothing is painted in it: it is see-through in the files
NAVY, CREAM = (26, 32, 58), (255, 241, 200)


def rgb(code):
    return tuple(int(code[i:i + 2], 16) for i in (0, 2, 4))


def blank():
    canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    canvas[:] = CLEAR
    return canvas


def picture():
    """The whole sunset, ship included."""
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), "picture.png")
    return np.asarray(Image.open(path).convert("RGB")).copy()


def painted(canvas):
    return (canvas != CLEAR).any(2)


def save(frames, folder, name, area=(0, 0, WIDTH, HEIGHT)):
    """The frames one under the other, each cut to the area: left, top, right, bottom."""
    left, top, right, bottom = area
    sheet = np.concatenate([frame[top:bottom, left:right] for frame in frames])
    alpha = painted(sheet).astype(np.uint8) * 255
    sheet = np.where(alpha[..., None] > 0, sheet, 0).astype(np.uint8)
    Image.fromarray(np.dstack([sheet, alpha])).save(os.path.join(folder, name + ".png"))
