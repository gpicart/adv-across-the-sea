"""The two regions on the horizon: Kanto on the left, Hoenn on the right."""
import numpy as np

from pixels import HORIZON, WIDTH, X, Y, dots, rgb

COLUMNS = np.arange(WIDTH)
LIGHTS = "ffd76b"
PALM_LEAVES = ((-1, 0), (-2, -1), (-3, -1), (-4, 0), (-5, 1), (1, 0), (2, -1), (3, -1), (4, 0),
               (5, 1), (0, -1), (-1, -2), (-2, -3), (-3, -3), (1, -2), (2, -3), (3, -3), (-2, 1),
               (-3, 2), (2, 1), (3, 2))
LAVA = ((221, 56), (221, 57), (222, 58), (222, 59), (221, 60), (221, 61), (222, 62), (224, 56),
        (225, 57), (225, 58))


def ridge(points, seed, roughness):
    """The top of a hill in every column: a line through the points, made uneven."""
    line = np.interp(COLUMNS, *zip(*points))
    uneven = np.random.default_rng(seed).random(WIDTH // 4 + 1) * roughness - roughness / 2
    return line + np.interp(COLUMNS, np.arange(0, WIDTH + 4, 4), uneven)


def fill(canvas, top, code, rim=None):
    for column in COLUMNS:
        row = int(round(top[column]))
        if row < HORIZON:
            canvas[row:HORIZON, column] = rgb(code)
            canvas[row, column] = rgb(rim or code)


def snow(canvas, top):
    """The snow of Kanto's mountain, and its side in the sun."""
    for x in range(12, 62):
        row = int(round(top[x]))
        for y in range(row, min(HORIZON, row + 24)):
            if y < 58 + x * 7 % 5:
                canvas[y, x] = rgb("f6c3b4" if x > 33 else "a273ab")
            elif x > 34 + (y - 53) * .3:
                canvas[y, x] = rgb("6b3577")


def pines(canvas, top, code):
    for x in range(1, 56):
        if x % 4 == 1 or x % 7 == 3:
            for row in range(6):
                half = row // 2
                canvas[int(top[x]) - 5 + row, max(0, x - half):x + half + 1] = rgb(code)


def kanto(canvas):
    fill(canvas, ridge([(0, 60), (18, 59), (36, 62), (58, 70), (82, 82), (255, 90)], 3, 5),
         "6d3a86", "a34f8a")
    mountain = ridge([(0, 74), (8, 69), (30, 53), (33, 51), (38, 53), (60, 70), (76, 82), (255, 95)], 4, 2)
    fill(canvas, mountain, "47296b")
    snow(canvas, mountain)
    shore = ridge([(0, 71), (20, 74), (44, 78), (60, 82), (255, 95)], 8, 3)
    fill(canvas, shore, "2b1c52")
    pines(canvas, shore, "2b1c52")
    dots(canvas, ((8, 79), (12, 78), (15, 80), (22, 79), (27, 80), (33, 80), (38, 81), (44, 81)), LIGHTS)


def crater(canvas, top):
    """The volcano's side in the sun, its lava and its smoke."""
    for x in range(178, 216):
        row = int(round(top[x]))
        canvas[row:min(HORIZON, row + 3 + x * 5 % 4), x] = rgb("b24a74")
        canvas[row, x] = rgb("ff9d66")
    canvas[54:56, 219:227] = rgb("ffb84d")
    dots(canvas, LAVA, "ff7a4a")
    for puff in range(9):
        x, y, radius = 224 + puff * 4.2, 52 - puff * .55, 1.6 + puff * .42
        canvas[np.hypot(X - x, Y - y) < radius] = rgb("8a4a86")
        canvas[np.hypot(X - x + 1, Y - y - 1) < radius - 1.4] = rgb("c76a86")


def palm(canvas, x, ground, height, lean, code):
    trunk = [(x + round(lean * (step / height) ** 2 * 4), ground - step) for step in range(height)]
    leaves = [(x + lean * 4 + dx, ground - height + dy) for dx, dy in PALM_LEAVES]
    dots(canvas, trunk + leaves, code)


def hoenn(canvas):
    fill(canvas, ridge([(0, 95), (180, 84), (206, 70), (224, 63), (240, 66), (255, 60)], 13, 5),
         "7d3b80", "c25a7c")
    volcano = ridge([(0, 95), (176, 84), (196, 70), (213, 55), (217, 53), (219, 55), (226, 55),
                     (229, 53), (232, 56), (246, 68), (255, 72)], 14, 1.6)
    fill(canvas, volcano, "522a6c")
    crater(canvas, volcano)
    fill(canvas, ridge([(0, 95), (196, 83), (214, 78), (234, 74), (255, 72)], 18, 2), "331a50")
    for x, ground, height, lean in ((226, 78, 11, -1), (237, 76, 14, 1), (249, 75, 10, -1)):
        palm(canvas, x, ground, height, lean, "331a50")
    dots(canvas, ((206, 81), (211, 80), (217, 80), (230, 79), (242, 79), (246, 80)), LIGHTS)
