# Drawing Johto's maps in Porymap

[Porymap](https://github.com/huderlem/porymap) is the map editor of pret's decompilations. It opens a folder of [pokefirered](https://github.com/pret/pokefirered). `tools/porymap/build.py` puts Johto's maps in one, and `tools/porymap/read.py` brings them back.

The folder holds the games' pictures and is never committed. What comes back is our own drawing: numbers of blocks, as everywhere else in Johto.

## What is where

| In Porymap | In the mod |
| --- | --- |
| Group `gMapGroup_Johto` | the places with a `grid` |
| Group `gMapGroup_JohtoInsides` | the places with a `room` |
| `gTileset_General` | the blocks every town of FireRed has |
| `gTileset_Johto` | the others that Johto's ground uses: paving, slabs, autumn trees, woods, beaches |
| `gTileset_JohtoCaves` | those of its caves, which do not fit in the same set. A map that was in the folder before this set was made keeps the first one |
| `gTileset_JohtoSea` | those of a map with currents in its sea, as Route 41 |
| Objects with a sprite `OBJ_EVENT_GFX_JOHTO_...` | the buildings of `src/MapThings.lua` and the people drawn for the mod |
| Objects with a sprite `OBJ_EVENT_GFX_JOHTO_IN_...` | the furniture of `src/Furniture.lua` |
| Objects with a sprite `OBJ_EVENT_GFX_JOHTO_TREE_...` | the fruit trees (`fruitTree` in `people`), each as Emerald's grown tree of its berry, or ours of its APRICORN |
| Other objects, warps, signs, triggers | `people`, `doors`, `signs`, the cells of `scenes` |

What lies on the ground, as a street of Goldenrod or the National Park's pool, is an object for each of its rows (`..._ROW2` is the second from below): Porymap would draw it over the people if it were one. To move it take them all; `read.py` looks at the lowest one.

## Insides

A room is its size and its furniture. Furniture is moved, copied, taken away and added in the Events tab, and Change Dimensions gives the room another size. The walls and the floor are only there to be seen: what is painted on them is not brought back.

What lies on a floor and would hide what stands on it is painted with the floor, and stays where it is: the floors of the lighthouse and of some Gyms, and the theatre's stage. A room with its floor drawn whole, and the hideout, keep their size. A mat may cover the marker of its door: move the mat, and `read.py` tells where the door goes. A floor drawn with more tiles than Porymap can hold, as in some Gyms, is seen there with less detail than in the game (`joined.py`).

The outside's set has room for 384 tiles and uses most of them. A block that no map uses any more keeps its number there, since a painted map may have it, but it is drawn with the tiles of the blocks that are used. When those need more than 384, the tiles that look the most alike become one (`joined.py`): some edges are seen there with less detail than in the game, and the blocks of a map are the same.

The Pokémon Centers, the Marts, the gates and GOLDENROD's department store are not in the folder. They are FireRed's own insides (`like` in their files).

## Collision

Collision needs no painting. A cell painted with another block does what that block does on Johto's other maps or, if none has it, on FireRed's. Where the collision was painted by hand, that counts.

## Make the folder

    git clone https://github.com/pret/pokefirered <folder>    # tested with ce6406d8
    python3 tools/porymap/build.py <save folder> <folder>

It needs LuaJIT, Python's Pillow and NumPy, and `.upstream/` (`tools/upstream.sh`). The save folder is one where FireRed and Emerald were imported, such as the drivers'.

With names of maps at the end it writes only those, and the others stay as they were painted. **Without names it writes over all of them**: read what was painted first. A block keeps its place in the set for good (`johto/blocks.json` in the folder), so maps painted before are still right.

## Bring the maps back

    python3 tools/porymap/read.py <folder>

It takes the maps that are not as `build.py` left them, and writes for each its ground and buildings in `src/Painted<Map>.lua` (read by `src/PaintedGrid.lua`), or the size and furniture of an inside, and its name in `src/PaintedMaps.lua`. From then on the letters and `things` of the map's own file are not used. The yards of the houses to buy (`src/Homes.lua`) have no letters and read their painted file by themselves, so they are not in that list.

It also tells what else was moved, added or taken away: people, doors, signs, scenes. Those are put by hand in the map's own file, because the steps of a scene count cells. Then:

    scripts/test.sh
    MAPS=<map> tools/driver.sh adv_across_the_sea/tests/drivers/johto.lua

Not brought back: the walls and floors of insides, new maps, connections, and what is seen past the edges. The National Park during the contest takes the park's painting by itself.
