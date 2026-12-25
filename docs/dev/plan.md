# Advance: A Tale Across the Sea: plan

Kanto and Hoenn in one game on gen1recomp. You choose where to start, take a
boat to the other region, and finish both Leagues with one team, one bag and
one trainer card. Johto comes later as one big update, the same way. Written
from scratch: no code from Two Shores or Hoennto.

Status: approved by gpicart on 2026-12-25. PRs 1 to 10 are in; what they
left for the others is below the list.

| Name | Where |
| --- | --- |
| Advance: A Tale Across the Sea | title screen, README |
| A Tale Across the Sea | launcher, headings in the repository |
| `adv_across_the_sea`, `gpicart/adv-across-the-sea` | mod id (fixed once saves exist), repository |

## What the player gets (version 1)

- **One game, one save.** It runs on Emerald with Kanto inside. The player
  needs their own Emerald and FireRed (or LeafGreen) ROMs. It gets its own
  cartridge in the launcher; the normal Emerald and FireRed are not touched.
- **NEW GAME asks the region.** That region's own opening plays as always.
- **Starter from three generations**: pick a trio (Kanto, Johto or Hoenn),
  then one of its three. Each region's own rival uses his region's starter,
  the one that beats yours by type.
- **Character**: Red, Leaf, Brendan or May, in either region.
- **The boat**: a captain at Vermilion and Slateport, from the third badge.
  The first trip lands near the other region's start (Pallet, or Route 104
  beside Petalburg). The opening is skipped: a short scene of ours with the
  professor gives what the opening would have given.
- **One of everything**: team, PC, bag, money, Pokedex, options, and one
  trainer card with the 16 badges.
- **By region**: badges, story, rivals and the badges that HMs ask for.
- **Maps**: the town map and Fly show the region you are in. After one League,
  Fly also crosses.
- **A new rival**, our own character, who travels too: takes the starter of
  your trio that loses to yours. Three or four battles in each region, one on
  the boat, and a last one after both Leagues, with a prize.

Emerald's menus, battle screen and text box are used everywhere, so the game
feels like one.

## What was tested before writing this

Throwaway probe on v0.4.20, in the cloud. All 2,484 events of Kanto and the
Sevii Islands (people, signs, scenes, entering a map) were run from the same
state in FireRed and inside Emerald, early in the story and after the League,
and compared. Battles counted as won.

- First run: about 300 events went differently, from a handful of causes.
- After fixing those causes in the probe, the 300 were run again: 290 the
  same and 10 different. The 10: five ask for the National Dex (the two test
  states differed), the Union Room board, one sticker that reads a FireRed
  counter, and three with no visible effect.
- Left out: the link attendants upstairs in Pokemon Centers, which also
  differ. The full list was not run again after the fixes; PR 2 does that.

| Found | Seen as | Fixed in the probe |
| --- | --- | --- |
| Shared little scripts have other numbers in each game | "Put in pocket" step missing after a gift | yes |
| Bag pockets are numbered differently | "Put the COIN CASE in the BERRY POUCH" | yes |
| Standard words have other numbers | Guards ask for the "KEY ITEMS" badge | yes |
| In-game trades read Emerald's list | Wrong or blank Pokemon in trades | yes |
| Ferries and Bill's trip use FireRed map numbers | The trip did not happen | yes |
| Trainer Tower's data is only in FireRed | No battles, no prize | yes |
| Safari Zone follows Hoenn's rules | 500 steps, Hoenn's texts, and it threw you out on Route 12 | yes |
| Vs. Seeker looks trainers up by FireRed number | Nobody wants a rematch | yes |
| Kanto's town map | Error when opened in Kanto | yes |
| Hidden coins at the Game Corner | "Found one ????????" | yes |
| Rival's name | Blue is called BRENDAN | no, PR 4 |
| Credits after Kanto's League | They do not play; you are left outside, able to go on | yes |

Seen working: Lorelei's battle (to its end, lost), the Hall of Fame, a Safari
battle, the slot machine (Emerald's own machine appears), Brock and his badge,
Oak's lab, trainers, wild Pokemon, Fly, save and continue.

Not tested: walking the whole story from start to end, link features, Windows
and Android. Memory was about 75 MB higher after visiting seven maps.

## Rules the code must keep

- Functions of up to about 40 lines, one task each. Files by subject.
- Engine v0.4.20 or later, no upper bound. Never edit the engine.
- Nothing from a ROM in the repository: Kanto is read from the player's own
  FireRed import. If an import is missing, the game says which.
- A region is a row in a table (map names, number offsets, badges, captain,
  landing, professor, trio), so Johto is a new row and its own maps.
- Every number from another game is moved in one place (flags, variables,
  trainers, maps, scripts), so two regions can never write over each other.
- A save made in Kanto, opened without the mod, leaves the player at home in
  Hoenn; with the mod again it goes on where it was. Emerald alone has no such
  map and would stay on a black screen.
- FR/LG block evolutions past #151 before the National Dex; here they are
  always allowed.

## Pull requests

Every PR is tested in the real game before its merge card. The event
comparison becomes a repository tool and runs on each PR that touches Kanto.

| PR | What | Checked by |
| --- | --- | --- |
| 1 | Repository, tools, CI, region table; reading the second import; Kanto's maps, tiles, people | every map opens and looks as in FireRed |
| 2 | Kanto's scripts, texts, flags, trainers, wild Pokemon, music | event comparison, early and late |
| 3 | One save: save, close, continue, whiteout and heal point in both regions; cartridge | cuts and reloads in both regions, memory over a long run |
| 4 | NEW GAME region choice, both openings, rival names | first badge reached in both |
| 5 | Kanto's special places: Safari, Game Corner, Vs. Seeker, trades, Trainer Tower, Sevii, Hall of Fame and credits | each one played |
| 6 | Trainer card with 16 badges; HMs by region; Pokedex; items only one game has | pictures, both bags full |
| 7 | Town map and Fly by region, Fly across | every Fly point |
| 8 | The captain, the boat, arriving with the opening skipped | story goes on to the next badge from every harbour |
| 9 | Three trios and the region rivals' teams | the nine starters |
| 10 | Four characters: walk, run, bike, surf, fish, battle back, card | pictures of each one in each region |
| 11 | Shared rival: art, name, first battles (after gpicart picks a design) | winning and losing |
| 12 | Shared rival: rest of his story, final battle, prize | whole chain with both Leagues |
| 13 | Our other mods (below), one PR in each of their repositories | every adv_* mod on, in both regions |
| 14 | Closing: docs, a long run through both regions | full checklist |

Found while writing PR 1:

- PR 2: a few places have a second layout that a script puts in
  (`native/layouts/alt` of the import); FireRed's spinning floor tiles are not
  in Emerald's list of tiles that push the player.
- Not in any PR: FireRed shows a drawing of some places on entering them (Viridian
  Forest, Safari Zone, Power Plant...). Emerald has none, so Kanto shows none.
- Shade and fog are drawn by Emerald's own weather, a little brighter than
  FireRed's: kept, like its menus and battles.
- Kanto's tiles and people are read on the main thread: the engine's worker
  takes the running game's import only. Whether it is felt on a slow phone
  is not measured.

Found while writing PR 2 (`tools/events.sh`, 2,485 events; the ones it knows
to differ are in `KNOWN` of `tools/events_compare.py`):

- Flags are moved by 0x2000, not by a large number: Emerald's script for
  hidden items carries the flag in a 16-bit variable, where 0x4000 and up name
  variables. Johto's fit at 0x3000.
- Link rooms stay closed, as the engine closes them for any mod like this.
- Not in any PR: talking to every trainer again after winning, and the story
  walked from start to end by a person.

Found while writing PR 3 (`saves.lua`, `without.lua`, `cart.lua` and
`memory.lua` in the drivers):

- Whoever rested in Kanto wakes up as in FireRed, in front of the nurse or of
  Mom, who talks. The money lost is counted as Emerald does, in both regions.
- PR 8: until the player rests in the new region, losing there takes them
  back to the other one. The arrival has to set the first place to rest.
- Memory: about 25 MB over Emerald alone at the start of a game; going round
  105 maps of both regions, it stops growing after the first lap.
- The cartridge had no picture on its label then; it has since the end of the
  plan (`tools/label/`).

Found while writing PR 4 (`opening.lua` in the drivers plays each region from
NEW GAME to its first badge):

- Oak's speech is the engine's own scene with the pictures of the import. Its
  first pages teach FireRed's help screen, which Emerald has not got: skipped.
- PR 8: whoever starts in Hoenn has not named Kanto's rival. He is BLUE until
  the arrival asks for his name, if it does.
- PR 10: Oak shows Red or Leaf, and then Brendan or May walks.

Found while writing PR 5 (`safari.lua`, `corner.lua`, `seeker.lua`,
`tower.lua` and `league.lua` in the drivers play each place):

- The trainers of the Trainer Tower said "(missing text)", in the engine's own
  FireRed too: their words are written in memory while the game runs. Here they
  speak.
- The engine enters a map twice when one of its tasks ends another, as the
  Trainer Tower's clock does. Here such a task ends in its turn.
- Also in FireRed, and left so: before a battle of the Trainer Tower, the name
  of the trainer is not said.
- PR 6: there are two COIN CASEs, one a region, and Kanto's Game Corner looks
  at whether its own was given. One case for both is to be thought there.
- Kanto's credits show Red or Leaf running, also to who plays as Brendan or May:
  FireRed has large drawings of no others.
- A game closed inside the Safari Zone goes on at its entrance, as in FireRed.

Found while writing PR 7 (`fly.lua` and `map.lua` in the drivers):

- gpicart picked Emerald's map screen with Kanto's own map, not FireRed's
  screens.
- As in FireRed, Fly does not go between Kanto and the Sevii Islands, nor from
  one page of the islands to another, until a League is won.
- Fly goes to a region only after the player has been there: the first trip is
  the boat's (PR 8).
- The PokeNav has small plans of Hoenn's towns; FireRed has none, so Kanto's
  squares tell their caves and towers instead.
- Emerald's Pokedex looks for wild Pokemon in Hoenn only: from Kanto it still
  shows Hoenn's map, without the player on it.
- PR 6: the badge that lets the player use Fly is still Emerald's.

Found while writing PR 10 (`characters.lua` in the drivers plays the four):

- Who the player is goes in the save beside the game's own `gender`, which
  still decides the texts, the house in Littleroot and the rival there: for
  Red she is May, for Leaf he is Brendan. Kanto's is always Blue.
- Emerald has the pictures and the backs of Red and Leaf, from its link
  battles, so those are used instead of FireRed's.
- What no game has drawn is painted when it is asked for, with pieces of the
  player's own imports: Red and Leaf doing tricks on the bicycle, diving and
  watering; Brendan and May with the Vs. Seeker, for PR 5.
- Emerald's ending has large drawings of Brendan and May on their bicycles,
  and nobody has drawn Red or Leaf so: there it shows the one of their gender.
- A save made before this PR has no choice in it: Brendan or May, as it was.

Found while writing PR 8 (`boat.lua` in the drivers takes the boat both ways,
as a boy and as a girl, and as a boy goes on to the first badge):

- gpicart decided that the captain and the boat stay where they landed, so the
  way back is open from the start; only the piers ask for three badges.
- What an opening leaves in the save was read from a game played with
  `opening.lua`, before and after; it is `after` in `src/Shores.lua`.
- Hoenn takes whoever comes from Kanto for its own: Mom is in Littleroot too,
  and Norman calls the player his child. Not changed; to be decided with gpicart.
- PR 13: the levels of the second region (below) are not touched yet.

Found while writing PR 9 (`starters.lua` in the drivers takes each of the nine
in both regions, up to the rival's first battle):

- gpicart chose the design: one screen with the three regions, for the trio
  only. Which of the three is still chosen on Oak's table or in Birch's bag;
  only the arrival by boat asks for both on the screen.
- The rivals' teams needed nothing: both games choose them by a variable that
  holds the type, so any trio works. The second region's is written with the
  POKéMON that is taken there.
- Oak's three balls and his lines are changed in the scripts, found by what
  they do; FireRed and LeafGreen need no table of their own. In Hoenn three
  lines name the starter, all of a man in Petalburg's Pokemon Center.
- The choice is kept in the mod's part of the save, a trio for each region.
  A save from before has none, and is read as the game's own trio.
- PR 11: the new rival's starter comes from `exports.trio` and the same
  variable: the type that loses to the player's.

Found while writing PR 14 (`tools/journey/run.sh`, the long run: one game from
NEW GAME through both regions to the mapmaker's last battle, with all our other
mods installed; once from Hoenn and once from Kanto):

- A game saved in Kanto had no CONTINUE on the title: the title asks if the map
  exists before `game.ready`. The maps' prefixes are now given while loading.
- The hidden stairs of Celadon's Game Corner did not lead down. A tile changed
  by a script takes its behaviour from `core.game3.scripting.collision`, a table
  apart from the one that walking uses: `RegionFloor.wrapCells`.
- Boulders did not move in Kanto, so nobody could reach its League. STRENGTH's
  flag has to be Emerald's (`sharedFlags`, with FLASH's and the flutes'), and
  the engine knows trees, rocks and boulders by Emerald's pictures:
  `RegionFloor.wrapObstacles`.
- A boulder over a hole keeps, as its kind of trainer, the flag of the one that
  appears on the floor below: it is Kanto's number too (`RegionPeople.lua`).
- Whoever came to Kanto with Hoenn's NATIONAL DEX found its League shut for
  ever: FireRed's guard, OAK and CELIO read that Pokedex as "already CHAMPION
  here". Kanto's scripts now ask whether OAK gave it
  (`RegionSpecials.nationalDex`); the Pokedex itself is still one.
- Pictures numbered from 20000 are Advance Wild's legendaries. Ours stay below:
  the mapmaker is 19900 and the painted walks start at 19000.
- ATLAS could be walked past in Hoenn. He now stands where everybody goes by.
- Not ours: with Advance Movesets, Wally's RALTS has more than GROWL, and now
  and then his ZIGZAGOON beats it before the ball. The story goes on the same.

Found while writing PR 12 (`finale.lua` in the drivers plays it to the end, on
both sides, winning and losing):

- The later meetings do not go on with PR 11's count: each has a variable of
  its own and waits by the BADGES of its region (`MapmakerRoad.lua`), because
  the regions can be played in any order. `MapmakerVoyage:refresh` works them
  out before each map.
- His late party grows with its level, and the level is the place's or the
  player's best, whichever is higher. TYRANITAR's SAND STREAM counts as
  calling for the weather, and a weather that the player brings is changed back.
- `SeaDeck.lua` is a map of our own: the S.S. ANNE's deck with the pier taken
  out. Nobody walks or saves on it, so it needs no exits.
- `SeaChart.lua` reads the shape of both regions from the maps of the player's
  own imports and draws the rest. JOHTO is a blank to the west of KANTO.
- Added when gpicart asked what the map was for: it is a KEY ITEM (`MapItem.lua`,
  number 950, which must never change) with the legendary POKéMON marked.
  `LegendSpots.lua` is the list, `LegendHunt.lua` says how each one is now and
  `LegendMarks.lua` draws it. The event islands are not on it: no ticket is
  given out in either region without another mod.
- The prize is shiny with 31 in each IV: `PerfectGift.lua` changes the next
  POKéMON that `givemon` makes.
- The party of the last battle, the rematch and the prize go by the region of
  the pier they leave from.

Found while writing PR 11 (`rival.lua` in the drivers meets him everywhere,
from both regions, winning and losing):

- gpicart picked the mapmaker among three designs. He is drawn by hand, a
  letter a pixel, in `src/MapmakerArt.lua`; a change of the drawing is a change
  of the letters. His name, ATLAS, is gpicart's pick: it is `NAME` in
  `src/Mapmaker.lua`, the one place where his words, his cells and his teams are.
- He is met on Route 2 or Route 104, again on Route 4 or in Slateport City,
  and beside the boat on the first trip, where he shows the region's map. One
  variable counts how far his story is, for both regions: whoever crosses
  before the second meeting does not find it waiting later.
- His battles are started with what FireRed's first rival asks for, so losing
  heals the team and the story goes on.
- gpicart asked for two POKéMON at the least in the first battle, and three on
  HARD and ULTRA. The rows with `from` read Advance Difficulty's option when
  the battle starts; a battle of his has 2/3/3 and then 3/4/5.
  "I want him to have a pro team", by the type of the player's first, and with
  POKéMON of JOHTO because he travels: a party for rain, one for sun and one
  for sand (`MapmakerParties.lua`, with the six that PR 12 ends with).
  `MapmakerWeather.lua` makes him call for it first and again when it passes,
  bringing back who can, unless the player's hardest hit would be too much.
  It knows moves that call, not SAND STREAM: PR 12 adds that for TYRANITAR.
- His battles are the trainers from 15001, of Emerald's class
  `TRAINER_CLASS_RIVAL`, so Advance Difficulty and Advance Scaling take him for
  a boss with nothing to add: seen in the long run.
- PR 12 goes on from stage 2 (`CROSSED`).

Found while writing PR 6 (`passport.lua`, `bag.lua`, `lessons.lua`, `dex.lua`
and `advdex.lua` in the drivers):

- gpicart picked the passport among three trainer cards, and Advance Pokedex
  for the Pokedex. It is changed in its own repository, so that there is one
  copy; Emerald's, with both regions, is what SELECT opens and what there is
  without it.
- PR 13: the cartridge has to pin Advance Pokedex, and `tools/release.py` only
  takes this repository's mods today.
- The badges' work in battle (stronger Pokemon, traded ones that obey) is kept
  in both regions; only the moves outside battle ask for the region's own.
- The engine keeps one place for a roaming Pokemon: Hoenn's Latias or Latios
  and Kanto's beast took each other's. Solved: see the roaming Pokemon below.
- Teachy TV's lessons on TMs and on SELECT need FireRed's TM CASE, which nobody
  gives here, so they are not on its list.

Found while writing PR 13's part of adv-dex and adv-day (`regions.lua` in the
drivers here, `sea.lua` and `ADV_REGION=kanto` in theirs):

- What they ask is `exports.regions()` (`src/RegionRows.lua`), the player's
  region first. adv-dex wraps it in one file (`shared/Regions.lua`), where any
  other game is one region, its own.
- Kanto's maps and Emerald's share their numbers ("group:number"), so a mod
  that keeps something by them must tell the two apart.
- With WILD on NATIONAL, Hoenn's maps lose Kanto's 151 and Kanto's maps lose
  Hoenn's species; Johto's stay in both, until it is a region. One save still
  reaches 386.
- The events' tickets are given once: the Mystic Ticket in Vermilion, the
  Eon and Aurora Tickets in Lilycove.
- adv_evos did need something (Celadon already sells four of the stones), and
  so did the Pokedex's other models, which Kanto's leaders did not give.
  adv_shiny needed nothing.
- Raikou, Entei and Suicune do not roam one after the other in Kanto: the
  engine sends them along Hoenn's routes. Solved: see below.

Found while writing the levels and the roaming Pokemon (`roamers.lua` in the
drivers, and `boat.lua` with adv_scaling installed too):

- Both options are turned on by the professor's scene of the first arrival,
  whatever they were before; he says so only when something changed.
- adv_scaling is an optional dependency, like adv_pokedex, until both have a
  Release: the cartridge has to pin it too.
- Each region has its own roaming Pokemon (`src/RegionRoamers.lua`). Kanto's
  follows FireRed's rules, except its bug that loses most of the beast's IVs.
- With adv_wild, Kanto's three beasts come out one after the other here too.

PRs 1 to 4 go in order. After 4, PRs 5, 6, 7, 9 and 10 can be written at the
same time; 8 after 7; 11 and 12 after 8 and 9.

Estimate: 15 to 20 hours of work. This is a guess, not a measure.

## Our other mods

They pick things by game today, and here the game is always Emerald. Each one
must ask adv_across_the_sea which region you are in, and behave as today without it.
Read from each repository's main, not run yet.

| Mod | What it needs |
| --- | --- |
| adv_wild | Done: its tables by region, not by game, without the Pokemon and legendaries of the region you can travel to |
| adv_pokedex | Done with PR 6: a book for each region, and WHERE by region |
| adv_dexnav | Done: the areas of both regions already worked; Kanto's rocks did not |
| adv_difficulty | Kanto's leaders by their new numbers; progress counted over both regions |
| adv_exp | LEVEL CAP: a level 60 team that lands with no badges would be capped at 15; start from the team's level |
| adv_scaling | The shared rival counts as a boss |
| adv_moves and its parts | Kanto's TMs and tutors |
| adv_day | Done: night lights on Kanto's tiles |
| adv_debug | Done: a page to travel, warp by region, and see and change each one's badges and League |
| adv_evos | Done: each region's store sells what it lacks |
| adv_shiny | Nothing: it works in both |

adv_moves is still being split; nothing here waits for it until PR 13.

## Levels

The second region starts with a team that is far ahead. The mod solves it by
itself, without needing another one:

- The badges of the other regions add up to the region's points (a League won
  counts 9). `src/BadgeLevels.lua` has the level that its first trainers and
  its League are with those points, and everything else goes in between.
  Nobody ever goes down, and without badges from elsewhere the levels are the
  game's. Past 9 points they stay at the last row until Johto adds more.
- `src/RegionLevels.lua` applies it to trainers, who evolve and learn on the
  way, and to wild Pokemon, which only go up. ATLAS has a rule of his own.
  Roaming Pokemon and the battle facilities keep theirs.
- OPTIONS > REGIONS > LEVELS: BY BADGES (from the start) or ORIGINAL, kept in
  each save. ATLAS has no option: he is always there.
- With adv_scaling that mod says the levels, and the page is not shown. Its
  options are off by default: on the first arrival the mod sets LEVEL SCALING
  to ALL and WILD SCALING to ON, says so, and the player can change them.

## Later: Johto

A third row in the region table: our own maps, drawings and dialogue (the New
Bark prototype already walks), in the same save, bag and card. No Crystal ROM
needed. Crystal's text could be an optional extra.

## Left open

- Starting from the FireRed look instead of Emerald's menus: not planned.
- Publishing: never without gpicart's OK, and after adv_scaling is out.
