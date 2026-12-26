"""What was moved, added or taken away in Porymap of what is not the ground: it
is told, for whoever writes the map's file to put it there."""
from blocks import anchor, constant


def by_name(events, name_of):
    """The events by the name they were written with, and those with none."""
    named, new = {}, []
    for event in events or []:
        name = name_of(event)
        if name and name not in named:
            named[name] = event
        else:
            new.append(event)
    return named, new


def compare(kind, before, events, name_of, describe):
    """`before`: { name: (x, y, what it is) }."""
    named, new = by_name(events, lambda e: name_of(e) if name_of(e) in before else None)
    out = []
    for name, (x, y, what) in before.items():
        event = named.get(name)
        if event is None:
            out.append(f"{name} ({what}) at {x},{y}: taken away")
        elif (event["x"], event["y"]) != (x, y):
            out.append(f"{name} ({what}): {x},{y} -> {event['x']},{event['y']}")
    return out + [f"a new {kind} at {e['x']},{e['y']}: {describe(e)}" for e in new]


def door_name(event):
    return str(event.get("johto", "")).split(" ")[0]


def scenes(row, events):
    """The cells where a scene begins; they have no name each."""
    before = {(c["x"], c["y"], f"scene{c['scene']}") for c in row["events"]["scenes"]}
    after = {(e["x"], e["y"], e.get("script")) for e in events or []}
    out = [f"{name} no longer begins at {x},{y}" for x, y, name in sorted(before - after)]
    return out + [f"{name} begins at {x},{y}" for x, y, name in sorted(after - before)]


def left_behind(row, sizes, index, by):
    """The doors and signs on the cells of a building that was moved."""
    name, left, foot = row["things"][index]
    out = []
    for kind in ("doors", "signs"):
        for i, r in enumerate(row["events"][kind], 1):
            if 0 <= r["x"] - left < sizes[name]["width"] and 0 <= foot - r["y"] < sizes[name]["deep"]:
                out.append(f"  its {kind[:-1]}{i} goes with it: {r['x']},{r['y']} -> {r['x'] + by[0]},{r['y'] + by[1]}")
    return out


def carried(row, sizes, objects, before):
    named, out = {e.get("local_id"): e for e in reversed(objects)}, []
    for index in range(len(row["things"])):
        name = f"thing{index + 1}"
        if name in named:
            by = named[name]["x"] - before[name][0], named[name]["y"] - before[name][1]
            out += left_behind(row, sizes, index, by) if by != (0, 0) else []
    return out


def things(row, sizes, objects):
    before = {}
    for i, (name, left, foot) in enumerate(row["things"], 1):
        x, y = anchor(sizes[name], left, foot)
        before[f"thing{i}"] = (x, y, name)
    ours = {constant(name) for name in sizes}
    found = [e for e in objects if e["graphics_id"] in ours]
    told = compare("building", before, found, lambda e: e.get("local_id"), lambda e: e["graphics_id"])
    return told + carried(row, sizes, found, before)


def all_of(row, sizes, saved):
    """Lines of text, for a map's row of johto/ and its map.json."""
    events, objects = row["events"], saved.get("object_events") or []
    ours = {constant(name) for name in sizes}
    people = [e for e in objects if e["graphics_id"] not in ours]
    background = saved.get("bg_events") or []
    signs = [e for e in background if e["type"] != "hidden_item"]
    hidden = [e for e in background if e["type"] == "hidden_item"]

    def places(kind, rows, what):
        return {f"{kind}{i}": (r["x"], r["y"], what(r)) for i, r in enumerate(rows, 1)}

    return (
        things(row, sizes, objects)
        + compare("person", places("person", events["people"], lambda r: r.get("name") or r["who"]), people,
                  lambda e: e.get("local_id"), lambda e: e["graphics_id"])
        + compare("door", places("door", events["doors"], lambda r: "to " + r["to"]), saved.get("warp_events"),
                  door_name, lambda e: "to " + e["dest_map"])
        + compare("sign", places("sign", events["signs"], lambda r: "sign"), signs,
                  lambda e: e.get("script"), lambda e: str(e.get("script")))
        + compare("hidden item", places("buried", events["buried"], lambda r: r["item"]), hidden, door_name,
                  lambda e: str(e.get("item")))
        + scenes(row, saved.get("coord_events"))
    )
