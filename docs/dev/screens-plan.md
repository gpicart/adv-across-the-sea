# The bag, the team and the summary in the POKéPAD's look: plan

The POKéPAD opens two screens that still look like Emerald's: the pink bag
and the green and purple summary of a Pokémon. This plan gives both the
POKéPAD's look: navy cover, cream paper, red titles, the game's own font.

Status: approved by gpicart on 2026-12-26. All six PRs are built, on the `johto`
branch, as the POKéPAD is. The team was asked for once the other two were in. The rules of [plan.md](plan.md) and of
[pokepad-plan.md](pokepad-plan.md) apply here too.

## What gpicart picked (2026-12-26)

1. **The bag is a list with a card beside it.** Six items on the left, and
   on the right the card of the one under the cursor: its icon, its name,
   how many there are and its whole description. Cards with the description
   always in sight were drawn and turned down, since only three fit a screen.
2. **The summary shows EVs and IVs.** The stats page is one table: the stat,
   its EV and its IV on each row.

## What this plan proposed

These were drawn and sent with the pictures. gpicart has not turned any of
them down.

- **Pockets on the title bar.** Five small tabs, each with its colour. The
  open one is wider and says its name. L and R change the pocket, as today.
- **Three tabs in the summary: INFO, STATS and MOVES**, in place of four
  pages. A card of the Pokémon stays on the left on the three: its picture,
  the item it holds, its name, its level and its gender.
- **INFO**: type, trainer and ID number, nature, held item, ability with its
  description, and where it was met.
- **STATS**: the table of six stats with EV and IV, the nature's raised stat
  in red and its lowered one in blue, an IV of 31 in green, the total of EVs
  and the experience left to the next level.
- **MOVES**: the four moves at once, each with its type, name, PP, power and
  accuracy. A opens the list with a cursor and, under it, the card of the
  chosen move with its description. With adv_split both say whether it is
  physical, special or status.

## What was left to pick

| Question | How it was built |
| --- | --- |
| Contest moves had their own page | It stays, so nothing is lost: right of MOVES the tab reads CONTEST and the same four show their contest category and hearts. |
| Ribbons | Their count on INFO, only when the Pokémon has any. A opens Emerald's own ribbon screen, with that Pokémon alone (`src/PadRibbons.lua`). Not in a battle, where the engine gives the buttons to no other screen. |
| The list of the team | Asked for on 2026-12-26: going through Emerald's blue cards between two pages of the POKéPAD was a jump. See "The team" below. |
| Somebody who wants Emerald's screens back | A row of its own, BAG & SUMMARY (picked 2026-12-26): POKéPAD or CLASSIC. MENU on CLASSIC gives them back too. |

## What the engine has (gen1recomp v0.4.20)

- A screen has its logic in one module and its drawing in a **skin**.
  `ui/game3/screens.lua` picks the skin: `Screens.skin("bag", session)` and
  `Screens.skin("summary", session)`. On this mod's host they are
  `ui/game3/rse/bag_menu.lua` and `ui/game3/rse/summary_menu.lua`, in Kanto
  as well.
- A skin has `draw(Screen)` and `handleInput(input, Screen)`. The bag's
  skin also has `MAX_SHOWN` (8 rows), `actionsForPocket`, `beforeAction`,
  `canGive` and `onShow`.
- The bag's logic stays in `ui/game3/bag_menu.lua`: using, giving, tossing,
  registering, selling, the item PC and the battle. Its state is in plain
  fields: `mode` (`list`, `action`, `move`, `toss`, `toss_confirm`,
  `toss_done`, `message`, `sell`, `deposit`, `deposit_done`, `give`, `use`,
  `flute_wait`), `cursor`, `scroll`, `pocketIdx`, `tossQty`, `_battle`,
  `_location`, `_sell`.
- The summary's logic stays in `ui/game3/summary_menu.lua`: which Pokémon,
  which page, picking a move to forget, moving a move. Emerald's skin has
  four pages and a detail mode for the moves.
- No hook fires on either screen. On this host the type badges are a sheet of
  `rse/summary`, `moveTypes`, and `ui/game3/summary_chrome.lua` has none.
  adv_fairy changes that sheet while the skin's `draw` runs. adv_split and adv_wild read the
  summary's modules too.
- Item icons are files of 24 by 24. `BagChrome.iconImage(id)` loads one.
- EVs and IVs are `mon.evs` and `mon.ivs`, with `hp`, `atk`, `def`, `spa`,
  `spd` and `spe`.

## How it is built

- **Only the drawing changes.** This mod wraps `draw` of the two Emerald
  skins. The engine keeps deciding what A does on an item, what a full bag
  says and which move may be forgotten. No rule of the game is written again.
- **Input changes in two places only.** The bag shows six rows, so
  `MAX_SHOWN` is 6 while this look is on. The summary's list of moves has no
  row to leave, so the cursor skips the engine's.
- **Every state of the engine has a drawing.** A state this mod does not
  know falls back to Emerald's drawing of the whole screen, and a driver
  fails on it. Half of one look over half of the other is never shown.
- **One frame.** `PadFrame` already draws the cover, the paper and the title
  bar for the POKéPAD's pages. The two screens use it.
- **Type badges are the engine's.** MOVES and INFO draw them from its sheet
  (`src/PadTypes.lua`), inside the skin's `draw`, so adv_fairy's Fairy badge shows with no work.
- **No door for other mods yet.** The plan had one, `summary.rows(tab, mon)`,
  for adv_split's category. adv_split already exports the category and its
  mark, and the summary reads them, so the door waits for a mod that needs it.

## The PRs

Each one opens with a picture taken in the game.

| PR | What | Tested by |
| --- | --- | --- |
| 1 | The bag on the map: the five pockets, the list, the card, the menu of an item, tossing with its quantity and its question, moving an item, messages | driver walks every state of the five pockets |
| 2 | The bag everywhere else: in battle, selling in a shop, the item PC, giving from the team, picking a berry. A TM's card shows the move's type, power and accuracy | driver opens each of those places |
| 3 | The summary: the frame, the card of the Pokémon, INFO and STATS. Eggs. Status, shiny and Pokérus marks | driver with a team, an egg and a traded Pokémon |
| 4 | MOVES: the list, the card, moving a move, picking the move to forget when a new one is learned, the summary in battle and in the PC boxes | driver learns a fifth move; run again with adv_fairy and adv_split |
| 5 | Closing: the option, the picks of "What was left to pick", CHANGELOG, docs, a run with every adv_* mod | all drivers of the mod |
| 6 | The team, wherever the engine opens it | driver `padparty` walks every state, alone and with the mods that add to it |

PRs 1 and 3 do not touch the same files and can be coded at the same time.
PR 2 follows 1, PR 4 follows 3, and PR 6 comes after all.

## The team

Picked by gpicart from pictures on 2026-12-26: a card and a list, not six
cards.

- **Left**, the summary's own card (`src/SummaryCard.lua`), in its place, so
  only the right side changes on going in. The cover does not come up again.
- **Right**, a row for each: name, level or the badge of its state, HP and its
  bar. The actions take the place of the rows: what every POKéMON has on the
  left, always in the same order, and its moves of the field on the right
  (picked by gpicart on 2026-12-28).
- **The held item**, icon and name, at the bottom right for the one under the
  cursor. Only where the team is looked at and where an item is given, which
  would take its place: not in battle, not while an item is used, not where
  one is chosen. Never over a picture or beside the names.
- **No CANCEL.** The engine's cursor has a seventh place for it; ours goes
  round the six and B leaves. Where several are chosen, the seventh is READY.
- **The option** is BAG & SUMMARY.

The engine's party menu (`ui/game3/party_menu.lua`) has no skin: this mod
wraps its `show`, `draw`, `handleInput` and `update`. The state is in plain
fields, `mode` first: `list`, `action`, `item_action`, `switch`,
`softboiled`, `use`, `give`, `forget`, `message`, `yesno`, `stat_growth`,
`move_tutor`, `choose`, `choose_multi`, `battle_switch` and `battle_faint`.
`src/PadPartyKeys.lua` lists them; any other is drawn by Emerald's. So are
the lessons, the Pokedude's and Oak's in the first battle, which go by the
frame and point at places of Emerald's drawing. Its small pictures are sprites
of the engine that stay over any drawing, so they are hidden.

## Rules

- Base branch `johto`. Never `main`.
- No picture in the repo. Pictures go to the project's files.
- Functions of up to about 40 lines, one task each.
- Nothing is copied from a ROM into the repo: icons, pictures and texts are
  read from the player's own import at run time.
- A new state of the engine's bag or summary after an engine update makes a
  driver fail. It is never drawn half in each look.
