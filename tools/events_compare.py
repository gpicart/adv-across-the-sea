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
SAFARI = "Emerald's own Safari flag, until PR 5"
# Scripts are named by where they are: first FireRed's, then LeafGreen's.
KNOWN = {
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d36d": SAFARI,
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d349": SAFARI,
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d379": SAFARI,
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d355": SAFARI,
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d385": SAFARI,
    "FR_FUCHSIA_CITY_SAFARI_ZONE_ENTRANCE g3:0816d361": SAFARI,
    "FR_INDIGO_PLATEAU_EXTERIOR g3:08167264": "no credits until PR 5",
    "FR_INDIGO_PLATEAU_EXTERIOR g3:08167240": "no credits until PR 5",
    "FR_SEVEN_ISLAND_HOUSE_ROOM2 MAP": "FireRed alone shows a missing text",
    "FR_THREE_ISLAND_BERRY_FOREST g3:08163c83": "Emerald needs no Berry Pouch",
    "FR_THREE_ISLAND_BERRY_FOREST g3:08163c5f": "Emerald needs no Berry Pouch",
    "FR_TRAINER_TOWER_1F MAP": "the engine enters it twice in Emerald, until PR 5",
    "FR_UNION_ROOM g3:0816050c": "no link play",
    "FR_UNION_ROOM g3:081604e8": "no link play",
}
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
    return re.sub(r"\s+", "", text.replace("BLUE", "RIVAL").replace("BRENDAN", "RIVAL")).lower()


def first_difference(one, two, separator, same=lambda text: text):
    left, right = one.split(separator), two.split(separator)
    for x, y in zip(left, right):
        if same(x) != same(y):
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
    texts = first_difference(region["texts"], emerald["texts"], " | ", same_words)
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
