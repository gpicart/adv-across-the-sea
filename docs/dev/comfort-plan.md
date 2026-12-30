# Comfort: plan

Small helps on the way, as rows of OPTIONS. The first one is FREE HM: the moves
of the HMs work on the map without teaching them.

Status: approved by gpicart on 2026-12-26. All of it is written.

## What gpicart picked (2026-12-26)

1. FREE HM and five comforts of Gleaming Comforts, the mod for Gold, Silver and
   Crystal.
2. A row that doubles the money, and what CASUAL does there.
3. All of it is part of this mod, not a mod of its own. So it works in A Tale
   Across the Sea, in its three regions, and not in the five games alone.

## The rows

Every value is read when it is used, so a change counts at once. Values are
kept per save, like the other options.

| Row | Values | Default | What it does |
| --- | --- | --- | --- |
| FREE HM | OFF / ON | ON | The HM in the bag and its badge are enough |
| REPEL AGAIN | OFF / ON | ON | When a Repel ends, asks to use another one |
| QUICK HEAL | OFF / ON | OFF | The nurse heals at once, with one line |
| AUTOSAVE | OFF / ON | ON | Saves by itself, apart from your save |
| RETRY BOSSES | OFF / ON | OFF | After losing to a boss, asks to try again |
| LOW HP BEEP | SHORT / ALWAYS / OFF | SHORT | The alarm of the red bar lasts 3 seconds |
| DOUBLE MONEY | OFF / ON | OFF | Trainers pay twice as much |
| HALF PRICES | OFF / ON | OFF | Shops charge half |
| CHEAP IMPROVEMENTS | OFF / ON | OFF | The clerks of the player's houses cost ¥100 ([house-plan.md](house-plan.md)) |

What changes the game's difficulty starts OFF. The defaults of the first six
are Gleaming Comforts', but for FREE HM, which gpicart turned ON on 2026-12-27.
A save where nobody touched a row takes its default, whatever it was before.

### FREE HM

- Asks for the HM in the bag and the badge of the region the player is in.
  `FieldMoves.hasBadge` already answers by region, Johto too. One HM serves the
  three regions.
- No Pokemon has to be able to learn it. The one shown is the first of the
  party that could learn it, or else the first that is no Egg.
- A on a tree, a rock, a boulder, the water or a waterfall asks as always.
  A on a visited city of the POKéPAD's MAP flies.
- FLY and FLASH show in the menu of whoever could learn them, or of the first
  that is no Egg when nobody could (gpicart, 2026-12-30; before, in every
  Pokemon's). FLY only with MENU on CLASSIC, whose map does not fly; FLASH
  only where it is dark, for the menu is the one place to use it.
- An HM move can be forgotten like any other, with the row ON or OFF and with
  or without the HM (gpicart, 2026-12-28; before, only with ON and the HM in
  the bag). Nobody gets stuck: an HM never leaves the bag and can teach its
  move again.
- DIG, TELEPORT, SWEET SCENT, SECRET POWER and the rest still need a Pokemon
  that knows them.

### REPEL AGAIN

After "REPEL's effect wore off", YES or NO to use another one. It offers the
kind used last or, with none left, the weakest in the bag, and names it. With
none in the bag it asks nothing.

### QUICK HEAL

One press: the nurse heals, the jingle plays, and she says one line. Emerald's
still tells once of the Pokerus. It covers the Centers of the three regions,
Johto's included.

### AUTOSAVE

After each change of map and each battle, once the player can walk, the game
is kept in a copy of the mod's own. The engine's storage keeps the one before
until the new one is whole on the disk, so a second copy was not needed.
**The player's save is never written**: only SAVE does that. If the copy is
newer than the save, and of the same game, the title's menu shows AUTOSAVE
under CONTINUE, with the place and the time played. Without a save it is
offered too: that is how a new game is not lost before its first SAVE.
It keeps nothing where the game does not let one save: the Battle Frontier,
the Trainer Tower, link rooms, the Safari Zone.

### RETRY BOSSES

Leaders, Elite Four, Champions, rivals and the heads of the villain teams, in
the three regions. YES goes back to the moment before the scene: same tile, HP,
PP, bag and money. Where the scene starts with a step it is the tile before, or
one could walk on past a rival who bars the way. ATLAS is not one of them:
after losing to him the player stays there, with the party healed. NO is the game's loss. It never appears in the Frontier,
nor in a battle the story lets one lose.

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
  one exception is the PREMIER BALL given with every ten Balls
  (`src/PremierGift.lua`), which can be sold. That is why PREMIER BALLS
  themselves bring none.
- Mr. EV, Mr. IV and Mrs. Nature (Advance Learning) charge half too. Their
  CHEAP value stays as it is, 100.
- Coins, Battle Points and entrance fees stay the same.

CASUAL's third part, the people who train EVs and IVs, is already in Advance
Learning (TRAINERS, with CHEAP).

## Where it shows

A COMFORT tile in OPTIONS. The cover holds ten tiles and all ten are taken, so
it takes SPEED's place and the four speeds go at its end. On the game's own
OPTION it is a page, COMFORT.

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
- **QUICK HEAL**: the one script that all the nurses of a game call, by its
  address: `Ops.dispatch` sends the `call` to a short one of ours.
- **AUTOSAVE**: no hook in Emerald's title menu. The game is written as
  `Game3:saveGame` builds it, into `mod.storage`. CONTINUE reads
  `SaveData.load`, which answers the copy once. When it may save is
  `Game3:quickSaveAllowed`, which asks whether START would offer SAVE.
- **RETRY BOSSES**: the moment is what SAVE would write when a script of the
  map starts (`Space.startScript`, `Space.runOnFrame`), without the boxes. What
  the battle says of the loss waits while it asks, and YES continues from that
  moment as from a save. Bosses go by the name of their class, which is the
  same in every region.
- **LOW HP BEEP**: the public hook `battle.low_health_alarm`.
- **DOUBLE MONEY**: `Prize.calcRse`, and `Prize.calc` in Kanto if it is asked there.
- **HALF PRICES**: `shop_menu.lua`'s rows, read by `PadShop.lua` too. For other
  mods, the export `price(n)`.

## Pull requests

| # | What | Tested by |
| --- | --- | --- |
| 1 | FREE HM, the COMFORT tile, FLY from MAP | `tests/drivers/free_hm.lua`: each HM in Hoenn, Kanto and Johto, with OFF, without the badge and with both; forgetting one |
| 2 | REPEL AGAIN, QUICK HEAL, LOW HP BEEP | A driver with the nurses of the three regions |
| 3 | DOUBLE MONEY, HALF PRICES, and Mr. EV's family (adv-moves) | A battle and a purchase in each region |
| 4 | AUTOSAVE | Continue from the copy; the player's save has to stay byte for byte the same |
| 5 | RETRY BOSSES | Losing to a leader, the rival, a Champion, and a battle that may be lost |
| 6 | Closing: everything on at once, the guide, the test folders | The whole set with every Advance mod |

2 to 5 do not wait for each other. Before AUTOSAVE's row in the title's menu and
RETRY's question, their picture goes to gpicart first.
