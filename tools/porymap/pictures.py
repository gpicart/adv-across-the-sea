"""The buildings, furniture and people of Johto as pictures of pokefirered's people: that
is what Porymap lets one take and move whole."""
import re

from PIL import Image

from blocks import constant

FOLDER = "graphics/object_events/pics/johto"
FIRST = 1000  # far from pokefirered's own numbers
CELL = 16
DEFINES = "include/constants/event_objects.h"
DATA = "src/data/object_events/object_event_"
MARK = "// Johto"
LIMITS, MOST = "include/constants/global.h", 255


def picture(path, width, height):
    """An even number of cells gets another one, see-through: Porymap puts the
    middle of the picture on a cell.  The first colour is the see-through one."""
    drawn = Image.frombytes("RGBA", (width, height), path.read_bytes())
    seen = sorted({color for _, color in drawn.getcolors(width * height) if color[3]})
    places = {color: i + 1 for i, color in enumerate(seen)}
    out = Image.new("P", (width if width // CELL % 2 else width + CELL, height))
    out.putpalette([0, 0, 0] + [tone for color in seen for tone in color[:3]])
    for y in range(height):
        for x in range(width):
            out.putpixel((x, y), places.get(drawn.getpixel((x, y)), 0))
    return out


def save_all(project, dumped, folder):
    """Writes every picture; gives their names."""
    (project / FOLDER).mkdir(parents=True, exist_ok=True)
    rows = [(t["name"], "thing", t["width"] * CELL, t["high"] * CELL) for t in dumped["things"]]
    rows += [(p["name"], "person", p["width"], p["height"]) for p in dumped["people"]]
    for name, kind, width, height in rows:
        picture(folder / f"{kind}-{name}.rgba", width, height).save(project / FOLDER / f"{name}.png", transparency=0)
    return [name for name, *_ in rows]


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
