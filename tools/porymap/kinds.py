"""What is done on each cell of a painted map: { coll, elev, behavior }, as
adv_across_the_sea/src/MapGrid.lua counts it."""
import json
import struct
from collections import Counter, defaultdict

from blocks import GENERAL, LAND, SOLID, unpack

WALK, TALL, SURF = 0x00, 0x18, 0x29
GRASS, DOOR = 0x02, 0x69
WATERS = range(0x10, 0x16)
LEDGES = {0x38: 0xA0, 0x39: 0xA1, 0x3A: 0xA2, 0x3B: 0xA3}
NATIVE_BEHAVIOR = 0x1FF  # include/global.fieldmap.h, pokefirered


def is_ledge(kind):
    return kind[0] in LEDGES.values()


def of_behavior(blocked, elevation, behavior):
    """A block of FireRed's own, by what it does there."""
    if behavior in LEDGES:
        return LEDGES[behavior], 0, behavior
    if blocked:
        return SOLID, elevation, behavior if behavior in WATERS else 0
    if behavior in WATERS:
        return SURF, 1, behavior
    if behavior == GRASS:
        return TALL, elevation, behavior
    return WALK, elevation, 0


def most(counts):
    return counts.most_common(1)[0][0]


class Kinds:
    """What each block usually does: on Johto's maps first, and otherwise on
    FireRed's."""

    def __init__(self, project, rows):
        seen = defaultdict(Counter)
        for row in rows:
            for block, coll, elevation, behavior in row["cells"]:
                seen[block][coll, elevation, behavior] += 1
        self.usual = {block: most(counts) for block, counts in seen.items()}
        attributes = (project / "data/tilesets/primary/general/metatile_attributes.bin").read_bytes()
        self.behaviors = [a & NATIVE_BEHAVIOR for a in struct.unpack(f"<{len(attributes) // 4}I", attributes)]
        self.kanto = self.of_kanto(project)

    def of_kanto(self, project):
        seen = defaultdict(Counter)
        for layout in json.loads((project / "data/layouts/layouts.json").read_text())["layouts"]:
            if layout.get("primary_tileset") != "gTileset_General" or \
                    layout["secondary_tileset"].startswith("gTileset_Johto"):
                continue
            for block, collision, elevation in unpack((project / layout["blockdata_filepath"]).read_bytes()):
                seen[block][collision, elevation] += 1
        return {block: most(counts) for block, counts in seen.items() if block < GENERAL}

    def default(self, block):
        """`block` is the mod's number."""
        if block in self.usual:
            return self.usual[block]
        collision, elevation = self.kanto.get(block, (0, LAND))
        behavior = self.behaviors[block] if block < len(self.behaviors) else 0
        return of_behavior(collision, elevation or LAND, behavior)

    def is_door(self, block):
        return block < len(self.behaviors) and self.behaviors[block] == DOOR

    def painted(self, block, collision, before):
        """Of a cell as Porymap saved it.  `before` is that cell when the map
        was written, { block, coll, elev, behavior }, or None where there was
        none.  The collision of Porymap counts where it was painted: a tree put
        where grass was is in the way by itself."""
        if before and before[0] == block and int(before[1] == SOLID) == int(collision > 0):
            return tuple(before[1:])
        usual = self.default(block)
        touched = before is None or int(before[1] == SOLID) != int(collision > 0)
        if not touched or is_ledge(usual):
            return usual
        if collision:
            return SOLID, usual[1], usual[2]
        return usual if usual[0] != SOLID or before is None else (WALK, LAND, 0)
