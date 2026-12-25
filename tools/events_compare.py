"""Compares what tests/drivers/events.lua wrote in the two games
(tools/events.sh).

usage: events_compare.py <folder with region/ and emerald/> [<folder>]

With a second folder, from a run that pressed the buttons at other moments,
only the events that differ in both are told: a difference in one of them is
which frame a button fell on.  Maps to run again are left in <folder>/again.
"""
import collections
import glob
import os
import re
import sys

FIELDS = ("state", "at", "why", "texts", "steps", "changed")

# Events that differ for a reason that is not the story: looked at one by
# one.  They are still counted, but do not fail the comparison.
# Scripts are named by where they are: first FireRed's, then LeafGreen's.
ANY_TRIO = "the first Pokemon can be of any region (src/StarterScripts.lua)"
KNOWN = {
    "FR_OAKS_LAB g3:0816923e": ANY_TRIO,
    "FR_OAKS_LAB g3:0816921a": ANY_TRIO,
    "FR_OAKS_LAB g3:08169bab": ANY_TRIO,
    "FR_OAKS_LAB g3:08169b87": ANY_TRIO,
    "FR_OAKS_LAB g3:08169d78": ANY_TRIO,
    "FR_OAKS_LAB g3:08169d54": ANY_TRIO,
    "FR_OAKS_LAB g3:08169dae": ANY_TRIO,
    "FR_OAKS_LAB g3:08169d8a": ANY_TRIO,
    "FR_PALLET_TOWN g3:081655ed": ANY_TRIO,
    "FR_PALLET_TOWN g3:081655c9": ANY_TRIO,
    "FR_PALLET_TOWN g3:081655f9": ANY_TRIO,
    "FR_PALLET_TOWN g3:081655d5": ANY_TRIO,
    "FR_SEVEN_ISLAND_HOUSE_ROOM2 MAP": "its scene starts a moment later, and is compared by itself",
    "FR_THREE_ISLAND_BERRY_FOREST g3:08163c83": "Emerald needs no Berry Pouch",
    "FR_THREE_ISLAND_BERRY_FOREST g3:08163c5f": "Emerald needs no Berry Pouch",
    "FR_UNION_ROOM g3:0816050c": "no link play",
    "FR_UNION_ROOM g3:081604e8": "no link play",
}
# How the names of the boat's scripts begin (src/VoyageScenes.lua).
OWN = "sea:"
# What the engine's FireRed says where it has no words, as the trainers of the
# Trainer Tower do; with this mod they speak.
MISSING = "(missing text)"
# What the engine says in place of a link when a mod like this one is on.
NO_LINK = "Mods that change link play are on"


def load(folder):
    events = {}
    for path in glob.glob(os.path.join(folder, "*.txt")):
        with open(path, encoding="utf-8", errors="replace") as lines:
            for line in lines:
                row = line.rstrip("\n").split("\t")
                events[tuple(row[:4])] = dict(zip(FIELDS, row[4:]))
    return events


def same_words(text):
    """The rival's name is each game's own until he is given one."""
    return re.sub(r"\s+", "", re.sub("BLUE|TERRY|BRENDAN", "RIVAL", text)).lower()


def same_text(region, emerald):
    return region.strip() == MISSING or same_words(region) == same_words(emerald)


def first_difference(one, two, separator, same=lambda x, y: x == y):
    left, right = one.split(separator), two.split(separator)
    for x, y in zip(left, right):
        if not same(x, y):
            return f"{x[:110]}  |  {y[:110]}"
    if len(left) == len(right):
        return None
    longer, at = (left, "first") if len(left) > len(right) else (right, "second")
    return f"only in the {at}: {longer[min(len(left), len(right))][:110]}"


def differences(region, emerald):
    out = []
    for field in ("state", "at"):
        if region[field] != emerald[field]:
            out.append(f"{field}: {region[field]}  |  {emerald[field]} {emerald['why'][:200]}")
    texts = first_difference(region["texts"], emerald["texts"], " | ", same_text)
    if texts:
        out.append("text: " + texts)
    steps = first_difference(region["steps"], emerald["steps"], " ")
    if steps:
        out.append("steps: " + steps)
    if region["changed"] != emerald["changed"]:
        one, two = set(region["changed"].split(", ")), set(emerald["changed"].split(", "))
        out.append(f"changed: {sorted(one - two)[:6]}  |  {sorted(two - one)[:6]}")
    return out


def compare(folder):
    """Both games' events, and how each one that differs does."""
    region, emerald = load(os.path.join(folder, "region")), load(os.path.join(folder, "emerald"))
    found = {}
    for key in region.keys() ^ emerald.keys():
        found[key] = ["only in " + ("the region's game" if key in region else "Emerald")]
    for key in region.keys() & emerald.keys():
        lines = differences(region[key], emerald[key])
        if lines:
            found[key] = lines
    return region, emerald, found


def reason(key, emerald):
    if NO_LINK in emerald.get(key, {"texts": ""})["texts"]:
        return "no link play"
    if key[2].startswith(OWN):
        return "the boat, which no game has"
    return KNOWN.get(key[0] + " " + key[2])


def main():
    region, emerald, found = compare(sys.argv[1])
    if len(sys.argv) > 2:
        _, _, second = compare(sys.argv[2])
        found = {key: lines for key, lines in found.items() if key in second or reason(key, emerald)}
    left = [key for key in found if not reason(key, emerald)]
    for key in sorted(found):
        why = reason(key, emerald)
        print("known" if why else "DIFFERS", *key, *([f"({why})"] if why else []))
        for line in found[key]:
            print("    " + line)
    with open(os.path.join(sys.argv[1], "again"), "w", encoding="utf-8") as again:
        again.write(" ".join(sorted({key[0] for key in left})))
    states = [dict(collections.Counter(event["state"] for event in game.values())) for game in (region, emerald)]
    print(f"{len(region)} events, {len(found)} differ, {len(left)} of them unknown;"
          f" ended as {states[0]} and {states[1]}")
    return 1 if left or not region else 0


if __name__ == "__main__":
    sys.exit(main())
