"""What Porymap's folder and the mod's maps have in common: the numbers of the
blocks, and what is kept in the folder's johto/ about how it was made."""
import json
import struct

GENERAL = 0x280  # blocks before it are the same in every set of FireRed's towns
MOST = 0x400 - GENERAL
SOLID, LAND = 7, 3  # adv_across_the_sea/src/MapGrid.lua
BLOCK, COLLISION, ELEVATION = 0x3FF, 0xC00, 0xF000
PREFIX = "OBJ_EVENT_GFX_JOHTO_"
NOTES = "johto"


def word(block, collision, elevation):
    return block | collision << 10 | elevation << 12


def unpack(blob):
    """(block, collision, elevation) of each cell of a map.bin."""
    words = struct.unpack(f"<{len(blob) // 2}H", blob)
    return [(w & BLOCK, (w & COLLISION) >> 10, (w & ELEVATION) >> 12) for w in words]


class BlockSet:
    """Johto's set: the mod's number of each of its blocks, in their order,
    which never changes once a map has been painted with them."""

    def __init__(self, order):
        self.order = order
        self.places = {block: GENERAL + i for i, block in enumerate(order)}

    def add(self, blocks):
        for block in blocks:
            if block not in self.places:
                self.places[block] = GENERAL + len(self.order)
                self.order.append(block)
        if len(self.order) > MOST:
            raise SystemExit(f"Johto uses {len(self.order)} blocks of its own, and there is room for {MOST}")

    def to_porymap(self, block):
        return block if block < GENERAL else self.places[block]

    def to_mod(self, block):
        """None for a place of the set with nothing in it."""
        if block < GENERAL:
            return block
        at = block - GENERAL
        return self.order[at] if at < len(self.order) else None


def anchor(thing, left, foot):
    """Where Porymap's marker of a thing goes: it draws a picture around its
    middle cell, up from the lowest one, which may be `below` the thing
    (raised.lua)."""
    return left + (thing["width"] - 1 + (thing["width"] + 1) % 2) // 2, foot + thing.get("below", 0)


def corner(thing, x, y):
    """And back: the lower left cell of the thing."""
    return x - (thing["width"] - 1 + (thing["width"] + 1) % 2) // 2, y - thing.get("below", 0)


def constant(name):
    """playersHome -> OBJ_EVENT_GFX_JOHTO_PLAYERS_HOME"""
    return PREFIX + "".join("_" + c if c.isupper() else c for c in name).upper()


def read_notes(project, name):
    path = project / NOTES / name
    return json.loads(path.read_text()) if path.exists() else None


def write_notes(project, name, value):
    (project / NOTES).mkdir(exist_ok=True)
    (project / NOTES / name).write_text(json.dumps(value, separators=(",", ":")))
