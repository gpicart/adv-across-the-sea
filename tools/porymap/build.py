#!/usr/bin/env python3
"""Puts Johto's maps in a folder of pret/pokefirered, for Porymap to open them.

    python3 tools/porymap/build.py <save folder> <pokefirered> [<map>...]

Run from the repository's root, with .upstream/ there.  The save
folder is one where FireRed and Emerald were imported.  Without maps it writes all of them; with some, only
those: the others stay as they were painted.  docs/dev/porymap.md says the rest.
The folder holds the games' own pictures: never commit it."""
import json
import pathlib
import subprocess
import sys
import tempfile
import zlib
from collections import Counter, defaultdict

import maps
import pictures
import rooms
import tileset
from blocks import GENERAL, BlockSet, read_notes, write_notes

GAMES = {"firered": "data/generated/gba/native", "emerald": "data/generated/gba/berry_trees"}
CONFIG = {
    "porymap.project.cfg": "base_game_version=pokefirered\ndefault_primary_tileset=gTileset_General\n"
                           "default_secondary_tileset=gTileset_Johto\nprefabs_import_prompted=1\n"
                           "metatile_selector_width=8\n",
    "porymap.user.cfg": "recent_map_or_layout=JO_NEW_BARK_TOWN\n",
}
TILESET = "data/tilesets/secondary/johto"


def unpacked(source, target, pictures_in):
    """An import's pictures, which the engine keeps compressed."""
    for path in (source / pictures_in).rglob("*"):
        if path.is_file():
            data = path.read_bytes()
            try:
                data = zlib.decompress(data)
            except zlib.error:
                pass  # kept as it is
            copy = target / path.relative_to(source)
            copy.parent.mkdir(parents=True, exist_ok=True)
            copy.write_bytes(data)


def dumped(source, work):
    """What the mod says of its maps, and the folder of its pictures."""
    out = work / "dump"
    out.mkdir()
    for game, pictures_in in GAMES.items():
        unpacked(source / game, work / game, pictures_in)
    subprocess.run(["luajit", "tools/porymap/dump.lua", work / "firered", work / "emerald", out], check=True)
    return json.loads((out / "johto.json").read_text()), out


def behaviors_of(rows):
    """What each block does on Johto's maps: what it does most."""
    seen = defaultdict(Counter)
    for row in rows:
        for block, _, _, behavior in row["cells"]:
            seen[block][behavior] += 1
    return {block: counts.most_common(1)[0][0] for block, counts in seen.items()}


def write_tileset(project, data, folder, block_set):
    size = tileset.BLOCK_BYTES * 2
    drawn, does = (folder / "blocks.rgba").read_bytes(), behaviors_of(data["maps"])
    pixels = {block: drawn[i * size:(i + 1) * size] for i, block in enumerate(data["blocks"])}
    old = project / "johto" / "blocks.rgba"
    if old.exists():  # one that no map uses any more keeps its place
        kept = old.read_bytes()
        for i in range(len(kept) // size):
            pixels.setdefault(block_set.order[i], kept[i * size:(i + 1) * size])
    sheet = b"".join(pixels[block] for block in block_set.order)
    tiles, palettes = tileset.write(project / TILESET, sheet, [does.get(b, 0) for b in block_set.order])
    old.write_bytes(sheet)
    print(f"tiles: {len(block_set.order)} blocks, {tiles} tiles, {palettes} palettes")


def main():
    source, project, wanted = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3:]
    with tempfile.TemporaryDirectory() as work:
        data, folder = dumped(source, pathlib.Path(work))
        block_set = BlockSet(read_notes(project, "blocks.json") or [])
        block_set.add(b for b in data["blocks"] if b >= GENERAL)
        write_notes(project, "blocks.json", block_set.order)
        write_notes(project, "things.json", data["things"])
        write_tileset(project, data, folder, block_set)
        tileset.declare(project, "", TILESET)
        rooms.write_tilesets(project, data["sets"], folder)
        pictures.write(project, data, folder)
    known = {row["id"] for row in data["maps"] + data["rooms"]}
    rows = [row for row in data["maps"] + data["rooms"] if not wanted or row["id"] in wanted]
    things = {thing["name"]: thing for thing in data["things"]}
    for row in rows:
        maps.write_map(project, row, rooms.BLOCKS if "tileset" in row else block_set, things, known)
    maps.list_maps(project, rows)
    pictures.allow_many(project)
    for name, text in CONFIG.items():
        if not (project / name).exists():
            (project / name).write_text(text)
    print(f"{len(rows)} maps written in {project}")


if __name__ == "__main__":
    main()
