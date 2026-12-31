"""Johto's insides in Porymap's folder and back: a room is its size and its
furniture (adv_across_the_sea/src/RoomBlocks.lua).  Its walls and floor are
only there to be seen, in sets of tiles of their own."""
from collections import Counter

import tileset
from blocks import GENERAL, MOST, corner
from joined import fewer_blocks, fewer_tiles
from painting import Painting

FOLDER = "data/tilesets/secondary/johto_"
FILE = """-- {title}, furnished in Porymap: tools/porymap/read.py writes this file, and
-- src/RoomBlocks.lua says what is in it.
return {{{size}
  things = {{
{things}
  }},
}}
"""


class Numbers:
    """The blocks of a room's set are already in their order."""

    @staticmethod
    def to_porymap(block):
        return GENERAL + block


BLOCKS = Numbers()


def write_tilesets(project, data, folder):
    """Writes the set of tiles of each kind of room, and gives the rooms the
    numbers that their blocks have in it."""
    for name in data["sets"]:
        rows = [row for row in data["rooms"] if row["tileset"] == name]
        uses = Counter(block for row in rows for block in [cell[0] for cell in row["cells"]] + row["border"])
        drawn, numbers = fewer_blocks(tileset.tiles_of((folder / f"room-{name}.rgba").read_bytes()), uses, MOST)
        cells = Counter(numbers[block] for block in uses.elements())
        drawn = fewer_tiles(drawn, cells, tileset.MOST_TILES - 1)
        target = FOLDER + name.lower()
        tiles, palettes = tileset.write(project / target, drawn, [0] * len(drawn))
        tileset.declare(project, name, target)
        for row in rows:
            row["cells"] = [[numbers[block], *rest] for block, *rest in row["cells"]]
            row["border"] = [numbers[block] for block in row["border"]]
        print(f"{name}: {len(drawn)} blocks, {tiles} tiles, {palettes} palettes")


class Room(Painting):
    """An inside as Porymap saved it."""

    def __init__(self, project, row, block_set, sizes):
        super().__init__(project, row, block_set, sizes)
        if (self.width, self.height) != (row["width"], row["height"]):
            if row["isWhole"]:
                self.notes.append("its floor is drawn whole: it keeps its size")
        elif [block for block, _, _ in self.words] != [block_set.to_porymap(cell[0]) for cell in row["cells"]]:
            self.notes.append("its walls and floor are not brought back: only its size and what stands in it")

    def furniture(self):
        """{ name, x, y } of its upper left corner, as the mod has them: those
        that were there in their order, with what is painted on the floor, and
        then the new ones."""
        left, new = {}, []
        for name, event in self.standing():
            if not self.belongs(name):
                continue
            placed, own = (name, *corner_of(self.sizes[name], event)), event.get("local_id")
            if not own or own in left:  # a copy keeps the name of what it was copied from
                new.append(placed)
            else:
                left[own] = placed
        out = [tuple(old) if isinstance(old, list) else self.piece(left.pop(f"thing{old}", None))
               for old in self.row["order"]]
        return [row for row in out if row] + [self.piece(row) for row in [*left.values(), *new]]

    def piece(self, row):
        return row and (self.sizes[row[0]]["piece"], row[1], row[2])

    def is_same(self, _):
        size = (self.width, self.height) == (self.row["width"], self.row["height"])
        return size and not self.moved()

    def lua(self, title):
        """The lowest row is the end of the mat, and not of the room."""
        size = "" if self.row["isWhole"] else f"\n  width = {self.width}, height = {self.height - 1},"
        things = "\n".join(f'    {{ "{name}", {x}, {y} }},' for name, x, y in self.furniture())
        return FILE.format(title=title, size=size, things=things)


def corner_of(thing, event):
    x, foot = corner(thing, event["x"], event["y"])
    return x, foot - thing["deep"] + 1
