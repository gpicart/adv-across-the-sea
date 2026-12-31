"""The buildings, furniture and people of Johto as pictures of pokefirered's people: that
is what Porymap lets one take and move whole."""
import re

import numpy as np
from PIL import Image

from blocks import constant, rows_of

FOLDER = "graphics/object_events/pics/johto"
FIRST = 1000  # far from pokefirered's own numbers
CELL = 16
DEFINES = "include/constants/event_objects.h"
DATA = "src/data/object_events/object_event_"
MARK = "// Johto"
LIMITS, MOST = "include/constants/global.h", 255


def picture(drawn):
    """An even number of cells gets another one, see-through: Porymap puts the
    middle of the picture on a cell.  The first colour is the see-through one."""
    height, width, _ = drawn.shape
    is_seen = drawn[:, :, 3] > 0
    colors, numbers = np.unique(drawn[is_seen][:, :3], axis=0, return_inverse=True)
    indices = np.zeros((height, width if width // CELL % 2 else width + CELL), np.uint8)
    indices[:, :width][is_seen] = numbers.reshape(-1) + 1
    out = Image.fromarray(indices)
    out.putpalette([0, 0, 0, *colors.reshape(-1).tolist()])
    return out


def read(path, width, height):
    return np.frombuffer(path.read_bytes(), np.uint8).reshape(height, width, 4)


def save_all(project, dumped, folder):
    """Writes every picture; gives their names."""
    (project / FOLDER).mkdir(parents=True, exist_ok=True)
    drawn = {}
    for thing in dumped["things"]:
        whole = read(folder / f"thing-{thing['name']}.rgba", thing["width"] * CELL, thing["high"] * CELL)
        rows = rows_of(thing)
        parts = np.split(whole, len(rows))[::-1]
        drawn.update(zip(rows, parts))
    for who in dumped["people"]:
        drawn[who["name"]] = read(folder / f"person-{who['name']}.rgba", who["width"], who["height"])
    for name, pixels in drawn.items():
        picture(pixels).save(project / FOLDER / f"{name}.png", transparency=0)
    return list(drawn)


def without_ours(text):
    return text[:text.index(MARK)] if MARK in text else text


def append(path, lines):
    text = without_ours(path.read_text())
    path.write_text(text.rstrip("\n") + "\n\n" + MARK + "\n" + "\n".join(lines) + "\n")


def symbol(name):
    return "Johto" + name[0].upper() + name[1:]


def info(name):
    return (f"const struct ObjectEventGraphicsInfo gObjectEventGraphicsInfo_{symbol(name)} = {{\n"
            f"    .inanimate = TRUE,\n    .images = sPicTable_{symbol(name)},\n}};\n")


def frames(name):
    return (f"static const struct SpriteFrameImage sPicTable_{symbol(name)}[] = {{\n"
            f"    overworld_frame(gObjectEventPic_{symbol(name)}, 2, 4, 0),\n}};\n")


def point_to(project, names):
    path = project / (DATA + "graphics_info_pointers.h")
    lines = [line for line in path.read_text().split("\n") if "gObjectEventGraphicsInfo_Johto" not in line]
    end = max(i for i, line in enumerate(lines) if line.startswith("};"))
    lines[end:end] = [f"    [{constant(name)}] = &gObjectEventGraphicsInfo_{symbol(name)}," for name in names]
    path.write_text("\n".join(lines))


def allow_many(project):
    """Lets a map have as many things as a room of ours has furniture."""
    path = project / LIMITS
    path.write_text(re.sub(r"(#define OBJECT_EVENT_TEMPLATES_COUNT) \d+", rf"\1 {MOST}", path.read_text()))


def define(project, names):
    path = project / DEFINES
    lines = [line for line in path.read_text().split("\n") if "OBJ_EVENT_GFX_JOHTO_" not in line]
    at = next(i for i, line in enumerate(lines) if "NUM_OBJ_EVENT_GFX " in line)
    lines[at:at] = [f"#define {constant(name)} {FIRST + i}" for i, name in enumerate(names)]
    path.write_text("\n".join(lines))


def write(project, dumped, folder):
    names = save_all(project, dumped, folder)
    define(project, names)
    append(project / (DATA + "graphics.h"),
           [f'const u16 gObjectEventPic_{symbol(n)}[] = INCBIN_U16("{FOLDER}/{n}.4bpp");' for n in names])
    append(project / (DATA + "pic_tables.h"), [frames(n) for n in names])
    append(project / (DATA + "graphics_info.h"), [info(n) for n in names])
    point_to(project, names)
