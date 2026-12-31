"""Makes a room drawn with more tiles or blocks than a set of Porymap's can
hold fit in it: those that look the most alike become one.  An inside's walls
and floor are only there to be seen, so nothing goes back into the mod.

And lets the blocks outside that no map uses any more take no room, and those
that are used do with fewer tiles where they need too many."""
from collections import Counter

import numpy as np

from tileset import FLIPS, flipped

SEE_THROUGH = (-200, -200, -200)  # far from every colour


def looks(tiles):
    """The pixels of some tiles in a row of numbers."""
    return [value for tile in tiles for color in tile for value in (color or SEE_THROUGH)]


def distances(rows):
    rows = np.array(rows, np.float32)
    squares = (rows ** 2).sum(1)
    return squares[:, None] + squares[None] - 2 * rows @ rows.T


def alike(rows, uses, most):
    """For each of the rows, the one that stands for it, so that `most` are
    left.  Those that are used little go first, each into one near to it."""
    away, uses, into = distances(rows), np.array(uses, float), list(range(len(rows)))
    costs = away * np.minimum(uses[:, None], uses[None])
    np.fill_diagonal(costs, np.inf)
    for _ in range(len(rows) - most):
        kept, gone = divmod(int(costs.argmin()), len(rows))
        if uses[kept] < uses[gone]:
            kept, gone = gone, kept
        into[gone], uses[kept], uses[gone] = kept, uses[kept] + uses[gone], 0
        again = np.where(uses > 0, away[kept] * np.minimum(uses, uses[kept]), np.inf)
        again[kept] = np.inf
        costs[gone, :] = costs[:, gone] = np.inf
        costs[kept, :] = costs[:, kept] = again
    return [last(into, i) for i in range(len(rows))]


def last(into, at):
    while into[at] != at:
        at = into[at]
    return at


def fewer_blocks(drawn, uses, most):
    """The blocks that are left, and the number of the one that stands for
    each.  `uses` says how many cells have each block."""
    if len(drawn) <= most:
        return drawn, list(range(len(drawn)))
    into = alike([looks(block) for block in drawn], [uses[i] for i in range(len(drawn))], most)
    left = sorted(set(into))
    return [drawn[i] for i in left], [left.index(i) for i in into]


def fewer_tiles(drawn, uses, most):
    """The blocks, drawn with `most` tiles and the empty one."""
    count = Counter()
    for i, block in enumerate(drawn):
        for tile in block:
            count[tile] += uses[i]
    tiles = [tile for tile in count if any(tile)]
    if len(tiles) <= most:
        return drawn
    into = alike([looks([tile]) for tile in tiles], [count[tile] for tile in tiles], most)
    stands = {tile: tiles[i] for tile, i in zip(tiles, into)}
    return [[stands.get(tile, tile) for tile in block] for block in drawn]


def upright(tile):
    """The way to turn a tile that is the same for all its turns, and the tile
    turned so."""
    return min(((way, flipped(tile, *way)) for way in FLIPS), key=lambda turned: [c or (-1, -1, -1) for c in turned[1]])


def fewer_turned_tiles(drawn, uses, most):
    """As fewer_tiles, where a tile and its turns count as one."""
    turned = {tile: upright(tile) for block in drawn for tile in block}
    plain = fewer_tiles([[turned[tile][1] for tile in block] for block in drawn], uses, most)
    return [[flipped(new, *turned[old][0]) for old, new in zip(block, news)] for block, news in zip(drawn, plain)]


def with_tiles_of(live, block):
    """A block drawn with the tiles of others, turned or not: for each of its
    own, the one that looks the most like it."""
    own = [tile for tile in block if any(tile)]
    if not own:
        return block
    there = list({flipped(tile, *way) for other in live for tile in other if any(tile) for way in FLIPS})
    rows = np.array([looks([tile]) for tile in there], np.float32)
    near = {tile: there[int(((rows - looks([tile])) ** 2).sum(1).argmin())] for tile in own}
    return [near.get(tile, tile) for tile in block]
