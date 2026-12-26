# Every screen in the POKéPAD's look: plan

The POKéPAD, the bag, the team and the summary have one look: navy cover,
cream paper, brass, the game's own font. OPTION, the boxes people talk in,
the shops and the PC still have Emerald's. This plan gives them the
POKéPAD's.

Status: designs picked and plan approved by gpicart on 2026-12-26. PR 1,
the boxes, PR 2, OPTION, PR 3, what it opens, PR 4, buying in a shop,
PRs 5 and 6, the PC and its boxes, PR 7, names and remembering a move, and
PR 8, CONTESTS, the POKéBLOCK CASE and the sign of a place, are done. The
rules of [plan.md](plan.md),
[pokepad-plan.md](pokepad-plan.md) and [screens-plan.md](screens-plan.md)
apply here too. All of it goes to the branch `johto`, never `main`.

## What gpicart picked (2026-12-26)

1. **OPTION opens on a cover of ten tiles**, as the POKéPAD does, and a tile
   opens its page. A list of sections beside their rows was drawn and turned
   down: long values such as GEN 6 REDUCED did not fit.
2. **Boxes are paper with a bronze edge**, the box the bag and the team
   already use for what the game says. A box of navy leather was turned down.

## OPTION

The ten sections, and the rows each one takes, by their ids in the engine:

| Tile | Rows |
| --- | --- |
| SPEED | text, overworld, battle and menu speed |
| SOUND | music and effects volume, mono or stereo, music filter, audio mode |
| SCREEN | menu, bag and summary, text boxes, zoom, tilt, video, layout, shaders, frames per second |
| BUTTONS | controls, button mode; on a phone, its touch rows |
| BATTLE | battle scene, battle style, Advance Battle's three |
| CHALLENGE | Advance Challenge's ten, and this mod's LEVELS |
| DEX | Advance Dex's eight |
| MOVES | Advance Moves' fourteen |
| DAY | Advance Day's four |
| MODS | the mods' manager, event tickets, and any row no section claims |

- **The rows stay the engine's.** `option_rows.lua` builds them with the ones
  other mods add; this mod only says which section a row belongs to. A row it
  does not know goes to the section of its page when it has one of the above,
  and to MODS if not. No row may be lost: a driver compares both lists.
- **A section with no rows leaves its place empty**, as a tile of the POKéPAD
  does. Without Advance Day there is no DAY.
- **On a page**: the name of the section and the ten small icons on the title
  bar, six rows, and at the bottom a line that says what the chosen row does.
  Up and down choose, left and right change the value, L and R go to the
  section beside, B goes back to the cover.
- **Values have a shape**: a switch for ON and OFF, bars for a volume, an
  arrow for a row that opens a screen, words for the rest.
- **A line of help for every row**, ours and those of our other mods, in one
  table here. A row from anybody else's mod shows its section's line.
- The page REGIONS goes away: its rows are in SCREEN and CHALLENGE. Only the
  game's own list, on CLASSIC, still has it.
- OPTION is also opened from the main menu, before a save is loaded. There is
  no map to draw behind it there: that menu is.

## The boxes

Almost every window of the game is drawn by four functions of
`ui/game3/chrome.lua` (`stdFrame`, `fixedStdFrame`, `userFrame` and
`dialogueFrame`). A prototype that changes those four, the arrow that waits
(`promptArrow`) and the cursor (`window.lua`, `cursorPx`) already gave the
look to talking, YES and NO, the menus of the shop and the PC, and the money.

- A row of its own, TEXT BOXES: PAPER, the default, or CLASSIC. FRAME, the
  game's choice among its twenty edges, only counts on CLASSIC.
- A sign keeps its own look where the game has one (`signFrame`).
- Text keeps its place and its size. Only what is under it changes.
- Battles stay as they are. Advance Battle has a screen of its own, and the
  boxes go back to the game's while a battle is on.
- The first menu (CONTINUE, NEW GAME) keeps the game's boxes: no save is open
  yet to say which ones the player wants.

## The PRs

Each one opens with a picture taken in the game.

| PR | What | Tested by |
| --- | --- | --- |
| 1 | The boxes: frames, cursor, waiting arrow, the row TEXT BOXES | driver: talking, YES and NO, long menus, money, a sign, a battle, CLASSIC |
| 2, done | OPTION: cover, pages, switches, bars and lines of help | unit test of the sections; driver changes every kind of row, alone and with every adv_* mod, and compares the rows with the engine's |
| 3, done | What OPTION opens: CONTROLS, MODS and SHADER FX | driver sets and clears a key, turns a mod off and on, walks the three tabs |
| 4, done | Buying in a shop. Selling is the bag's and is done | driver buys one, buys ten, lacks money, has no room; decoration and Kanto's shops |
| 5, done | The PC, but for its boxes: the player's PC, items, mail | driver leaves and takes an item, reads and moves a letter |
| 6, done | POKéMON storage: the box, the card on the left, moving one and several, the items they hold, names and wallpapers | driver walks every mode of the storage |
| 7, done | The keyboard for names, and remembering a move | driver names a POKéMON, a box and the player; learns a move back |
| 8, done | CONTESTS and ribbons, the POKéBLOCK CASE, the sign with the name of a place | driver opens each |
| 9 | Closing: CHANGELOG, guide, a run with every adv_* mod | all drivers of the mod |

PRs 1 and 2 come first and touch different files, so they can be coded at the
same time. PRs 3 to 8 need 1 merged and do not depend on each other.

## Left out

- **Battle**, as said above.
- **Emerald's own POKéDEX.** Advance Pokedex replaces it and has three looks.
- Minigames, link rooms and the credits: seen seldom, and each is a scene of
  its own rather than a menu. Their windows get the paper from PR 1.

## Rules

- Only the drawing changes, and the buttons where a page needs it. The engine
  keeps deciding what a shop sells, what fits and what a key does.
- A state this mod does not know is drawn by the engine, whole, and a driver
  fails on it. Never half of each look.
- CLASSIC always gives the game's screens back: MENU for all, BAG & SUMMARY
  for the screens opened from the POKéPAD, the shops and the PC, TEXT BOXES
  for the boxes. BAG & SUMMARY is renamed SCREENS, since it covers more now.
- Functions of up to about 40 lines, one task each.
- No picture in the repo; nothing copied from a ROM. Icons are drawn for this
  mod and kept as letters, as `src/PadIcons.lua` does.
