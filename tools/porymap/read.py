#!/usr/bin/env python3
"""Brings the maps painted in Porymap back into the mod.

    python3 tools/porymap/read.py <pokefirered> [--all] [<map>...]

Run from the repository's root.  Without maps it takes those whose files are
not as tools/porymap/build.py wrote them.  It writes the ground and the
buildings of each, or the size and the furniture of an inside, in adv_across_the_sea/src/Painted<Map>.lua, lists them in
src/PaintedMaps.lua, and tells what else was moved, which is put by hand in the
map's own file.  docs/dev/porymap.md says the rest."""
import json
import pathlib
import re
import sys

import grounds
import rooms
from blocks import read_notes
from kinds import Kinds
from painting import Painting

SOURCES = pathlib.Path("adv_across_the_sea/src")
LIST = SOURCES / "PaintedMaps.lua"
MOST_KINDS = 255
FILE = """-- {title}'s ground, painted in Porymap: tools/porymap/read.py writes this file
-- and src/PaintedGrid.lua says what is in it.
return {{
  width = {width}, height = {height},
  kinds = {{
{kinds}
  }},
  cells = [[
{cells}
  ]],
  things = {{
{things}
  }},
}}
"""


def title(map_id):
    return " ".join(word.capitalize() for word in map_id.split("_")[1:])


def module(map_id):
    return "Painted" + title(map_id).replace(" ", "")


def lua(painting, cells):
    order = sorted(set(cells))
    if len(order) > MOST_KINDS:
        raise SystemExit(f"{painting.row['id']} has {len(order)} kinds of cells, and there is room for {MOST_KINDS}")
    number = {cell: i for i, cell in enumerate(order, 1)}
    width = painting.width
    lines = ["".join(f"{number[cell]:02X}" for cell in cells[at:at + width]) for at in range(0, len(cells), width)]
    return FILE.format(
        title=title(painting.row["id"]), width=width, height=painting.height,
        kinds="\n".join(f"    {{ 0x{b:03X}, 0x{c:02X}, {e}, 0x{does:02X} }}," for b, c, e, does in order),
        cells="\n".join("    " + line for line in lines),
        things="\n".join(f'    {{ "{name}", {x}, {y} }},' for name, x, y in painting.things()),
    )


def enlist(names):
    """Adds them to src/PaintedMaps.lua."""
    text = LIST.read_text()
    listed = dict(re.findall(r"^  (\w+) = \"(\w+)\",$", text, re.M))
    listed.update(names)
    rows = "".join(f'  {map_id} = "{name}",\n' for map_id, name in sorted(listed.items()))
    LIST.write_text(text[:text.index("return {")] + "return {\n" + rows + "}\n")


def main():
    options, arguments = [a for a in sys.argv[1:] if a[0] == "-"], [a for a in sys.argv[1:] if a[0] != "-"]
    project, wanted = pathlib.Path(arguments[0]), arguments[1:]
    block_sets = grounds.block_sets(project)
    sizes = {thing["name"]: thing for thing in read_notes(project, "things.json")}
    rows = [json.loads(path.read_text()) for path in sorted((project / "johto").glob("??_*.json"))]
    kinds, written = Kinds(project, [row for row in rows if "tileset" not in row]), {}
    for row in rows:
        isInside = "tileset" in row
        if isInside:
            painting = rooms.Room(project, row, rooms.BLOCKS, sizes)
        else:
            painting = Painting(project, row, block_sets[row.get("ground", "")], sizes)
        cells = None if isInside else painting.cells(kinds)
        if row["id"] not in wanted and (wanted or "--all" not in options and painting.is_same(cells)):
            continue
        name = row.get("file") or module(row["id"])
        written[row["id"]] = name
        text = painting.lua(title(row["id"])) if isInside else lua(painting, cells)
        (SOURCES / (name + ".lua")).write_text(text)
        print(row["id"])
        for line in painting.moved():
            print("  " + line)
    enlist({row["id"]: written[row["id"]] for row in rows if row["id"] in written and not row.get("file")})
    print(f"{len(written)} of {len(rows)} maps written in {SOURCES}")


if __name__ == "__main__":
    main()
