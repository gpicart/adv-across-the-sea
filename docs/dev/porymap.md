# Drawing Johto's maps in Porymap

[Porymap](https://github.com/huderlem/porymap) is the map editor of pret's decompilations. It opens a folder of [pokefirered](https://github.com/pret/pokefirered). `tools/porymap/build.py` puts Johto's outside maps in one, and `tools/porymap/read.py` brings them back.

The folder holds the games' pictures and is never committed. What comes back is our own drawing: numbers of blocks, as everywhere else in Johto.

## What is where

| In Porymap | In the mod |
| --- | --- |
| Group `gMapGroup_Johto` | the places with a `grid` |
| `gTileset_General` | the blocks every town of FireRed has |
| `gTileset_Johto` | the others that Johto's ground uses: paving, slabs, autumn trees, caves, woods, beaches |
| Objects with a sprite `OBJ_EVENT_GFX_JOHTO_...` | the buildings of `src/MapThings.lua` and the people drawn for the mod |
| Other objects, warps, signs, triggers | `people`, `doors`, `signs`, the cells of `scenes` |

Collision needs no painting. A cell painted with another block does what that block does on Johto's other maps or, if none has it, on FireRed's. Where the collision was painted by hand, that counts.

## Make the folder

    git clone https://github.com/pret/pokefirered <folder>    # tested with ce6406d8
    python3 tools/porymap/build.py <save folder>/firered <folder>

It needs LuaJIT, Python's Pillow and `.upstream/` (`tools/upstream.sh`). The save folder is one where FireRed was imported, such as the drivers'.

With names of maps at the end it writes only those, and the others stay as they were painted. **Without names it writes over all of them**: read what was painted first. A block keeps its place in the set for good (`johto/blocks.json` in the folder), so maps painted before are still right.

## Bring the maps back

    python3 tools/porymap/read.py <folder>

It takes the maps that are not as `build.py` left them, and writes for each its ground and buildings in `src/Painted<Map>.lua` (read by `src/PaintedGrid.lua`) and its name in `src/PaintedMaps.lua`. From then on the letters and `things` of the map's own file are not used.

It also tells what else was moved, added or taken away: people, doors, signs, scenes. Those are put by hand in the map's own file, because the steps of a scene count cells. Then:

    scripts/test.sh
    MAPS=<map> tools/driver.sh adv_across_the_sea/tests/drivers/johto.lua

Not brought back: insides (they are rooms, `src/RoomBlocks.lua`), new maps, connections, and what is seen past the edges. The National Park during the contest takes the park's painting by itself.
