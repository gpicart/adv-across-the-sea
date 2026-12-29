"""The ground of Johto's maps in Porymap's folder: one set of tiles for what is
outside and one for the caves, since the blocks of all do not fit in one."""
from collections import Counter, defaultdict

import tileset
from blocks import GENERAL, BlockSet, read_notes, write_notes
from joined import with_tiles_of

OUTSIDE, CAVES = "", "Caves"
NAMES = (OUTSIDE, CAVES)
UNDERGROUND = 4  # a map's `mapType`
FOLDER = "data/tilesets/secondary/johto"
NOTES, PICTURES = "blocks", "johto/blocks"


def path_of(start, name, extension=""):
    return start + ("_" + name.lower() if name else "") + extension


def choose(project, rows):
    """Writes in each map which set it has.  One that is in the folder already
    keeps its own: it may be painted."""
    for row in rows:
        old = read_notes(project, row["id"] + ".json")
        row["ground"] = old.get("ground", OUTSIDE) if old else CAVES if row["mapType"] == UNDERGROUND else OUTSIDE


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
    return sorted({block for row in rows for block in [cell[0] for cell in row["cells"]] + row["border"]
                   if block >= GENERAL})


def drawn_blocks(sheet, order, live):
    """The tiles of each block.  One that no map uses any more keeps its number,
    since a painted map may have it, but not tiles of its own: there is room
    for few."""
    blocks = tileset.tiles_of(sheet)
    seen = [block for block, number in zip(blocks, order) if number in live]
    return [block if number in live else with_tiles_of(seen, block) for block, number in zip(blocks, order)]


def write_set(project, name, rows, pixels, block_set):
    """`pixels`: the two layers of each block, by the mod's number."""
    size, does, old = tileset.BLOCK_BYTES * 2, behaviors_of(rows), project / path_of(PICTURES, name, ".rgba")
    pixels, kept = dict(pixels), old.read_bytes() if old.exists() else b""
    for i in range(len(kept) // size):  # one that no map uses any more keeps its place
        pixels.setdefault(block_set.order[i], kept[i * size:(i + 1) * size])
    live = used(rows)
    block_set.add(live)
    sheet = b"".join(pixels[block] for block in block_set.order)
    folder = path_of(FOLDER, name)
    tiles, palettes = tileset.write(project / folder, drawn_blocks(sheet, block_set.order, live),
                                    [does.get(b, 0) for b in block_set.order])
    write_notes(project, path_of(NOTES, name, ".json"), block_set.order)
    old.write_bytes(sheet)
    tileset.declare(project, name, folder)
    print(f"{name or 'Outside'}: {len(block_set.order)} blocks, {tiles} tiles, {palettes} palettes")


def write(project, data, folder):
    """Writes the sets; gives the numbers of their blocks."""
    choose(project, data["maps"])
    size, drawn, sets = tileset.BLOCK_BYTES * 2, (folder / "blocks.rgba").read_bytes(), block_sets(project)
    pixels = {block: drawn[i * size:(i + 1) * size] for i, block in enumerate(data["blocks"])}
    for name in NAMES:
        write_set(project, name, [row for row in data["maps"] if row["ground"] == name], pixels, sets[name])
    return sets
