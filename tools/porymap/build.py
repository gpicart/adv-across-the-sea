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

import grounds
import maps
import pictures
import rooms
from blocks import write_notes

GAMES = {"firered": ("native", "ow"), "emerald": ("berry_trees", "ow")}
PICTURES = "data/generated/gba"
CONFIG = {
    "porymap.project.cfg": "base_game_version=pokefirered\ndefault_primary_tileset=gTileset_General\n"
                           "default_secondary_tileset=gTileset_Johto\nprefabs_import_prompted=1\n"
                           "metatile_selector_width=8\n",
    "porymap.user.cfg": "recent_map_or_layout=JO_NEW_BARK_TOWN\n",
}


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
    for game, folders in GAMES.items():
        for name in folders:
            unpacked(source / game, work / game, f"{PICTURES}/{name}")
    subprocess.run(["luajit", "tools/porymap/dump.lua", work / "firered", work / "emerald", out], check=True)
    return json.loads((out / "johto.json").read_text()), out


def main():
    source, project, wanted = pathlib.Path(sys.argv[1]), pathlib.Path(sys.argv[2]), sys.argv[3:]
    with tempfile.TemporaryDirectory() as work:
        data, folder = dumped(source, pathlib.Path(work))
        block_sets = grounds.write(project, data, folder, wanted)
        write_notes(project, "things.json", data["things"])
        rooms.write_tilesets(project, data, folder)
        pictures.write(project, data, folder)
    known = {row["id"] for row in data["maps"] + data["rooms"]}
    rows = [row for row in data["maps"] + data["rooms"] if not wanted or row["id"] in wanted]
    things = {thing["name"]: thing for thing in data["things"]}
    for row in rows:
        block_set = rooms.BLOCKS if "tileset" in row else block_sets[row["ground"]]
        maps.write_map(project, row, block_set, things, known)
    maps.list_maps(project, rows)
    pictures.allow_many(project)
    for name, text in CONFIG.items():
        if not (project / name).exists():
            (project / name).write_text(text)
    print(f"{len(rows)} maps written in {project}")


if __name__ == "__main__":
    main()
