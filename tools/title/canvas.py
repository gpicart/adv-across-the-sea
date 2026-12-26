"""The title screen's canvas, 240 x 160, and what it takes from the cartridge's label.

The label's own drawing (tools/label) is on a canvas of 256 x 130: `borrow`
paints a layer of it there and copies it here, moved.
"""
import os
import sys

import numpy as np
from PIL import Image

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "label"))
import pixels  # noqa: E402  (tools/label's)

WIDTH, HEIGHT = 240, 160
HORIZON, CENTRE = 94, 120
X, Y = np.meshgrid(np.arange(WIDTH), np.arange(HEIGHT))
CLEAR = (255, 0, 255)  # nothing is painted in it: it is see-through in the files


def blank():
    canvas = np.zeros((HEIGHT, WIDTH, 3), np.uint8)
    canvas[:] = CLEAR
    return canvas


def painted(canvas):
    return (canvas != CLEAR).any(2)


def borrow(canvas, layer, across, down, bottom=HEIGHT):
    """The label's layer, that far to the right and down, above the row `bottom`."""
    source = np.zeros((pixels.HEIGHT, pixels.WIDTH, 3), np.uint8)
    source[:] = CLEAR
    layer(source)
    rows, columns = np.where(painted(source))
    inside = ((rows + down >= 0) & (rows + down < bottom)
              & (columns + across >= 0) & (columns + across < WIDTH))
    rows, columns = rows[inside], columns[inside]
    canvas[rows + down, columns + across] = source[rows, columns]


def save(frames, folder, name, area=(0, 0, WIDTH, HEIGHT)):
    """The frames one under the other, each cut to the area: left, top, right, bottom."""
    left, top, right, bottom = area
    sheet = np.concatenate([frame[top:bottom, left:right] for frame in frames])
    alpha = painted(sheet).astype(np.uint8) * 255
    sheet = np.where(alpha[..., None] > 0, sheet, 0).astype(np.uint8)
    Image.fromarray(np.dstack([sheet, alpha])).save(os.path.join(folder, name + ".png"))
