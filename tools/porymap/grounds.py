"""The ground of Johto's maps in Porymap's folder: one set of tiles for what is
outside, one for the caves and one for the sea with currents, since the blocks
of all do not fit in one."""
from collections import Counter, defaultdict

import tileset
from blocks import GENERAL, BlockSet, read_notes, write_notes
from joined import fewer_turned_tiles, with_tiles_of

OUTSIDE, CAVES, SEA = "", "Caves", "Sea"
NAMES = (OUTSIDE, CAVES, SEA)
UNDERGROUND = 4  # a map's `mapType`
CURRENTS = range(0x110000, 0x120000)  # HostTiles.RAPID, adv_across_the_sea/src/HostTiles.lua
FOLDER = "data/tilesets/secondary/johto"
NOTES, PICTURES = "blocks", "johto/blocks"


def path_of(start, name, extension=""):
    return start + ("_" + name.lower() if name else "") + extension


def fitting(row):
    if any(cell[0] in CURRENTS for cell in row["cells"]):
        return SEA
    return CAVES if row["mapType"] == UNDERGROUND else OUTSIDE


def choose(project, rows, wanted):
    """Writes in each map which set it has.  One that is in the folder already
    keeps its own: it may be painted.  But one with currents goes to theirs as
    soon as it is written again, since the outside's has no room for them."""
    for row in rows:
        old, best = read_notes(project, row["id"] + ".json"), fitting(row)
        isNew = not old or best == SEA and (not wanted or row["id"] in wanted)
        row["ground"] = best if isNew else old.get("ground", OUTSIDE)


def block_sets(project):
    """The numbers of the blocks, by the name of their set."""
    return {name: BlockSet(read_notes(project, path_of(NOTES, name, ".json")) or []) for name in NAMES}


def behaviors_of(rows):
    """What each block does on Johto's maps: what it does most."""
    seen = defaultdict(Counter)
    for row in rows:
        for block, _, _, behavior in row["cells"]:
            seen[block][behavior] += 1
    return {block: counts.most_common(1)[0][0] for block, counts in seen.items()}


def used(rows):
    """How many cells have each block of Johto's own."""
    return Counter(block for row in rows for block in [cell[0] for cell in row["cells"]] + row["border"]
                   if block >= GENERAL)


def drawn_blocks(sheet, order, uses):
    """The tiles of each block, those that look alike joined if there are too
    many.  One that no map uses any more keeps its number, since a painted map
    may have it, but not tiles of its own: there is room for few."""
    blocks = dict(zip(order, tileset.tiles_of(sheet)))
    live = [number for number in order if number in uses]
    seen = dict(zip(live, fewer_turned_tiles([blocks[number] for number in live], [uses[number] for number in live],
                                             tileset.MOST_TILES - 1)))
    return [seen.get(number) or with_tiles_of(list(seen.values()), blocks[number]) for number in order]


def write_set(project, name, rows, pixels, block_set):
    """`pixels`: the two layers of each block, by the mod's number."""
    size, does, old = tileset.BLOCK_BYTES * 2, behaviors_of(rows), project / path_of(PICTURES, name, ".rgba")
    pixels, kept = dict(pixels), old.read_bytes() if old.exists() else b""
    for i in range(len(kept) // size):  # one that no map uses any more keeps its place
        pixels.setdefault(block_set.order[i], kept[i * size:(i + 1) * size])
    live = used(rows)
    block_set.add(sorted(live))
    sheet = b"".join(pixels[block] for block in block_set.order)
    folder = path_of(FOLDER, name)
    tiles, palettes = tileset.write(project / folder, drawn_blocks(sheet, block_set.order, live),
                                    [does.get(b, 0) for b in block_set.order])
    write_notes(project, path_of(NOTES, name, ".json"), block_set.order)
    old.write_bytes(sheet)
    tileset.declare(project, name, folder)
    print(f"{name or 'Outside'}: {len(block_set.order)} blocks, {tiles} tiles, {palettes} palettes")


def write(project, data, folder, wanted):
    """Writes the sets; gives the numbers of their blocks.  `wanted`: the maps
    that will be written, none for all."""
    choose(project, data["maps"], wanted)
    size, drawn, sets = tileset.BLOCK_BYTES * 2, (folder / "blocks.rgba").read_bytes(), block_sets(project)
    pixels = {block: drawn[i * size:(i + 1) * size] for i, block in enumerate(data["blocks"])}
    for name in NAMES:
        rows = [row for row in data["maps"] if row["ground"] == name]
        if rows:
            write_set(project, name, rows, pixels, sets[name])
    return sets
