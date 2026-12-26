# Comfort: plan

Small helps for the Gen 3 games on gen1recomp (Ruby, Sapphire, Emerald,
FireRed, LeafGreen). The first one is FREE HM: the moves of the HMs work on
the map without teaching them.

Two parts:

- **adv_comfort** (Advance Comfort), a new mod in its own repository,
  `gpicart/adv-comfort`, with the layout and harness of adv-day: every row
  below. It works alone in the five games.
- **adv_across_the_sea**, here, on the `johto` branch: the COMFORT tile in
  OPTIONS, and FLY from the POKéPAD's MAP.

Status: what goes in was picked by gpicart on 2026-12-26. This plan waits for
approval. Once `adv-comfort` exists, its copy is the one kept up to date.

## What gpicart picked (2026-12-26)

1. A new mod with FREE HM and five comforts of Gleaming Comforts, its twin
   for Gold, Silver and Crystal.
2. A row that doubles the money, and what CASUAL does there.

## The rows

Every value is read when it is used, so a change counts at once. Values are
kept per save, like the other Advance mods.

| Row | Values | Default | What it does |
| --- | --- | --- | --- |
| FREE HM | OFF / ON | OFF | The HM in the bag and its badge are enough |
| REPEL AGAIN | OFF / ON | ON | When a Repel ends, asks to use another one |
| QUICK HEAL | OFF / ON | OFF | The nurse heals at once, with one line |
| AUTOSAVE | OFF / ON | ON | Saves by itself, apart from your save |
| RETRY BOSSES | OFF / ON | OFF | After losing to a boss, asks to try again |
| LOW HP BEEP | SHORT / ALWAYS / OFF | SHORT | The alarm of the red bar lasts 3 seconds |
| DOUBLE MONEY | OFF / ON | OFF | Trainers pay twice as much |
| HALF PRICES | OFF / ON | OFF | Shops charge half |

What changes the game's difficulty starts OFF. The defaults of the first six
are Gleaming Comforts'.

### FREE HM

- Asks for the HM in the bag and the badge of the region the player is in.
  Tales already answers `FieldMoves.hasBadge` by region, Johto too. One HM
  serves the three regions.
- No Pokemon has to be able to learn it. The one shown is the first of the
  party that could, or else the first that is no Egg.
- A on a tree, a rock, a boulder, the water or a waterfall asks as always.
  FLY and FLASH show in every Pokemon's menu. With Tales, A on a visited city
  of MAP flies.
- With the row ON, an HM move can be forgotten like any other. Nobody gets
  stuck: the HM stays in the bag. With the row OFF again, the move has to be
  taught again, as always.
- DIG, TELEPORT, SWEET SCENT, SECRET POWER and the rest still need a Pokemon
  that knows them.

### REPEL AGAIN

After "REPEL's effect wore off", YES or NO to use another one. It offers the
kind used last or, with none left, the weakest in the bag, and names it. With
none in the bag it asks nothing.

### QUICK HEAL

One press: the nurse heals, the jingle plays, and she says one line. Pokerus
is still told. It covers the Centers of the three regions, Johto's included.

### AUTOSAVE

After each change of map and each battle, once the player can walk, the game
is kept in one of two copies of the mod's own, the older one each time.
**The player's save is never written**: only SAVE does that. If the copy is
newer than the save, and of the same game, the title's menu shows AUTOSAVE
under CONTINUE. It keeps nothing where the game does not let one save: the
Battle Frontier, the Trainer Tower, link rooms, the Safari Zone.

### RETRY BOSSES

Leaders, Elite Four, Champions, rivals, the heads of the villain teams, and
Tales' own (ATLAS, Johto's leaders). YES goes back to the moment before the
scene: same tile, HP, PP, bag and money. NO is the game's loss. It never
appears in the Frontier, nor in a battle the story lets one lose.

### LOW HP BEEP

SHORT: three seconds, then quiet until the bar leaves the red and comes back.

### DOUBLE MONEY

What a trainer pays, times two, and the battle's line says the doubled sum.
The AMULET COIN doubles it again. PAY DAY and what one loses stay the same.

### HALF PRICES

CASUAL halves only what the Gleaming mods charge, and not Crystal's shops.
Here the Advance mods' TMs and items are on the shelves of the game's own
shops, and nobody could tell which ones are half. So it is **every shop**,
rounded down, never under 1.

- Selling pays what it always did, so buying and selling earns nothing. The
  one exception is the PREMIER BALL given with ten POKé BALLS, which can
  be sold.
- Mr. EV, Mr. IV and Mrs. Nature (Advance Learning) charge half too. Their
  CHEAP value stays as it is, 100.
- Coins, Battle Points and entrance fees stay the same.

CASUAL's third part, the people who train EVs and IVs, is already in Advance
Learning (TRAINERS, with CHEAP).

## Where it shows

- **Alone**: a COMFORT page in OPTION, right after SPEED.
- **With Tales**: a COMFORT tile. The cover holds ten tiles and all ten are
  taken, so it takes SPEED's place and the four speeds go at its end.
  Without adv_comfort the tile is still SPEED, as today.

## What stays out

- Already in the Advance mods: trade evolutions, last ball, catch chance,
  relearning, TMs that are not used up, EXP. SHARE, a bag without limit.
- Already in the games: gifts to the PC with a full party, running.
- INSTANT TEXT: TEXT SPEED is enough.
- Battle marks (EFFECTIVENESS, STAT TAGS): they belong in adv_battle.

## What the code has (gen1recomp v0.4.20)

- **FREE HM**: the public hook `fieldmove.eligibility` answers who knows a
  move. The games' own scripts (trees, rocks, boulders, waterfalls, DIVE and
  Emerald's SURF) do not ask it: they run `checkpartymove`, answered after
  `ops_a`'s `Ops.dispatch`. Rows: hook `ui.party.submenu`. Forgetting:
  `Pokemon.isHmMove`, which guards both screens that replace a move.
- **REPEL AGAIN**: the `repel_wore_off` event of `step_events.lua`.
- **QUICK HEAL**: the nurse's script in the imported scripts of each game.
- **AUTOSAVE**: no hook in Gen 3's title menus, and there are three (FR/LG,
  Emerald, R/S). The game is written as `Game3:saveGame` builds it, into
  `mod.storage`. CONTINUE reads `SaveData.load`, which answers the copy once.
- **RETRY BOSSES**: the loss is decided in `battle_bridge.lua`, before
  `respawnAtHeal`. The list of bosses comes from adv_difficulty's `isBoss`
  rule, which the mod carries as its own table to work alone.
- **LOW HP BEEP**: the public hook `battle.low_health_alarm`.
- **DOUBLE MONEY**: `Prize.calc` (FR/LG) and `Prize.calcRse`.
- **HALF PRICES**: `shop_menu.lua`'s rows, read by Tales' shop too. For other
  mods, the export `price(n)`.

A prototype, not kept, did CUT in Hoenn, Kanto and Johto, refused it without
the badge, SURF, and FLY from MAP, with one MAGIKARP. The rest is read in the
code and not tried yet: STRENGTH, ROCK SMASH, WATERFALL, DIVE, using FLASH,
forgetting an HM, and every other row.

## Pull requests

| # | Where | What | Tested by |
| --- | --- | --- | --- |
| 1 | adv-comfort | The repository, the page and FREE HM | A driver for each HM in Hoenn, Kanto and Johto, with and without the badge, ON and OFF, and forgetting one; the five games alone |
| 2 | here | The COMFORT tile, FLY from MAP | The options, map and FLY drivers, with and without adv_comfort, Johto open and closed |
| 3 | adv-comfort | REPEL AGAIN, QUICK HEAL, LOW HP BEEP | A driver in each family of games; nurses of the three regions |
| 4 | adv-comfort, adv-moves | DOUBLE MONEY, HALF PRICES, and Mr. EV's family | One battle and one purchase in each family; Tales' shop |
| 5 | adv-comfort | AUTOSAVE | Continue from the copy in the three title menus; the player's save has to stay byte for byte the same |
| 6 | adv-comfort | RETRY BOSSES | Losing to a leader, the rival, a Champion, and a battle that may be lost |
| 7 | all | Closing: everything on at once, the guide, the test folders and the debug menu's rows | The whole set with every Advance mod |

1 goes first. 2 to 6 do not wait for each other. Before AUTOSAVE's row in the
title's menu and RETRY's question, their picture goes to gpicart first.
