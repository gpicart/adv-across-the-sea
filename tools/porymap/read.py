#!/usr/bin/env python3
"""Brings the maps painted in Porymap back into the mod.

    python3 tools/porymap/read.py <pokefirered> [--all] [<map>...]

Run from the repository's root.  Without maps it takes those whose files are
not as tools/porymap/build.py wrote them.  It writes the ground and the
buildings of each in adv_across_the_sea/src/Painted<Map>.lua, lists them in
src/PaintedMaps.lua, and tells what else was moved, which is put by hand in the
map's own file.  docs/dev/porymap.md says the rest."""
import json
import pathlib
import re
import sys

import moves
from blocks import BlockSet, constant, corner, read_notes, unpack
from kinds import Kinds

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


class Painting:
    """A map as Porymap saved it."""

    def __init__(self, project, row, block_set, sizes):
        layouts = json.loads((project / "data/layouts/layouts.json").read_text())["layouts"]
        self.layout = next(l for l in layouts if l.get("id") == "LAYOUT_" + row["id"])
        self.row, self.block_set, self.sizes = row, block_set, sizes
        self.width, self.height = self.layout["width"], self.layout["height"]
        self.saved = json.loads((project / "data/maps" / row["id"] / "map.json").read_text())
        self.words = unpack((project / self.layout["blockdata_filepath"]).read_bytes())
        self.border = [block for block, _, _ in unpack((project / self.layout["border_filepath"]).read_bytes())]
        self.notes = []
        for part, wanted in (("primary", "gTileset_General"), ("secondary", "gTileset_Johto")):
            if self.layout[part + "_tileset"] != wanted:
                raise SystemExit(f"{row['id']}: its {part} tileset must be {wanted}")

    def before(self, x, y):
        """A cell when the map was written; None in one of another size, where
        nothing says which cell is which."""
        if (self.width, self.height) != (self.row["width"], self.row["height"]):
            return None
        return self.row["cells"][y * self.width + x]

    def cells(self, kinds):
        """{ block, coll, elev, behavior } of each, in the mod's numbers."""
        out = []
        for at, (block, collision, _) in enumerate(self.words):
            x, y = at % self.width, at // self.width
            own = self.block_set.to_mod(block)
            if own is None:
                raise SystemExit(f"{self.row['id']}: the block at {x},{y} is an empty one of Johto's set")
            before = self.before(x, y)
            if kinds.is_door(own) and (not before or before[0] != own):
                self.notes.append(f"a door was painted at {x},{y}: say where it leads")
            out.append((own, *kinds.painted(own, collision, before)))
        return out

    def things(self):
        names = {constant(name): name for name in self.sizes}
        found = [e for e in self.saved.get("object_events") or [] if e["graphics_id"] in names]
        rows = []
        for event in found:
            name = names[event["graphics_id"]]
            rows.append((name, *corner(self.sizes[name], event["x"], event["y"])))
        return rows

    def moved(self):
        out = self.notes + moves.all_of(self.row, self.sizes, self.saved)
        if self.border != [self.block_set.to_porymap(block) for block in self.row["border"]]:
            out.append("what is seen past its edges was changed: it is the letter `border` of the map's file")
        if (self.width, self.height) != (self.row["width"], self.row["height"]):
            out.append(f"it was {self.row['width']}x{self.row['height']} and is {self.width}x{self.height}: "
                       "look at its connections")
        return out

    def is_same(self, cells):
        same = [tuple(cell) for cell in self.row["cells"]] == cells and not self.moved()
        return same and self.things() == [tuple(thing) for thing in self.row["things"]]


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
    block_set = BlockSet(read_notes(project, "blocks.json"))
    sizes = {thing["name"]: thing for thing in read_notes(project, "things.json")}
    rows = [json.loads(path.read_text()) for path in sorted((project / "johto").glob("JO_*.json"))]
    kinds, written = Kinds(project, rows), {}
    for row in rows:
        painting = Painting(project, row, block_set, sizes)
        cells = painting.cells(kinds)
        if row["id"] not in wanted and (wanted or "--all" not in options and painting.is_same(cells)):
            continue
        written[row["id"]] = module(row["id"])
        (SOURCES / (module(row["id"]) + ".lua")).write_text(lua(painting, cells))
        print(row["id"])
        for line in painting.moved():
            print("  " + line)
    enlist(written)
    print(f"{len(written)} of {len(rows)} maps written in {SOURCES}")


if __name__ == "__main__":
    main()
