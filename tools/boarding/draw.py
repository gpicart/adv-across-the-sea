#!/usr/bin/env python3
"""Draws the letters of the game's own first screen (exe/src/own/Boarding*.lua).

    PIXELIFY=<PixelifySans-Medium.ttf> python3 tools/boarding/draw.py [<folder>]
                                                  (default: exe/assets)

Three files, each a row of letters the way LOVE's image fonts want them: a
column of the first pixel's colour between one letter and the next.

    serif_big.png, serif.png   Caladea Bold (tools/label/lettering.py)
    small.png                  Pixelify Sans Medium, by Stefie Justprince
                               (SIL Open Font License 1.1; fonts.google.com)

Needs numpy, Pillow, Caladea Bold (Debian: fonts-crosextra-caladea) and that font's file.
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(HERE, "..", "label"))
import lettering  # noqa: E402

OUT = os.path.join(HERE, "..", "..", "exe", "assets")
# The same list, in the same order, is in exe/src/own/BoardingWords.lua.
GLYPHS = " ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789.,!?'-:%é"
BETWEEN = (255, 0, 255, 255)
INK = (255, 255, 255, 255)


def serif_masks(size):
    """Each letter as the title draws it, all of one height."""
    font = ImageFont.truetype(lettering.FONT, size * lettering.FINE)
    masks = {}
    for char in GLYPHS:
        if char == " ":
            masks[char] = np.zeros((int(size * 1.4), int(size * .30) + 1), bool)
            continue
        mask = np.asarray(lettering.glyph(char, font, size)) > 118
        columns = np.where(mask.any(0))[0]
        masks[char] = mask[:, columns[0]:columns[-1] + 1]
    return masks


def small_masks(path, size=10):
    font = ImageFont.truetype(path, size, layout_engine=ImageFont.Layout.BASIC)
    ascent, descent = font.getmetrics()
    masks = {}
    for char in GLYPHS:
        width = max(1, round(font.getlength(char)))
        image = Image.new("1", (width, ascent + descent), 0)
        draw = ImageDraw.Draw(image)
        draw.fontmode = "1"
        draw.text((0, 0), char, font=font, fill=1)
        masks[char] = np.asarray(image, bool)
    return masks


def trimmed(masks):
    """Without the rows no letter uses."""
    used = np.any([mask.any(1) for mask in masks.values()], 0)
    rows = np.where(used)[0]
    return {char: mask[rows[0]:rows[-1] + 1] for char, mask in masks.items()}


def strip(masks, gap):
    """`gap` empty columns after each letter: an image font has no spacing of its own."""
    masks = trimmed(masks)
    height = next(iter(masks.values())).shape[0]
    columns = [np.full((height, 1, 4), BETWEEN, np.uint8)]
    for char in GLYPHS:
        mask = np.pad(masks[char], ((0, 0), (0, gap)))
        cell = np.zeros(mask.shape + (4,), np.uint8)
        cell[mask] = INK
        columns += [cell, np.full((height, 1, 4), BETWEEN, np.uint8)]
    return Image.fromarray(np.concatenate(columns, 1))


def main():
    folder = sys.argv[1] if len(sys.argv) > 1 else OUT
    os.makedirs(folder, exist_ok=True)
    strip(serif_masks(13), 1).save(os.path.join(folder, "serif_big.png"))
    strip(serif_masks(11), 1).save(os.path.join(folder, "serif.png"))
    strip(small_masks(os.environ["PIXELIFY"]), 0).save(os.path.join(folder, "small.png"))


if __name__ == "__main__":
    main()
