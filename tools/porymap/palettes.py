"""The six palettes of a set of tiles, for drawings that would need more."""
from collections import Counter
from itertools import combinations

PALETTES, COLORS = 6, 15
ROUNDS = 12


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


def reduced(uses):
    """The colours of some tiles in one palette: those that are seen the least
    go into one near to them."""
    uses = dict(uses)
    while len(uses) > COLORS:
        pairs = ((min(uses[a], uses[b]) * distance(a, b), a, b) for a, b in combinations(sorted(uses), 2))
        _, a, b = min(pairs)
        kept, gone = (a, b) if uses[a] >= uses[b] else (b, a)
        uses[kept] += uses.pop(gone)
    return sorted(uses)


def shared_out(tiles, palettes):
    """The palette that each tile is drawn with, and how far the colours of all
    of them move.  A tile (`uses`) is how many pixels have each colour."""
    away = {c: [distance(c, nearest(c, palette)) for palette in palettes] for c in set().union(*tiles)}
    out, moved = [], 0
    for uses in tiles:
        errors = [sum(errors) for errors in zip(*([n * far for far in away[c]] for c, n in uses.items()))]
        out.append(errors.index(min(errors)))
        moved += min(errors)
    return out, moved


def settled(needed, shared, tiles):
    """Up to six palettes for the `tiles`.  When more would be needed, each
    tile takes the one that suits it best and each palette the colours of its
    tiles, again and again while that brings them nearer."""
    own = [sorted(p) for p in fewer(needed, shared)]
    if len(needed) <= PALETTES:
        return own
    chosen, best = shared_out(tiles, shared + own)
    for _ in range(ROUNDS):
        groups = [Counter() for _ in own]
        for uses, number in zip(tiles, chosen):
            if number >= len(shared):
                groups[number - len(shared)].update(uses)
        tried = [reduced(group) if group else old for group, old in zip(groups, own)]
        chosen, moved = shared_out(tiles, shared + tried)
        if moved >= best:
            break
        own, best = tried, moved
    return own
