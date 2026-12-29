"""The ship: cut out of the picture, with its windows drawn again, evenly."""
import numpy as np
from PIL import Image, ImageDraw

from canvas import CLEAR, blank, painted, picture, rgb

LEFT, WATERLINE = 114, 137  # LEFT is where its wake begins: the columns below count from it
WHITE, GREY, GLASS = rgb("e4e6e5"), rgb("a9b8c1"), rgb("3e6e82")
RED, DARK_RED = rgb("d0525e"), rgb("a13f58")
# The picture's colours that the ship has; the water near it has none of them.
PAINT = [rgb(code) for code in (
    "1b2f4b 1d3543 1e293e 182f49 153a49 25464b 292d3e 2b514f 32596a a13f58 a9b8c1 b4445e b7435e b93d4b "
    "c0505e d0525e e4e6e5 8b455e cf5860 df735e e3705d e3765e f9a25c fbd896 fbeebf fcc980 d3aa93").split()]
FUNNELS = ((47, 4, 3), (59, 5, 3))  # first column, how many red, how many dark


def grown(seed, inside):
    """The seed and all of `inside` that touches it, side by side."""
    while True:
        more = seed.copy()
        more[1:] |= seed[:-1]
        more[:-1] |= seed[1:]
        more[:, 1:] |= seed[:, :-1]
        more[:, :-1] |= seed[:, 1:]
        more &= inside
        if (more == seed).all():
            return seed
        seed = more


def shape(source):
    """Where the ship is: its colours, joined to the hull, and what they enclose."""
    paint = np.zeros(source.shape[:2], bool)
    for color in PAINT:
        paint |= (abs(source.astype(int) - color).max(2) <= 3)
    paint[:103] = paint[WATERLINE:] = False
    paint[:, :LEFT + 26] = paint[:, LEFT + 111:] = False
    paint[103, :LEFT + 74] = False  # light on the water, touching the funnel
    paint[131:, :LEFT + 28] = paint[134:, LEFT + 104:] = False
    seed = np.zeros_like(paint)
    seed[133, LEFT + 40] = True
    ship = grown(seed, paint)
    outside = np.zeros_like(ship)
    outside[0, 0] = True
    return ~grown(outside, ~ship)


def windows(canvas):
    """Three decks and the bridge, each with its windows at the same distance."""
    def pane(column, row, wide=1, high=1, color=GLASS):
        canvas[row:row + high, LEFT + column:LEFT + column + wide] = color
    pane(41, 117, 45, 3, WHITE)
    pane(34, 122, 58, 2, WHITE)
    pane(29, 127, 70, 2, WHITE)
    pane(74, 113, 10, 2, WHITE)
    for column in range(45, 84, 3):
        pane(column, 118)
    for column in range(37, 90, 3):
        pane(column, 122)
        pane(column, 123, color=GREY)
    for column in range(33, 98, 5):
        pane(column, 127, 2, 2)
    for column in range(75, 84, 2):
        pane(column, 113, high=2)


def funnels(canvas):
    for first, red, dark in FUNNELS:
        for row in (106, 107):
            left = LEFT + first - 1
            canvas[row, left:left + red] = rgb("b93d4b")
            canvas[row, left + red:left + red + dark - 1] = DARK_RED


def ropes(canvas):
    image = Image.fromarray(canvas)
    pen = ImageDraw.Draw(image)
    pen.line((LEFT + 36, 111, LEFT + 45, 107), fill=rgb("5a4a64"))
    pen.line((LEFT + 84, 104, LEFT + 102, 114), fill=rgb("3c5566"))
    canvas[:] = np.asarray(image)


def liner():
    source, canvas = picture(), blank()
    ropes(canvas)
    where = shape(source)
    canvas[where] = source[where]
    windows(canvas)
    funnels(canvas)
    return canvas


if __name__ == "__main__":  # a look at it
    ship = liner()
    ship[~painted(ship)] = rgb("4a90a0")
    Image.fromarray(ship[98:142, 110:240]).resize((1300, 440), 0).save("/tmp/ship.png")
