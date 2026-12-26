"""The title: letters of a font turned into pixels, with colours and an outline."""
import numpy as np
from PIL import Image, ImageDraw, ImageFont

from pixels import HEIGHT, WIDTH, grow, palette, rgb

FONT = "/usr/share/fonts/truetype/crosextra/Caladea-Bold.ttf"  # Debian: fonts-crosextra-caladea
DARK = "2a1650"
FINE = 8  # each letter is drawn this many times larger, then reduced


def glyph(char, font, size):
    left, _, right, _ = font.getbbox(char)
    image = Image.new("L", (right - left + FINE, int(size * FINE * 1.4)), 0)
    ImageDraw.Draw(image).text((-left, 0), char, font=font, fill=255)
    return image.resize((max(1, round(image.width / FINE)), image.height // FINE), Image.BOX)


def letters(text, size, spacing):
    """The text as a mask, without empty rows or columns around it."""
    font = ImageFont.truetype(FONT, size * FINE)
    x, placed = 0, []
    for char in text:
        if char == " ":
            x += int(size * .30) + spacing
            continue
        image = glyph(char, font, size)
        placed.append((x, image))
        x += image.width - 1 + spacing
    line = Image.new("L", (x + 4, int(size * 1.4)), 0)
    for left, image in placed:
        line.paste(255, (left, 0), image)
    mask = np.asarray(line) > 118
    rows, columns = np.where(mask.any(1))[0], np.where(mask.any(0))[0]
    return mask[rows[0]:rows[-1] + 1, columns[0]:columns[-1] + 1]


def arch(column, width):
    """How much lower a column of the title goes: four pixels at the ends."""
    return int(round(((column - width / 2) / (width / 2)) ** 2 * 4))


def place(mask, y, drop):
    """The mask in the middle of the canvas, and each pixel's row in the letter."""
    height, width = mask.shape
    left = (WIDTH - width) // 2
    full, row = np.zeros((HEIGHT, WIDTH), bool), np.zeros((HEIGHT, WIDTH), int)
    for j, i in zip(*np.where(mask)):
        at = y + j + (drop(i, width) if drop else 0), left + i
        full[at], row[at] = True, j
    return full, row


def paint(canvas, full, row, height, codes):
    colours = palette(codes)
    canvas[full] = colours[np.minimum(row[full] * len(colours) // height, len(colours) - 1)]


def small_line(canvas, text, y, colours, bars):
    """A line of small capitals between two bars, each `bars` pixels long."""
    codes, bar = colours
    mask = letters(text, 13, 2)
    full, row = place(mask, y, None)
    canvas[grow(full, 1)] = rgb(DARK)
    paint(canvas, full, row, mask.shape[0], codes)
    start = (WIDTH - mask.shape[1]) // 2 - 2
    end = start + mask.shape[1] + 5
    for left, right in ((start - bars, start), (end, end + bars)):
        canvas[y + 5, left:right] = rgb(bar)
        canvas[y + 6, left:right] = rgb(DARK)


def plate(canvas, area, rim):
    """A dark plate with a thin rim and its corners cut, for a line to be read on."""
    left, top, right, bottom = area
    canvas[top - 1:bottom + 2, left + 1:right] = rgb(DARK)
    canvas[top + 1:bottom, left - 1:right + 2] = rgb(DARK)
    canvas[[top, bottom], left + 1:right] = rgb(rim)
    canvas[top + 1:bottom, [left, right]] = rgb(rim)


def big_line(canvas, colours):
    codes, rim = colours
    mask = letters("ACROSS THE SEA", 27, 1)
    full, row = place(mask, 20, arch)
    outline = grow(full, 2)
    canvas[grow(outline, 1)] = rgb(rim)
    shadow = np.zeros_like(outline)
    shadow[2:, 1:] = outline[:-2, :-1]
    canvas[shadow & ~outline] = rgb("1d1b4b")
    canvas[outline] = rgb(DARK)
    paint(canvas, full, row, mask.shape[0], codes)
