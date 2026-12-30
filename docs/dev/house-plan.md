# A house of your own: plan

A house to buy in Kanto and another in Johto, decorated with the tools of
Hoenn's secret bases, with clerks who move in and are placed like furniture,
and a yard behind to grow BERRIES and keep a pen.

Status: the ideas were approved by gpicart on 2026-12-29. PR 1, Celadon's house
with its bed and its PC (`src/Homes.lua`, `src/OwnHomes.lua`), and PR 2,
decorating (`src/HomeDecor.lua`), are in `main`, and so is PR 3, the decoration
counter (`src/DecorCounter.lua`). PR 4 is HIRE and the SHOP clerk
(`src/HomeClerks.lua`, `src/HirePage.lua`, `src/ClerkPlacing.lua`), PR 5 what
`adv-moves` lends, and PR 6 its four clerks (`src/LentClerks.lua`,
`src/HomeLook.lua`). PR 7 is the yard with its garden (`src/HomeYard.lua`,
`src/HomeGarden.lua`, `src/HomeWorks.lua`) and PR 8 its pen
(`src/HomePen.lua`, `src/PenVisitors.lua`, `src/PenArt.lua`,
`src/PenPage.lua`). The rules of
[plan.md](plan.md) apply here too. Kanto goes to `main`; Johto's house goes to
the branch `johto`.

PR 9 is Johto's house (`src/Route40House.lua`, `src/PlaceRoute40Home.lua`,
`src/PlaceRoute40Yard.lua`, `src/BeachRoom.lua`) and Goldenrod's counter;
`src/HouseSale.lua` has what both houses share, and `src/Homes.lua` a row for
each.

PR 10 is Hoenn's SECRET BASES (`src/HoennBases.lua`, `src/BasePc.lua`,
`src/BaseDoor.lua`, `src/BaseArt.lua`, `src/PlaceBaseYard.lua`).

PR 11 closes the plan: the guide's page, a year in one game with the three
homes (`tests/drivers/home_year.lua`), and the mods that show the map in 3D
(`MapLayouts.change`). Never tried: LeafGreen in place of FireRed.

**Changed since** (gpicart, 2026-12-29): Johto's house goes on ROUTE 40, on the
line of its fence, with its door at 19,3, and not in Olivine City; and the way
from a yard into the house is two cells wide, as its path. After Johto, the
clerks and a yard go to Hoenn's SECRET BASES too (PR 10).

## What gpicart picked (2026-12-29)

1. The house costs ¥10,000. Each region has its own, bought apart.
2. It has to be quick to reach. A door in the 2nd floor of Celadon's mansion
   (nothing behind that wall) and a penthouse on its roof (five floors to
   climb) were turned down.
3. A row CHEAP IMPROVEMENTS on the page COMFORT.
4. Clerks can be bought and moved like decorations.
5. One trainer does EVs, IVs and natures.
6. The TM clerk can be bought early. What is locked by badges is what they
   sell.
7. The same clerk can be in all the homes. At first each region hired its own;
   since the SECRET BASES came, what is paid in one home is paid for all.
8. The TRAINER costs ¥10,000: the player already has all of it elsewhere, and
   pays only for the comfort.
9. Olivine's house stands apart from the CAFE. Wall to wall looked crowded.
10. Both houses have a place to plant BERRIES, and a pen.
11. The yard is behind the house and is seen so. gpicart finishes its map.
12. Celadon's house goes to the right of the CENTER, not to its left, where the
    way behind the houses runs.

## The two houses

| | Kanto | Johto |
| --- | --- | --- |
| Place | Celadon City | Route 40, beside Olivine City |
| Building | A new row house to the right of the POKéMON CENTER, where trees stand today | A new beach house on the line of the fence, before the woods |
| Door | 53,11: five cells from the CENTER's | 19,3 |
| Made of | The city's own blocks, over cells 52,7 to 55,11 | A small house of our own drawing, four cells wide; the top of its roof is on the woods' map |

- Until it is bought the door is locked, and the seller stands beside it.
  They ask YES or NO, take the money and hand over the key. With too little
  money they say the price and nothing else happens.
- No badge is asked for: ¥10,000 is the only condition.
- The house does not touch Emerald's own room or secret base.
- The alley at the left of Celadon's house stays open: it leads to the back door
  of the mansion and to the item in the north west. The house takes only the
  end of a blind path, and one now walks behind it, from that path to the
  alley; the hidden PP UP is farther down, at 55,20.
- Both houses move what can be walked on. A save made on one of those cells is
  taken to free ground (`FreeGround.lua`).

## Inside

One room each, drawn for this: wooden floor and warm wallpaper in Celadon,
pale boards and sea blue on Route 40. A picture of each goes to gpicart before
it is coded.

- **Fixed**: a bed that heals the party, and a PC. The engine has no beds
  among its decorations.
- **The PC** has the storage of any PC, DECORATE and HIRE.
- **A present on the first visit**: a table, a cushion and a doll.

## Decorating

It is Emerald's own screen: choose a piece, move it over the room, put it
down, put it away.

- Dolls and cushions can be on the floor too, which Emerald's bases do not let.
- No limits, asked for later: as many pieces as fit in a house, in a SECRET BASE
  or in the bedroom, dolls and cushions too, and as many as one likes in the
  PC. The game had 16, 12 in the bedroom, 14 dolls, and 10 to 40 of a kind.
- **One collection for every region.** What was bought in Hoenn can go in
  Kanto. A piece stands in one place at a time, be it the bedroom, the secret
  base or either house.
- **Where to buy**: a decoration counter in the Dept. Stores of Celadon and
  Goldenrod, at Emerald's prices (¥200 to ¥10,000). Lilycove's stay as they
  are. It has the 90 that Hoenn's shops sell between them, in four lists; the
  other 30 are prizes and presents there, and stay so.

## The clerks

Hired at the house's PC, paid once for all the homes. Once paid, the
clerk is put in the room as a decoration is, on the same screen. HIRE moves
them or gives them the day off, and calls them back for nothing; DECORATE's PUT AWAY works on them
too. Nobody has to be hired to have another. Clerks take none of the 16 places
of the decorations.

| Clerk | What they do | Price | Comes from |
| --- | --- | --- | --- |
| SHOP | The everyday items of a town's mart, more with each badge | ¥5,000 | this mod |
| ITEMS | Battle items, type items, Berries and special Balls | ¥7,500 | Advance Items |
| TMs | The 50 TMs of the game, and the new ones | ¥7,500 | this mod; the new ones, Advance Movesets |
| MOVE TUTOR | The 30 lessons of Emerald's tutors, and the new ones | ¥7,500 | this mod; the new ones, Advance Movesets |
| TRAINER | EVs, IVs and natures, asked first | ¥10,000 | Advance Learning |

- **All can be hired from the first day.** What each one sells or teaches
  unlocks with the same badges as elsewhere, so no house is a shortcut. The
  TRAINER starts work with three badges of a region, as Mr. EV's family does.
  Whoever has nothing to offer yet says which badge is missing.
- **TMs and MOVE TUTOR need no other mod** (gpicart, 2026-12-29). Both go by the
  region where the player has the most badges. The TMs are sold at the game's
  price: ten weak ones with no badge, five more with each of the first four,
  up to 80 of power with five and the rest with eight, as Advance Movesets
  does with its own (`src/ClerkTms.lua`). The lessons are free and come with no
  badge, three, five or eight (`src/ClerkLessons.lua`), on a page that shows
  the ones to come too (`src/LessonPage.lua`).
- What a clerk charges for a visit is what that mod charges elsewhere.
- Without the mod a clerk comes from, HIRE does not list them, and one already
  hired stays away until the mod is back. Nothing paid for is lost.

## The yard

A back door in the room leads to a map of its own, behind each house: a fenced
lawn with the garden on one side and the pen on the other. It is modelled on
Gleaming House's. The yard, eight beds and the pen come with the house.
Celadon's is closed by hedges and trees; Olivine's looks over the beach.

The yard is behind the house, so on its map the house stands at the south edge,
in front, and its roof hides the back door: a mat shows where it is. gpicart
draws the yards in Porymap ([how](porymap.md)), over a first version that has
the door, the beds, the pen and its people in place.

### The garden

- **The beds are Hoenn's.** Planting, watering, growing and picking are the
  engine's own, with Emerald's trees and its times, in Kanto and in Johto too.
- Emerald keeps 128 trees, and the maps leave numbers free: twelve for each
  house. They go in the save as any other tree does.
- Watering needs the WAILMER PAIL, which only Hoenn gives. Whoever has none
  finds one on the first visit to a yard.

### The pen

- A wild Pokemon arrives each morning, day and night. Three stay at most; the
  newest takes the place of the oldest.
- Talking to one starts a wild battle at a level by that region's badges.
  Caught or beaten, it leaves; if the player runs, it stays.
- One in ten is rare. The rare groups open with the badges of that region and
  its League. Each has at least three perfect IVs.
- A sign at the gate shows who may come, as grey shapes until seen.
- The tree inside sells HONEY, of a kind for each rare group and one for all:
  rare visitors are twice as likely for the next three arrivals.
- **Each region has its own list**, shown to gpicart before it is coded. The
  list leaves out what a region keeps for its story. Kanto's is in
  `src/PenVisitors.lua`, as gpicart approved it.
- The hour is Advance Day's when that mod is there. More than one visitor may
  have come between two looks at the clock, but never more than three.

### What can be improved

At the PC, under HIRE, once for the yards of all the regions.

| Improvement | What it does | Price |
| --- | --- | --- |
| GARDEN | Twelve beds in place of eight: until then bushes cover the last four | ¥5,000 |
| GARDENER | Waters all the time, picks what is ripe, keeps it for the player and plants it again | ¥5,000 |
| PEN 1 | Rare 15 in 100, four perfect IVs, better shiny odds | ¥10,000 |
| PEN 2 | Rare 20 in 100, five perfect IVs, better still | ¥15,000 |
| PEN 3 | Rare 30 in 100, six perfect IVs, the best | ¥20,000 |

## CHEAP IMPROVEMENTS

| Row | Values | Default | What it does |
| --- | --- | --- | --- |
| CHEAP IMPROVEMENTS | OFF / ON | OFF | Each clerk and each improvement of the yard costs ¥100 |

The house keeps its price, as in Gleaming House. HALF PRICES halves the
decorations, since they are sold in a shop, but neither the house nor a clerk.

## What was tried first

Throwaway drivers on engine v0.4.20, played in the game:

- Emerald's decorating works on a map that is not a secret base: placing,
  putting away, a desk taking its dolls with it, and drawing all again on
  coming back.
- A clerk was listed in the menu, placed on the floor, spoken to, and opened
  a shop.
- A yard with twelve beds, and BERRIES at every stage in them.
- Both façades were seen in the game. Their doors do not open yet.

Tried in PR 7: planting and watering by hand in a yard, and trees that grow
while the player is in another region.

## Hoenn's SECRET BASES

- **One home for the 24 of them.** Whichever is the player's, the clerks they
  hired, the YARD DOOR and the yard are the same. In the save they are all
  `EM_SECRET_BASE`. A place in one means nothing in another, so packing up
  puts the clerks and the door away, paid.
- **HIRE is a line of the base's PC**, before EXIT. The PC is a script of the
  game's, so its two lists (with and without a registry) are copied with one
  line more, and the answers after it are counted one more.
- **The YARD DOOR** (¥10,000) is hung as a poster is, on a free cell of the
  north wall with room before it. Every base has at least two such cells. No
  poster, decoration or clerk can cover it or stand before it, except a mat
  that does not stop who walks. It is a person of the map, flat, that lets the
  player through from below.
- **The yard** is made of Route 119's blocks (`src/HostLayout.lua` reads them
  from the player's own Emerald). Its beds are trees 114 to 125 and its pen has
  a list of Hoenn's, with nobody that comes to the other two.
- In somebody else's base there are no clerks and no door.
- The engine loads a base without its PC unless a script of the game says it is
  not new; who comes back from the yard has to say so too
  (`HoennBases:keepPc`).

## The poster and the JUKEBOX

Asked for by gpicart on 2026-12-30, for the houses and the bases.

- Both are rows of HIRE (`src/HomeThings.lua`), as the YARD DOOR: paid once for
  every home, one in each, put with Emerald's screen, moved and put away. The
  prices are ¥3,000 and ¥10,000.
- **The poster** is hung where the YARD DOOR could be, and no decoration covers
  it (`src/WallThings.lua`). It is sold after a first win. The game keeps the
  last 50 teams of all the regions together and no more;
  `src/WinLog.lua` adds the region, the time and the day as the Hall of Fame
  opens. For wins from before, the region is told when only one was won.
- **The JUKEBOX** has the songs of `src/RadioSongs.lua`. The one picked is kept
  by home, by its name, and told to the engine as the map's own music
  (`src/HomeJukebox.lua`), under the RADIO's. Its lights move only while its
  song is what sounds.

## How it is built

- The engine is not changed. `Decor.context` is wrapped to give each house its
  own list in this mod's save, and `Decor.inUse` to look at the houses too.
- On entering the map, the pieces are drawn with `Decor.showOnMap` and
  `initDecorationSprites`; the engine does so only for its own bases.
- The rooms keep their own blocks. A cell with something on it is one more
  block, painted with that cell and the piece without its floor of rock
  (`src/DecoratedRoom.lua`, `src/PieceSheet.lua`), so any floor and wall will
  do. A place's `decor` says where things go. Each room has the 14 hidden dolls
  the engine needs; those past them are passing people of the engine's
  (`src/MoreDolls.lua`).
- The engine's lists of decorations have so many places. One that is full is
  given eight more (`src/NoDecorLimits.lua`), so nothing finds it full.
- A clerk is a person of the house's map with a script of their own, hidden by
  a flag until they work there. Only while in hand are they a piece for
  Emerald's screen, with a number over 1000 that nothing keeps.
- Advance Items and Learning export the script of their person, so
  that this mod opens it without copying it.  Movesets lends only its lists of TMs and lessons.
- Emerald's pieces are kept by Emerald's own numbers, as the game does in its
  bases. The clerks are kept by name.

## The pull requests

| # | Repository, branch | What |
| --- | --- | --- |
| 1 | this one, `main` | Celadon: the door, the seller, the room, the bed and the PC |
| 2 | this one, `main` | Decorating, kept in the save, and the present |
| 3 | this one, `main` | The decoration counter of Celadon's Dept. Store |
| 4 | this one, `main` | HIRE, the SHOP clerk, moving clerks, and CHEAP IMPROVEMENTS |
| 5 | `adv-moves`, `main` | What the other clerks need exported |
| 6 | this one, `main` | ITEMS, TMs, MOVE TUTOR and TRAINER |
| 7 | this one, `main` | The yard and its garden, the WAILMER PAIL, GARDEN and GARDENER |
| 8 | this one, `main` | The pen, its sign, the HONEY and PEN 1 to 3 |
| 9 | this one, `johto` | Olivine's house, its yard and pen, and Goldenrod's counter |
| 10 | this one, `johto` and then `main` | Clerks and a door to one shared yard for Hoenn's SECRET BASES, in pictures first |
| 11 | this one, both | Closing: guide, changelog, and a long run with both houses |
| 12 | this one, `main` and then `johto` | TMs and MOVE TUTOR without Advance Movesets |
| 13 | this one, `johto` and then `main` | The poster of the LEAGUEs and the JUKEBOX |

Each one has a driver that plays it: buying with and without money, placing,
leaving, coming back, saving and continuing, and each clerk with few and with
many badges. Every map or screen is shown to gpicart in a picture first.
