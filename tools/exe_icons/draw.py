#!/usr/bin/env python3
"""Draws the icons the engine's own menus use, for the game's own package.

    python3 tools/exe_icons/draw.py <lucide-static folder> [<out folder>]
                                                  (default: exe/assets/lucide)

gen1recomp keeps its two sheets of icons in its launcher's folder, which its
licence keeps out of a fork. The icons themselves are Lucide's (lucide.dev,
ISC License): this draws the same ones again from Lucide's own files, in the
order src/ui/kit/Icons.lua of the pinned engine (.upstream) names them, white
on nothing, 96 pixels each. exe/src/own/NoLauncher.lua points the engine at
them.

The folder is the npm package lucide-static, unpacked (`npm pack
lucide-static`). Needs cairosvg and Pillow.
"""
import io
import os
import re
import sys

import cairosvg
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, "..", "..")
ENGINE_ICONS = os.path.join(ROOT, ".upstream", "src", "ui", "kit", "Icons.lua")
SHEETS = {"names": "icons.png", "editorNames": "editor.png"}
CELL = 96


def names(source, variable):
    """The list `local <variable> = { "a", "b", ... }` of the engine's file."""
    body = re.search(r"local " + variable + r" = \{(.*?)\n\}", source, re.S).group(1)
    return re.findall(r'"([^"]+)"', body)


def cell(folder, name):
    with open(os.path.join(folder, "icons", name + ".svg"), encoding="utf-8") as file:
        svg = file.read().replace("currentColor", "#ffffff")
    png = cairosvg.svg2png(bytestring=svg.encode(), output_width=CELL, output_height=CELL)
    return Image.open(io.BytesIO(png)).convert("RGBA")


def sheet(folder, listed):
    image = Image.new("RGBA", (CELL * len(listed), CELL), (0, 0, 0, 0))
    for i, name in enumerate(listed):
        image.paste(cell(folder, name), (i * CELL, 0))
    return image


def main():
    folder = sys.argv[1]
    out = sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "exe", "assets", "lucide")
    os.makedirs(out, exist_ok=True)
    with open(ENGINE_ICONS, encoding="utf-8") as file:
        source = file.read()
    for variable, name in SHEETS.items():
        sheet(folder, names(source, variable)).save(os.path.join(out, name))


if __name__ == "__main__":
    main()
