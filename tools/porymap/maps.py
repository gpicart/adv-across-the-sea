"""Johto's maps as pokefirered keeps them, for Porymap to open."""
import json
import struct

from blocks import SOLID, anchor, constant, rows_of, word, write_notes

SECTION = "MAPSEC_JOHTO"
GROUP, INSIDES = "gMapGroup_Johto", "gMapGroup_JohtoInsides"
TYPES = {1: "MAP_TYPE_TOWN", 2: "MAP_TYPE_CITY", 3: "MAP_TYPE_ROUTE", 4: "MAP_TYPE_UNDERGROUND",
         8: "MAP_TYPE_INDOOR"}
WAYS = {"north": "up", "south": "down", "west": "left", "east": "right"}
LAND = 3


def dump(path, value):
    path.write_text(json.dumps(value, indent=2, ensure_ascii=False) + "\n")


def layout_id(map_id):
    return "LAYOUT_" + map_id


def object_event(name, picture, x, y, facing="down"):
    return {
        "local_id": name, "type": "object", "graphics_id": picture, "x": x, "y": y, "elevation": LAND,
        "movement_type": "MOVEMENT_TYPE_FACE_" + facing.upper(), "movement_range_x": 0, "movement_range_y": 0,
        "trainer_type": "TRAINER_TYPE_NONE", "trainer_sight_or_berry_tree_id": "0", "script": name, "flag": "0",
    }


def objects(row, things):
    """The buildings, and in front of them the people."""
    out = []
    for i, (name, left, foot) in enumerate(row["things"], 1):
        x, y = anchor(things[name], left, foot)
        out += [object_event(f"thing{i}" + (f"row{up + 1}" if up else ""), constant(row), x, y - up)
                for up, row in enumerate(rows_of(things[name]))]
    for i, who in enumerate(row["events"]["people"], 1):
        own = who["who"].startswith("OBJ_EVENT_GFX_")
        picture = who["who"] if own else constant(who["who"])
        out.append(object_event(f"person{i}", picture, who["x"], who["y"], who["facing"]))
    return out


def warps(row, known):
    out = []
    for i, door in enumerate(row["events"]["doors"], 1):
        target = "MAP_" + door["to"] if door["to"] in known else "MAP_DYNAMIC"
        out.append({"x": door["x"], "y": door["y"], "elevation": 0, "dest_map": target,
                    "dest_warp_id": str(door["at"] - 1), "johto": f"door{i} to {door['to']}"})
    return out


def triggers(row):
    return [{"type": "trigger", "x": cell["x"], "y": cell["y"], "elevation": 0, "var": "VAR_TEMP_1",
             "var_value": "0", "script": f"scene{cell['scene']}"} for cell in row["events"]["scenes"]]


def signs(row):
    out = [{"type": "sign", "x": s["x"], "y": s["y"], "elevation": 0,
            "player_facing_dir": "BG_EVENT_PLAYER_FACING_ANY", "script": f"sign{i}"}
           for i, s in enumerate(row["events"]["signs"], 1)]
    return out + [{"type": "hidden_item", "x": b["x"], "y": b["y"], "elevation": LAND, "item": b["item"],
                   "flag": "0", "quantity": 1, "underfoot": False, "johto": f"buried{i}"}
                  for i, b in enumerate(row["events"]["buried"], 1)]


def map_json(row, things, known):
    links = [{"map": "MAP_" + c["map"], "offset": c["offset"], "direction": WAYS[c["dir"]]}
             for c in row["connections"] if c["map"] in known]
    return {
        "id": "MAP_" + row["id"], "name": row["id"], "layout": layout_id(row["id"]), "music": "MUS_PALLET",
        "region_map_section": SECTION, "requires_flash": False, "weather": "WEATHER_SUNNY",
        "map_type": TYPES.get(row["mapType"], "MAP_TYPE_ROUTE"), "allow_cycling": True, "allow_escaping": False,
        "allow_running": True, "show_map_name": True, "floor_number": 0,
        "battle_scene": "MAP_BATTLE_SCENE_NORMAL", "connections": links or None,
        "object_events": objects(row, things), "warp_events": warps(row, known),
        "coord_events": triggers(row), "bg_events": signs(row),
    }


def write_map(project, row, block_set, things, known):
    """The files of a map, and what it was when they were written."""
    layout = project / "data/layouts" / row["id"]
    folder = project / "data/maps" / row["id"]
    layout.mkdir(parents=True, exist_ok=True)
    folder.mkdir(parents=True, exist_ok=True)
    cells = [word(block_set.to_porymap(block), int(coll == SOLID), elevation)
             for block, coll, elevation, _ in row["cells"]]
    border = [word(block_set.to_porymap(block), 1, LAND) for block in row["border"]]
    (layout / "map.bin").write_bytes(struct.pack(f"<{len(cells)}H", *cells))
    (layout / "border.bin").write_bytes(struct.pack(f"<{len(border)}H", *border))
    dump(folder / "map.json", map_json(row, things, known))
    (folder / "scripts.inc").write_text("")
    write_notes(project, row["id"] + ".json", row)


def tileset_of(row):
    """An inside says which of its own sets it has, and a map which ground."""
    return "gTileset_Johto" + (row.get("tileset") or row.get("ground", ""))


def layout_row(row):
    base = f"data/layouts/{row['id']}/"
    return {
        "id": layout_id(row["id"]), "name": row["id"] + "_Layout", "width": row["width"], "height": row["height"],
        "border_width": 2, "border_height": 2, "primary_tileset": "gTileset_General",
        "secondary_tileset": tileset_of(row), "border_filepath": base + "border.bin",
        "blockdata_filepath": base + "map.bin",
    }


def list_maps(project, rows):
    """Adds them to pokefirered's lists of layouts, maps and places."""
    path = project / "data/layouts/layouts.json"
    layouts = json.loads(path.read_text())
    ours = {layout_id(row["id"]): layout_row(row) for row in rows}
    layouts["layouts"] = [ours.pop(old.get("id"), old) for old in layouts["layouts"]] + list(ours.values())
    dump(path, layouts)

    path = project / "data/maps/map_groups.json"
    groups = json.loads(path.read_text())
    for at, (group, own) in enumerate(((GROUP, [r for r in rows if "tileset" not in r]),
                                       (INSIDES, [r for r in rows if "tileset" in r]))):
        if group not in groups["group_order"]:
            groups["group_order"].insert(at, group)
            groups[group] = []
        ids = [row["id"] for row in own]
        moved = {row["id"] for row in rows} - set(ids)  # a place that is drawn as an inside now, or the other way round
        groups[group] = [name for name in groups[group] if name not in moved]
        groups[group] += [name for name in ids if name not in groups[group]]
    dump(path, groups)

    path = project / "src/data/region_map/region_map_sections.json"
    sections = json.loads(path.read_text())
    if all(s["id"] != SECTION for s in sections["map_sections"]):
        sections["map_sections"].append({"id": SECTION, "name": "JOHTO"})
    dump(path, sections)
