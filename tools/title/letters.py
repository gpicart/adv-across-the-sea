"""The name and PRESS START, drawn by hand row by row: "3 ##.." is that row three times.

NAME is an ocean liner's poster of the thirties: tall, with one thick side and one thin.
"""
import numpy as np

from canvas import CENTRE, CREAM, NAVY, blank

NAME = {
    "A": "4 .....#####.....|4 ....#######....|4 ...##..#####...|3 ..##....#####..|"
         "1 ..###########..|1 .#############.|3 .##......#####.|4 ##........#####",
    "C": "1 ....######..|1 ..#########.|1 .######..###|1 .#####....##|1 #####.....##|"
         "2 #####.......|10 #####.......|2 #####.......|1 #####.....##|1 .#####....##|"
         "1 .######..###|1 ..#########.|1 ....######..",
    "R": "1 ##########..|1 ###########.|1 #####...###.|1 #####....###|6 #####.....##|"
         "1 #####....###|1 #####...###.|1 ###########.|1 ##########..|1 #####.###...|"
         "2 #####.####..|3 #####..####.|2 #####...####|2 #####....####",
    "O": "1 ....######....|1 ..##########..|1 .######..###..|1 .#####....###.|2 #####......##.|"
         "12 #####.......##|2 #####......##.|1 .#####....###.|1 .######..###..|1 ..##########..|"
         "1 ....######....",
    "S": "1 ...#######..|1 .##########.|1 .###....###.|1 ###......##.|2 ##.......##.|"
         "1 ###.........|1 #####.......|1 #######.....|1 .########...|1 ..########..|"
         "1 ...########.|1 .....#######|1 .......#####|1 ........####|1 .........###|"
         "4 ##.......###|1 ##.......##.|1 ###.....###.|1 .##########.|1 ..#######...",
    "T": "2 #############|2 ##..#####..##|20 ....#####....",
    "H": "13 #####.....##|2 ############|9 #####.....##",
    "E": "2 ###########|2 #####....##|9 #####......|2 #########..|5 #####......|2 #####....##|"
         "2 ###########",
}

SMALL = {
    "A": "1 .####.|3 ##..##|1 ######|2 ##..##",
    "T": "1 ######|6 ..##..",
    "L": "6 ##...|1 #####",
    "E": "1 #####|2 ##...|1 ####.|2 ##...|1 #####",
    "P": "1 #####.|3 ##..##|1 #####.|2 ##....",
    "R": "1 #####.|3 ##..##|1 #####.|2 ##..##",
    "S": "1 .####.|1 ##..##|1 ##....|1 .####.|1 ....##|1 ##..##|1 .####.",
}

CLOSER = {"RO": 0, "TH": 0, "EA": -1, "AC": -1}  # pairs with a gap of their own
SMALL_ROW, BIG_ROW, PRESS_ROW = 6, 20, 145


def glyph(text):
    rows = []
    for part in text.split("|"):
        times, row = part.split(" ")
        rows += [row] * int(times)
    wide = max(map(len, rows))
    return np.array([[cell == "#" for cell in row.ljust(wide, ".")] for row in rows])


def line(font, text, gap, space):
    """The mask of a line of text."""
    parts, x = [], 0
    for i, letter in enumerate(text):
        if letter == " ":
            x += space
            continue
        shape = glyph(font[letter])
        x += CLOSER.get(text[i - 1:i + 1], 0) if font is NAME and i else 0
        parts.append((x, shape))
        x += shape.shape[1] + gap
    mask = np.zeros((parts[0][1].shape[0], x - gap), bool)
    for left, shape in parts:
        mask[:, left:left + shape.shape[1]] |= shape
    return mask


def write(mask, row, shadow):
    """The line in the middle of the screen, over its shadow: each step is (right, down)."""
    canvas, left = blank(), CENTRE - mask.shape[1] // 2
    rows, columns = np.where(mask)
    for across, down in shadow:
        canvas[rows + row + down, columns + left + across] = NAVY
    canvas[rows + row, columns + left] = CREAM
    return canvas


def small_line():
    return write(line(SMALL, "A TALE", 4, 8), SMALL_ROW, [(1, 1)])


def big_line():
    return write(line(NAME, "ACROSS THE SEA", 3, 8), BIG_ROW, [(1, 1), (2, 2)])


def press_start():
    return write(line(SMALL, "PRESS START", 2, 5), PRESS_ROW, [(1, 0), (0, 1), (1, 1)])
