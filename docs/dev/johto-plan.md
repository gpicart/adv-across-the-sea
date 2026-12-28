# Johto: plan

The third region of A Tale Across the Sea, in the same game, save, team, bag
and passport as Kanto and Hoenn. Kanto is read from the player's own ROM.
Johto cannot be: no Game Boy Advance game has it. It is drawn and written
here, and it asks for no ROM beyond the two the game already needs.

Status: approved by gpicart on 2026-12-25. The rules of [plan.md](plan.md)
apply here too.

**It is made on the branch `johto`**, not on `main` (gpicart, 2026-12-26):
every pull request of this plan goes there, PRs 1 and 2 are already in it, and
the files named below are there. `main` is Kanto and Hoenn, ready to be
released at any moment, and is merged into `johto` now and then.

Later that day gpicart asked for the new screens, Ethan and Lyra in the first
version, without Johto. So `main` has all of `johto`'s code, with the region
closed: `open` in `src/Johto.lua` is false and `main.lua` adds nothing of it.
On `johto` it is true. When Johto is finished, `johto` goes into `main` with
it open, and [johto-changes.md](johto-changes.md) into the changelog.

## What gpicart approved

1. **Maps**: the same places, joined the same way, laid out again by us.
2. **Story**: Crystal's (Silver, Team Rocket, Ho-Oh and Lugia), in our words.
3. **League**: at the Indigo Plateau, with Will, Koga, Bruno, Karen and Lance.
   By boat to Olivine City, or on foot between New Bark Town and Kanto.
4. **Ending**: ATLAS fills in the blank on his map, and Mt. Silver closes the
   three regions.
5. **Music**: the three songs of Johto that Emerald has, others of Emerald's
   and FireRed's that fit, and some written by us.
6. **In**: the Bug-Catching Contest, the Ruins of Alph, Kurt's Balls.
   Later: a radio to carry (docs/dev/radio-plan.md). **Out for now**: Battle
   Tower.

It is built in stretches that can be played one by one, and published whole.

## How big it is

Counted in the Crystal ROM (without its Kanto, link rooms, Battle Tower and
the inside of the S.S. Aqua). Ours will not match it map by map; it is a
measure, not a list to copy.

| Stretch | From, to | Maps | Trainers | Other people and things |
| --- | --- | --- | --- | --- |
| 1 | New Bark Town to Violet City: Falkner | 31 | 15 | 118 |
| 2 | Route 32 to Ilex Forest: Bugsy | 32 | 32 | 100 |
| 3 | Route 34 to Route 37, Goldenrod City: Whitney | 40 | 56 | 191 |
| 4 | Ecruteak, Olivine, Cianwood: Morty, Chuck, Jasmine | 42 | 50 | 132 |
| 5 | Route 42 to Route 45: Pryce, Clair, Team Rocket | 39 | 53 | 155 |
| 6 | Tin Tower, Whirl Islands, Routes 26 and 27, the League | 28 | 12 | 49 |
| 7 | Mt. Silver | 8 | 0 | 14 |
| | | **220** | **218** | **759** |

## Rules

- **Nothing of Crystal in the repository**: no blocks, pictures, lines or
  tables taken from its ROM. Places, names and what happens there are written
  again. Pieces of Emerald and FireRed (trees, water, the POKéMON CENTER) are
  put in by the game, from the player's own imports.
- **Drawn from nothing.** Buildings, people and portraits are ours, as ATLAS
  is. The two of New Bark Town are Ethan and Lyra, after HeartGold and
  SoulSilver (gpicart, 2026-12-26).
- **It is the same game on the three shores** (gpicart, 2026-12-25). Grass,
  paths, trees, flowers and water are those of Kanto's towns, from the
  player's own import. What is different in Johto, such as New Bark Town's
  houses, is drawn by us in the same style.
- **HeartGold and SoulSilver are the model** for where things are and for the
  shape of the special houses. They are looked at, never copied.
- **Pictures first.** Each stretch sends its towns, its portraits and its
  scenes' places before its maps are coded.
- **A place is made for this screen.** It shows 15 by 10 steps, where Crystal
  showed 10 by 9, so towns get more to see and routes are not copied to size.
- **Functions of up to about 40 lines**, data apart from code, a file a place.
- **No region is named outside its rows** (`Regions.lua`, `Shores.lua` and
  the places' own files).

## How it works

**A region with a home-made import.** Everything that reads Kanto asks
`RegionImport` for files and tables: maps, tilesets, people, scripts,
trainers, wild POKéMON. Johto gets an object that answers the same questions
from our own sources, so the rest of the code does not know the difference.

**The sources**, all text or drawings of ours:

- a map is a grid of letters (path, grass, tree, water, wall...) with its
  buildings, doors, people and signs beside it;
- a painter turns the grid into blocks when the game needs that map: Kanto's
  own ones for the ground, and ours where a building is seen. It is quick
  enough to be done again on each visit, so nothing is kept on disk;
- scripts are written with short steps (`say`, `ask`, `give`, `battle`,
  `walk`, `when`), which become the rows the engine runs.

**Numbers.** They are in `Johto.lua`, apart from `Regions.lua`, whose rows are
regions read from a game. Flags are 0x3000 to 0x3FFF, as plan.md reserved, and
trainers 12000 on: past 0x3FFF a script takes a number for a variable.
`RegionRanges.lua` gives each region a stretch of its own for people and
trainers.

**What takes two regions for granted today** and has to take three:

| Where | Today | With Johto |
| --- | --- | --- |
| `RegionChoice.lua` | two cards of 12 tiles; three do not fit | a screen for three |
| `Voyage.lua` `across` | the only other shore | the captain asks where to |
| `Passport.lua`, `PassPages.lua` | a page for each region, 16 badges | room for 24 |
| `Mapmaker*.lua`, `SeaChart.lua`, `MapSheet.lua` | "KANTO & HOENN" | his third region |
| `LegendHunt.lua`, `LegendSpots.lua` | two regions and the Sevii Islands | Johto's |
| `Characters.lua` | four | Ethan and Lyra |
| `main.lua` | Emerald's numbers taken from `rows[1]` | kept apart from the rows |

## Choices this plan makes

- **Arriving.** NEW GAME in New Bark Town, or by boat. As in the other
  regions, the first trip lands near the start of the story, on New Bark's
  shore, where Elm waits (gpicart, 2026-12-25). After three badges the pier is
  Olivine City's, by the lighthouse (gpicart, 2026-12-26).
- **Sailing.** The captain asks where to go. A pier asks for three badges of
  its own region; from a landing he sails to either of the other two. Whoever
  comes by boat finds the opening done: the errand to Mr. Pokemon's house is
  over, and Silver has the POKéMON that beats the player's.
- **On foot.** Route 27, Tohjo Falls and Route 26 end at the gate between
  Kanto's Routes 22 and 23. It opens to whoever has eight badges of either
  region. Until then rocks close the water east of New Bark Town (gpicart,
  2026-12-25).
- **Elm's home** is over his laboratory. Its door is on the landing of the
  stairs outside (gpicart, 2026-12-25).
- **The League.** One Indigo Plateau. Its guard asks which League is being
  challenged, when the player has the badges of both. Each has its own rooms
  and its own HALL OF FAME. Bruno and Lance are in both, with other teams.
- **When it happens.** After Giovanni gives up Team Rocket. If the player has
  not beaten him in Kanto yet, nobody in Johto says that they did.
- **Mt. Silver.** Opens to the CHAMPION of the three regions. RED waits at the
  top; for whoever plays as Red, it is LEAF.
- **One of each legendary.** Raikou, Entei and Suicune can come out in Kanto,
  and Ho-Oh and Lugia at Navel Rock. Once one is caught, the others
  are gone (`src/OneOfEach.lua`); whoever was only beaten may still be caught
  in another region.
- **Moves on the map.** Emerald's: Johto has no WHIRLPOOL. SURF with Jasmine's
  badge crosses the whirlpools.
- **Days.** No event waits for a day of the week. With Advance Day, wild
  POKéMON change at night; without it, both lists are mixed.
- **Levels.** Closer to Kanto's and Hoenn's than to the Game Boy's: the best
  of the eight leaders at 14, 19, 23, 28, 33, 37, 40 and 45, and LANCE's at 58
  (they were 9, 16, 20, 25, 30, 35, 31, 40 and 50). Trainers and wild POKéMON
  of each road go with them, and the trainers' have evolved by then. The rods,
  the legendaries, the gifts and MT. SILVER keep theirs. With another region
  played before, the levels by badges raise them, as in the other two.
  Advance Difficulty names Johto's bosses by the level of their best, so a new
  level here is a new key in its `teams/johto.lua` and `teams/rocket.lua`.
- **Teams** are written for the third generation: natures, abilities, held
  items, and moves of the ROM's own lists.

## Pull requests

| PR | What | Checked by |
| --- | --- | --- |
| 1 | The region with a home-made import: numbers, map grids, painter; New Bark Town, outside | walking all of it inside Emerald; time to paint and memory |
| 2 | Scripts, people, trainers, insides of houses; the checks below. Silver's first battle is on New Bark's road until CHERRYGROVE is there | Elm's laboratory and the first battle with Silver |
| 3 | Stretch 1, with the first wild POKéMON and shops; Silver moves to CHERRYGROVE | from NEW GAME to Falkner's badge |
| 4 | NEW GAME with three cards, Elm's opening, the trio | nine starters in Johto |
| 5 | Ethan and Lyra everywhere they are seen, in the three regions | pictures of each |
| 6 | The boat with three ends | the six crossings, before and after three badges |
| 7 | Passport with 24 badges; Pokedex book of Johto | all combinations of badges |
| 8 | Johto's map page, Fly, the PokeNav | every Fly point |
| 9 | Stretch 2, with the Ruins of Alph and Kurt's Balls | to Bugsy's badge |
| 10 | Stretch 3, with the Bug-Catching Contest | to Whitney's badge |
| 11 | Stretch 4, with the Burned Tower's beasts | to Jasmine's badge |
| 12 | Stretch 5, with the Lake of Rage, the hideout and the Radio Tower | to Clair's badge |
| 13 | Stretch 6, with Ho-Oh and Lugia, and the way to Kanto | the League won |
| 14 | Our music | heard by gpicart before it goes in |
| 15 | ATLAS in Johto, his map of three regions, the last battle | winning and losing |
| 16 | Stretch 7, Mt. Silver | the ending with each character |
| 17 | Our other mods, one PR in each repository | every adv_* mod on, in Johto |
| 18 | Closing: docs, cartridge, the long run through three regions | the bot from each start |

PR 3 brought more than its row: the roads, cities, insides and stories from
Route 29 to PRYCE's badge, which is most of 9 to 12. The MAGNET TRAIN (10) came
later: Saffron City has a station where the two tall houses west of SILPH CO.
were, its PASS is the COPYCAT's, and it only goes to a city the player has been
in on foot. So did the BURNED TOWER's beasts (11): RAIKOU and ENTEI run along
sixteen roads at the same time, at Lv 40, from when they wake up; TODAY says
where who was met is. SUICUNE is not with them, as in Crystal. Kurt's Balls
came later too: the engine takes a new kind of Ball as it does its own
(`src/KurtBalls.lua`). From Route 44 on (12) came later: Route 44 to CLAIR's
badge, and Routes 45 and 46 with the DARK CAVE. Every map follows the plan of
the Game Boy's Johto.

`JOURNEY=johto tools/journey/run.sh` plays Johto by itself, from NEW GAME to
the HALL OF FAME, in about six minutes. The first time it found who and what
shut the player in; `tests/trainer_ways_test.lua` and
`tests/standing_people_test.lua` look for the same in every map.
`JOURNEY=all` goes on by boat to Kanto and to Hoenn, up to the mapmaker's last
battle, in about half an hour. It found that who won Johto's LEAGUE and played
on was taken back to NEW BARK TOWN by the first CONTINUE.

The DARK CAVE's ledges lead from Route 45 to Route 31 and not back, as there:
`tests/hills_test.lua` walks both halves.

MT. MORTAR came after the League: its three mouths on Route 42 lead to a hall
with a waterfall, and that to a maze on three floors, all on Crystal's plan.
It is not dark, as there. KIYO waits at the bottom with his TYROGUE.
`tests/mt_mortar_test.lua` gets from the road to every person, item and way.
So did the floor under the SLOWPOKE WELL (`src/PlaceWellDeep.lua`).

**Goldenrod's GAME CORNER** has its own room now, on Crystal's plan and with
Celadon's furniture (`src/PlaceGoldenrodCorner.lua`, `src/CasinoPieces.lua`):
coins, thirty machines (Emerald's) and Crystal's prizes at Crystal's prices
(`src/CornerPrizes.lua`). The man who teaches three moves on two days of the
week sells their TMs. The green machines at the wall have HeartGold's VOLTORB
FLIP in place of the card flip, and take no coins: `src/VoltorbFlip.lua` has
its rules, eight levels and forty boards.

**Trades with people** (`src/JohtoTrades.lua`): MIKE in Goldenrod's store,
KYLE in Violet, TIM in Olivine and EMY in Blackthorn give Crystal's POKéMON
for Crystal's. The engine does the trade, as with its own people. Crystal's
other three live in Kanto.

**Route 28 and MT. SILVER** (`src/PlaceSilverCave.lua`) are on Crystal's plan,
with its people, items and wild POKéMON; the first hall is dark, as there. The
gate of the LEAGUE has a door to the west now (`src/WestDoor.lua`), and its
guard lets through the CHAMPION of the three regions (`src/SilverPass.lua`).
RED has Crystal's team, from Lv 73 to 81, and says nothing; whoever plays as
him meets LEAF. Who was beaten is back when Johto's LEAGUE is won again. The
credits do not run after it: the ending of the three regions is ATLAS's.

**ATLAS** (15) has two meetings by his story and two by Johto's BADGES, and a
pier in OLIVINE CITY (`src/MapmakerJohto.lua`). gpicart chose one ending, after
the three LEAGUES; a map of two regions that was finished before gets Johto
added on the pier. The sheet has a layout for each number of regions
(`src/SeaLayoutTwo.lua`, `src/SeaLayoutThree.lua`), and none of this is there
while Johto is closed.

**Silver after the LEAGUE** (`src/SilverWeek.lua`) has Crystal's days and
teams. His battle at Kanto's MT. MOON is in the DRAGON'S DEN instead, as that
cave is FireRed's here.

**The passport** (7) shows the three regions while Johto is open, and two
otherwise (`src/PassPages.lua`). Johto's BADGES are drawn in
`src/JohtoBadges.lua`. Its POKéDEX star asks for 249 POKéMON: all 251 but MEW
and CELEBI.

**The POKéDEX** has a book of Johto in Crystal's order (`src/JohtoDex.lua`),
with a golden cover. It is there once the player has been in Johto, or has
seen a POKéMON that is first found there.

**High floors in the caves.** Crystal's caves have floors one climbs to by a
stair. `src/PlateauBlocks.lua` draws them: `u` is the floor (`U` one more up),
`E` the rock around it and `n` the stairs. The ICE PATH takes the Seafoam
Islands' blocks. `tests/drivers/heights.lua` climbs every stair. Routes and
towns stay flat.

**The way to the League** (13) comes in two PRs. The first opens New Bark
Town's sea to the east: a whirlpool closes it until CLAIR's badge. Routes 27
and 26 and the TOHJO FALLS lead from there to the League's gate, whose guard
counts the badges. `tests/league_road_test.lua` walks and swims it all.

The second opens the gate's way north to whoever has Johto's eight badges:
VICTORY ROAD, with Silver at its end, the plateau and the League's CENTER, and
the rooms of WILL, KOGA, BRUNO, KAREN and LANCE. They are fought in a row:
losing begins them all again (`src/OwnLeague.lua`). The HALL OF FAME notes
down Johto's own flag of CHAMPION, never Emerald's, and the player wakes up in
New Bark Town. The gate's way to Route 22 stays closed, and its guard does not
ask yet which League is being challenged. `tests/victory_road_test.lua` and
`tests/own_league_test.lua` check it.

**The WHIRL ISLANDS** (13) are the four caves of Route 41 and what is under
them. Currents close each island but where a whirlpool turns, which the SEA
CHARM calms for good once PRYCE is beaten. LUGIA, at Lv 60, is in the water of
the last hall only for who has the SILVER WING; the DIRECTOR of the RADIO
TOWER gives it to Johto's CHAMPION. Whoever runs from LUGIA finds it there
again. `tests/whirl_islands_test.lua` swims and walks it all.

**The TIN TOWER** (13) has its nine floors on Crystal's plan. Its keeper in
Ecruteak lets in whoever carries the CLEAR BELL. SUICUNE, at Lv 40, waits
inside with RAIKOU and ENTEI, and stays if the player runs; then EUSINE comes.
The way up is shut until the elder gives the RAINBOW WING to Johto's CHAMPION.
From the third floor on there are gaps in the floor, which are hopped one way
only, and higher up red plates that carry the player to one another. HO-OH, at
Lv 60, is on the roof, and is there again for whoever runs from it.
`tests/tin_tower_test.lua` walks it all.

The RUINS OF ALPH are open from Route 36, Route 32 and the lower floors of
Union Cave, where a LAPRAS comes on FRIDAYS. Each of the four chambers has a
picture in sixteen pieces, played on a screen of ours: it is the POKéMON's own
front, from the player's import, cut in stone while the game runs. A picture
that is whole opens the floor to the hall and frees some letters of the UNOWN:
A to K, L to R, S to W, X to Z, and the two signs with all four. Behind each
panel there is a wall with a hint on it; it opens for an ESCAPE ROPE, a WATER
STONE, somebody who knows FLASH, and HO-OH in front of the team. The first
UNOWN takes the player to the RESEARCH CENTER, where the letters are counted;
the twenty-eight are worth three RARE CANDIES. `tests/ruins_test.lua` walks it
all.

There is no radio to carry, so the news of the Radio Tower's takeover
comes from the radio of whoever gives the seventh badge: PRYCE, JASMINE or
CHUCK. PROF. ELM calls about it too, on the PHONE of the POKéPAD.

A stretch may be split in two (places, then story) if it gets too big to
review. PRs 1 to 3 go in order. After 3, PRs 4 to 8 can be written at the same
time, and so can the stretches, two at a time, since each has its own files.
15 needs 13; 16 needs 15.

## Checks

New, in `tools/` and the unit tests, for what no ROM vouches for:

- every door leads somewhere and back; every place, person and item can be
  reached with the moves the player has by then; nobody is left shut in;
- every text fits its box; no line is empty; a developer who has the Crystal
  ROM can also check that no line of ours is one of its lines;
- every trainer has a team that is legal at its level;
- painting is the same twice, and every colour table fits the engine's.

And the story bot plays each stretch from the save of the one before.

## Opening it

This branch has the text that the player reads with the three regions: the
README, the guide, the pages of the cartridges and of the index. Merging it
into `main` opens Johto. Before a Release:

- the lines of `johto-changes.md` go to the CHANGELOG;
- the complete cartridge pins other mods by their Releases: Johto needs new
  ones of Advance Challenge (LEVEL CAP, the bosses) and Advance Day (the
  lights), and their numbers in `cart-template.json`.

## Not known yet

- How long painting a map takes on a phone. Here New Bark Town, 46 by 32 cells
  with what is seen around it, takes 0.1 seconds.
- Whether a song of ours loops well inside a Gen 3 game. The engine takes
  them (`mod.content.music`), and nobody here has tried it there.

Estimate: 30 to 45 hours of work. This is a guess, not a measure; stretch 1
will tell.
