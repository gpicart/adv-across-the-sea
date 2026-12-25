"""Compares what tests/drivers/maps.lua wrote in the two games (tools/maps.sh).

usage: maps_compare.py <folder with region/ and emerald/>
"""
import os
import sys

from PIL import Image, ImageChops

# Maps whose picture differs for a reason that is not the map: looked at one
# by one.  They are still printed, but do not fail the comparison.
GRASS = "Emerald draws the grass higher over people's legs"
RAFT = "the hidden player's raft, each game's own"
KNOWN = {
    "FR_ROUTE_1": GRASS, "FR_ROUTE_6": GRASS, "FR_ROUTE_11": GRASS, "FR_ROUTE_24": GRASS,
    "FR_SAFARI_ZONE_EAST": GRASS, "FR_SEVEN_ISLAND_SEVAULT_CANYON": GRASS, "FR_SIX_ISLAND_PATTERN_BUSH": GRASS,
    "FR_PROTOTYPE_SEVII_ISLE_6": RAFT, "FR_PROTOTYPE_SEVII_ISLE_7": RAFT,
    "FR_POKEMON_LEAGUE_HALL_OF_FAME": "Emerald draws people's reflection on that floor",
    "FR_ROUTE_17": "the slope pulls the player down before the picture",
    "FR_THREE_ISLAND_BOND_BRIDGE": "she walks while the map loads",
}


def names(folder, extension):
    return {n[:-len(extension)] for n in os.listdir(folder) if n.endswith(extension)}


def first_difference(one, two):
    """The first line that differs, None when the two files are the same."""
    with open(one, encoding="utf-8") as a, open(two, encoding="utf-8") as b:
        left, right = a.read().splitlines(), b.read().splitlines()
    for x, y in zip(left, right):
        if x != y:
            return f"{x[:150]}  |  {y[:150]}"
    return None if len(left) == len(right) else f"{len(left)} lines  |  {len(right)} lines"


def picture_difference(one, two, side_by_side):
    """How many of a hundred pixels differ; writes both when any does."""
    a, b = Image.open(one).convert("RGB"), Image.open(two).convert("RGB")
    if a.size != b.size:
        return 100.0
    bands = ImageChops.difference(a, b).split()
    worst = ImageChops.lighter(ImageChops.lighter(bands[0], bands[1]), bands[2])
    same = worst.histogram()[0]
    if same == a.width * a.height:
        return 0.0
    both = Image.new("RGB", (a.width * 2, a.height))
    both.paste(a, (0, 0))
    both.paste(b, (a.width, 0))
    both.save(side_by_side)
    return 100 * (1 - same / (a.width * a.height))


def main():
    root = sys.argv[1]
    one, two, out = (os.path.join(root, n) for n in ("region", "emerald", "diff"))
    os.makedirs(out, exist_ok=True)
    here, there = names(one, ".txt"), names(two, ".txt")
    for name in sorted(here ^ there):
        print(f"only in {'region' if name in here else 'emerald'}: {name}")
    data = pictures = known = 0
    for name in sorted(here & there):
        why = first_difference(*(os.path.join(d, name + ".txt") for d in (one, two)))
        if why:
            data += 1
            print(f"data     {name}: {why}")
        share = picture_difference(*(os.path.join(d, name + ".png") for d in (one, two)),
                                   os.path.join(out, name + ".png"))
        if share and name in KNOWN and share < 1:
            known += 1
            print(f"known    {name}: {share:.2f}% of it, {KNOWN[name]}")
        elif share:
            pictures += 1
            print(f"picture  {name}: {share:.2f}% of it")
    print(f"{len(here & there)} maps compared: {data} with other data, {pictures} with another picture, "
          f"{known} known")
    sys.exit(1 if here ^ there or data or pictures or not here else 0)


main()
