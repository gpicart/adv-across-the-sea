# The region map in the POKéPAD's look: plan

MAP on the POKéPAD still opens Emerald's screen, with Emerald's picture of
the land. The TOWN MAP, the maps on the walls and FLY open the same one. This
plan draws that screen again in the POKéPAD's look, and gives Johto the page
it never had.

Status: approved by gpicart on 2026-12-26, and done. It goes on the `johto`
branch. The rules of [plan.md](plan.md), [screens-plan.md](screens-plan.md)
and [ui-plan.md](ui-plan.md) apply here too.

## What gpicart picked (2026-12-26)

1. **A drawing for each city**, not a dot nor the same little house: Violet's
   slender tower, Ecruteak's orange one among maples, Olivine's lighthouse,
   Fortree's two huts with their bridge, Sootopolis inside its crater. The
   League is the building each game has: Indigo Plateau's in Kanto and Johto,
   Ever Grande's in Hoenn.
2. **The screen as large as it goes, in colour**, described below.
3. **Only the name of the place.** A does nothing on MAP. A card with the
   city's POKéMON CENTER, MART and GYM was turned down, since it said almost
   the same everywhere, and so was a list of the POKéMON of the place.

## The screen

- **A cover as large as the screen.** The usual cover leaves 214x100 pixels
  of paper, and a region needs 224x120. With a thin edge, a title of 14 pixels
  and a line of buttons under the map, the whole region fits without
  scrolling and without being shrunk.
- **In colour**: green land with its relief, blue sea, cream routes. An
  old-paper version was drawn too; routes and cities read worse on it.
- **The regions are tabs on the title**: KANTO, SEVII, HOENN and JOHTO. L and
  R change the region. The Sevii Islands have three pages today: they stay
  three, under the one tab, and L and R go through them.
- **The name of the place under the cursor** is always in sight.
- **FLY is the same screen** with the title FLY TO. Cities not visited are
  grey, and A flies.

## What does not change

- SCREENS on CLASSIC brings back Emerald's screen, as for the bag. Johto has
  no picture there, so its page keeps the new drawing.
- The POKéNAV's map and the POKéDEX's AREA page keep their look. They read the
  same pages, so Johto must not break them.
- Regions not reached yet stay hidden, as today. Johto has a page only where
  it is open (`open` in `src/Johto.lua`).

## What the code has (gen1recomp v0.4.20)

- Emerald's screen is `ui/game3/rse/region_map`. Its grid is 28x15 cells of 8
  pixels. It takes everything from `RegionMap.manifest()`, which this mod
  changes for each page (`src/RegionMapScreen.lua`, `src/RegionMapPages.lua`).
  The cursor, the modes and flying stay there; only the drawing is ours.
- The pictures of the four games' maps use a few exact colours, and each has
  one meaning: five heights of land, the same five under a route, a bridge
  over the sea, the sea, and where one can dive. So the land is read from the
  player's own import and painted with our colours. **Nothing from a ROM goes
  in the repository.**
- Johto comes from no game. Its land, its grid of places and its names are
  written by us.
- Johto's maps have no number of place (`regionMapSectionId` is nil in
  `src/OwnMaps.lua`). That is why MAP opens another region there, DEXNAV
  shows no name, and `tests/drivers/map.lua` fails on Johto's maps.
- Flying lands where `region_map/fly_destinations.lua` says, which knows
  nothing of Johto. `Field.flyTo` takes any `info.dest`, so a landing is only
  a map and a cell.
- Johto does not remember which towns were visited. It needs a flag for each.

## The PRs

PR 1 came first, and 2, 3 and 4 went together: FLY is the same screen, so its
look is two lines of the same drawing.

| PR | What | Tested by |
| --- | --- | --- |
| 1 | **Johto's places.** Numbers and names for every map of Johto, its grid, the player's square, and the flags of the towns visited. The names also reach DEXNAV, saving and where a Pokémon was met. | Suite: every map of Johto has a place, every place a name and a cell. `map.lua` passes on every map. |
| 2 | **The new screen.** The land read from the import, Johto's own land, the cities' drawings, the tabs, the cursor and the name. For MAP, the TOWN MAP and the walls. CLASSIC. | Suite for colours and pages. Driver with a picture of each page, on POKéPAD and on CLASSIC. |
| 3 | **FLY.** Grey cities, and landings in Johto by its towns' POKéMON CENTERS. | `fly.lua`: every landing of every region is a free cell, and unvisited cities refuse. |
| 4 | **Closing**: guide, changelog and `johto-changes.md`. | All the suites and the map's drivers. |

## Where it is

`src/PadMap.lua` draws the screen, on the cover of `src/MapCover.lua`.
`src/RegionSheet.lua` makes each page once: `src/MapLand.lua` reads the heights
from the game's picture, `src/MapRoads.lua` joins the squares,
`src/MapPainting.lua` paints the ground, and `src/MapMarks.lua` has the
drawings. A new city needs a row in `MapMarks.CITIES`, by its number or, in
Johto, by its name. The driver is `tests/drivers/padmap.lua`.

## Risks, and what is done about them

- **Numbers of places are saved with a Pokémon** ("met at"). Johto's must
  collide with none of Emerald's nor of Kanto's, and must never change once
  they are out. PR 1 fixes them in one table, and a test holds them. Those
  caught in Johto before it have no place saved, and stay so.
- **Saved games already in Johto** have no visited flags. PR 3 gives them the
  towns whose badge is won and the one they are in. The others count again on
  the next visit.
- **A hack or another language of the game** may have a map picture with other
  colours. If a colour is not one of the known ones, that page keeps the
  game's own picture inside the new cover.
- **Speed.** Each page is painted once, when it is first opened, and kept.

## Not in this plan

- The walkable maps.
- Johto's roaming Pokémon and its swarms on the map.
