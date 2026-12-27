"""Johto's own set of tiles for Porymap: the blocks its maps use that are not in
every set of FireRed's towns, as a secondary tileset of pokefirered."""
import struct

from PIL import Image

FIRST_TILE = 640
MOST_TILES = 384
FIRST_PALETTE, PALETTES, COLORS = 7, 6, 15
TILE = 8
BLOCK_BYTES = 16 * 16 * 4
ACROSS = 16
HEADER = """
const struct Tileset gTileset_Johto{name} =
{{
    .isCompressed = TRUE,
    .isSecondary = TRUE,
    .tiles = gTilesetTiles_Johto{name},
    .palettes = gTilesetPalettes_Johto{name},
    .metatiles = gMetatiles_Johto{name},
    .metatileAttributes = gMetatileAttributes_Johto{name},
    .callback = NULL,
}};
"""
FLIPS = ((0, 0), (1, 0), (0, 1), (1, 1))
SPLIT = 2  # how a block's two layers are drawn (include/global.fieldmap.h)
LAYER_SHIFT = 29


def tile_of(layer, column, row):
    """The 64 colours of an eighth of a block, None where it is see-through."""
    out = []
    for y in range(row * TILE, (row + 1) * TILE):
        for x in range(column * TILE, (column + 1) * TILE):
            r, g, b, a = layer[(y * 16 + x) * 4:(y * 16 + x) * 4 + 4]
            out.append((r, g, b) if a else None)
    return tuple(out)


def tiles_of(blocks):
    """Eight tiles for each block, which is two layers of 16x16 pixels: four
    under the people and four over them."""
    out = []
    for at in range(0, len(blocks), BLOCK_BYTES * 2):
        layers = blocks[at:at + BLOCK_BYTES], blocks[at + BLOCK_BYTES:at + BLOCK_BYTES * 2]
        out.append([tile_of(layer, c, r) for layer in layers for r in (0, 1) for c in (0, 1)])
    return out


def pack(color_sets, shared):
    """Palettes that hold every set of colours, those of the first set of tiles
    (`shared`) and up to six more: the largest sets first, each where it adds
    the fewest colours."""
    left = [s for s in color_sets if not any(s <= p for p in shared)]
    palettes = []
    for colors in sorted(left, key=lambda s: (-len(s), sorted(s))):
        fits = [p for p in palettes if len(p | colors) <= COLORS]
        if fits:
            best = min(fits, key=lambda p: len(colors - p))
            best |= colors
        else:
            palettes.append(set(colors))
    return palettes


def distance(one, other):
    return sum((a - b) ** 2 for a, b in zip(one, other))


def nearest(color, palette):
    return min(palette, key=lambda other: distance(color, other))


def cost(palette, others):
    """How far its colours would move, each to the nearest of another one."""
    return min(sum(distance(c, nearest(c, other)) for c in palette) for other in others)


def fewer(palettes, shared):
    """Leaves out the palettes that others stand in for best, down to six."""
    palettes = list(palettes)
    while len(palettes) > PALETTES:
        others = {id(p): [q for q in palettes if q is not p] + shared for p in palettes}
        palettes.remove(min(palettes, key=lambda p: cost(p, others[id(p)])))
    return palettes


def flipped(tile, across, down):
    rows = [tile[i:i + TILE] for i in range(0, TILE * TILE, TILE)]
    rows = rows[::-1] if down else rows
    return tuple(c for row in rows for c in (row[::-1] if across else row))


class Tiles:
    """The tiles by number, each kept once whichever way it is turned."""

    def __init__(self, palettes):
        """`palettes`: their colours by their number."""
        self.palettes, self.kept, self.numbers = palettes, [], {}
        self.entry(tuple([None] * 64))  # the first is empty

    def entry(self, tile):
        colors = {c for c in tile if c}
        number = min(self.palettes, key=lambda n: sum(distance(c, nearest(c, self.palettes[n])) for c in colors))
        palette = self.palettes[number]
        places = {c: palette.index(nearest(c, palette)) + 1 for c in colors}
        indices = tuple(places[c] if c else 0 for c in tile)
        for across, down in FLIPS:
            found = self.numbers.get(flipped(indices, across, down))
            if found is not None:
                return self.word(found, across, down, number)
        self.numbers[indices] = len(self.kept)
        self.kept.append(indices)
        return self.word(len(self.kept) - 1, 0, 0, number)

    @staticmethod
    def word(tile, across, down, palette):
        return FIRST_TILE + tile | across << 10 | down << 11 | palette << 12

    def image(self):
        if len(self.kept) > MOST_TILES:
            raise SystemExit(f"Johto's blocks need {len(self.kept)} tiles, and there is room for {MOST_TILES}")
        rows = -(-len(self.kept) // ACROSS)
        sheet = Image.new("P", (ACROSS * TILE, rows * TILE))
        sheet.putpalette([i // 3 * 17 for i in range(48)])
        for i, tile in enumerate(self.kept):
            piece = Image.new("P", (TILE, TILE))
            piece.putdata(tile)
            sheet.paste(piece, (i % ACROSS * TILE, i // ACROSS * TILE))
        return sheet


def jasc(colors):
    rows = [(0, 0, 0), *colors][:16]
    rows += [(0, 0, 0)] * (16 - len(rows))
    return "JASC-PAL\r\n0100\r\n16\r\n" + "".join(f"{r} {g} {b}\r\n" for r, g, b in rows)


def read_jasc(path):
    """The fifteen colours that are seen, as adv_across_the_sea/src/Picture.lua
    gives them: a Game Boy Advance keeps 32 tones of each."""
    values = [round((int(v) >> 3) * 255 / 31) for v in path.read_text().split()[3:]]
    return [tuple(values[i:i + 3]) for i in range(3, 48, 3)]


def write(folder, drawn, behaviors):
    """`drawn`: the tiles of each block (tiles_of); `behaviors`: what each
    does."""
    general = folder.parent.parent / "primary/general/palettes"
    shared = [read_jasc(general / f"{i:02}.pal") for i in range(FIRST_PALETTE)]
    sets = {frozenset(c for c in tile if c) for block in drawn for tile in block}
    needed = pack(sets, [set(p) for p in shared])
    own = [sorted(p) for p in fewer(needed, shared)]
    tiles = Tiles(dict(enumerate(shared + own)))
    words = [[tiles.entry(tile) for tile in block] for block in drawn]
    (folder / "palettes").mkdir(parents=True, exist_ok=True)
    for i in range(16):
        text = jasc(tiles.palettes.get(i, []))
        (folder / "palettes" / f"{i:02}.pal").write_bytes(text.encode())
    tiles.image().save(folder / "tiles.png", bits=4)
    (folder / "metatiles.bin").write_bytes(b"".join(struct.pack("<8H", *row) for row in words))
    attributes = (behavior | SPLIT << LAYER_SHIFT for behavior in behaviors)
    (folder / "metatile_attributes.bin").write_bytes(b"".join(struct.pack("<I", a) for a in attributes))
    return len(tiles.kept), len(needed)


def declare(project, name, folder):
    """Tells pokefirered's sources about gTileset_Johto<name>, once."""
    sources, own = project / "src/data/tilesets", "Johto" + name
    if f"gTileset_{own} " in (sources / "headers.h").read_text():
        return
    palettes = "".join(f'\tINCBIN_U16("{folder}/palettes/{i:02}.gbapal"),\n' for i in range(16))
    added = {
        "headers.h": HEADER.format(name=name),
        "graphics.h": f'\nconst u32 gTilesetTiles_{own}[] = INCBIN_U32("{folder}/tiles.4bpp.lz");\n\n'
                      f"const u16 gTilesetPalettes_{own}[][16] =\n{{\n{palettes}}};\n",
        "metatiles.h": f'const u16 gMetatiles_{own}[] = INCBIN_U16("{folder}/metatiles.bin");\n'
                       f'const u32 gMetatileAttributes_{own}[] = INCBIN_U32("{folder}/metatile_attributes.bin");\n',
    }
    for file_name, text in added.items():
        with open(sources / file_name, "a", encoding="utf-8") as file:
            file.write(text)
