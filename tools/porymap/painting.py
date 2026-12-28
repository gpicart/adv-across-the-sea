"""A map of Johto as Porymap saved it, against what it was when
tools/porymap/build.py wrote it."""
import json

import moves
from blocks import constant, corner, rows_of, unpack
from maps import tileset_of


class Painting:
    """A map as Porymap saved it."""

    def __init__(self, project, row, block_set, sizes):
        layouts = json.loads((project / "data/layouts/layouts.json").read_text())["layouts"]
        self.layout = next(l for l in layouts if l.get("id") == "LAYOUT_" + row["id"])
        self.row, self.block_set, self.sizes = row, block_set, sizes
        self.width, self.height = self.layout["width"], self.layout["height"]
        self.saved = json.loads((project / "data/maps" / row["id"] / "map.json").read_text())
        upper = {constant(name) for thing in sizes.values() for name in rows_of(thing)[1:]}
        objects = self.saved.get("object_events") or []  # the lowest row of a street says where it is
        self.saved["object_events"] = [event for event in objects if event["graphics_id"] not in upper]
        self.words = unpack((project / self.layout["blockdata_filepath"]).read_bytes())
        self.border = [block for block, _, _ in unpack((project / self.layout["border_filepath"]).read_bytes())]
        self.notes = []
        for part, wanted in (("primary", "gTileset_General"), ("secondary", tileset_of(row))):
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
        """{ name, left, foot } of each that can stand here."""
        return [(name, *corner(self.sizes[name], event["x"], event["y"])) for name, event in self.standing()
                if self.belongs(name)]

    def standing(self):
        """The things of the mod among the map's objects, by their name."""
        names = {constant(name): name for name in self.sizes}
        return [(names[e["graphics_id"]], e) for e in self.saved.get("object_events") or [] if e["graphics_id"] in names]

    def belongs(self, name):
        """Buildings stand outside, and furniture in a room."""
        return self.sizes[name].get("room", False) == ("tileset" in self.row)

    def strangers(self):
        return [f"{name} at {event['x']},{event['y']} cannot stand here and was left out"
                for name, event in self.standing() if not self.belongs(name)]

    def moved(self):
        out = self.notes + self.strangers() + moves.all_of(self.row, self.sizes, self.saved)
        if self.border != [self.block_set.to_porymap(block) for block in self.row["border"]]:
            out.append("what is seen past its edges was changed: it is the letter `border` of the map's file")
        if (self.width, self.height) != (self.row["width"], self.row["height"]):
            out.append(f"it was {self.row['width']}x{self.row['height']} and is {self.width}x{self.height}: "
                       "look at its connections")
        return out

    def is_same(self, cells):
        same = [tuple(cell) for cell in self.row["cells"]] == cells and not self.moved()
        return same and self.things() == [tuple(thing) for thing in self.row["things"]]
