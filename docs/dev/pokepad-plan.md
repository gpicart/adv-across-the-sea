# The POKéPAD: plan

The POKéPAD is a travel organizer: one device for Kanto, Hoenn and Johto. It opens with START, in place of the
list of rows, and it holds everything START holds today plus a phone and a
page of what is on today.

Status: approved by gpicart on 2026-12-26. PRs 1 to 7 are coded. It is built on
the `johto` branch, as Johto is, and reaches `main` with it. The rules of
[plan.md](plan.md) apply here too.

## What gpicart approved

1. **One device, the same on the three shores.** Not the PokéNav in Hoenn
   and something else in the other two.
2. **It replaces the START menu.** START opens the POKéPAD.
3. **A travel organizer**, wide like the screen: navy cover with brass
   corners, as the passport, and twelve tiles in two rows of six, each with its
   name under it. A compass and a flip phone were drawn and turned down.
   Its name in the game is the POKéPAD.
4. **Full-colour icons and the game's own font.**
5. **Calls as in Crystal.** The phone rings and the caller talks in the text
   box. Nothing to answer. The box has a tab with the caller's name and no
   phone icon.
6. **A contact's card shows the contact**, not a phone: the battle picture
   where there is one.
7. **TODAY lists the three regions together.**
8. **Many contacts in Kanto and Johto, as in Hoenn**: the mother, the
   professor, ATLAS and dozens of trainers who want a rematch in each region.
   A list of six to eight trainers was turned down.
9. **People with no battle picture are seen at home** in their card, on a
   piece of their real map.

## The twelve tiles

| Tile | Opens | There from |
| --- | --- | --- |
| POKéDEX | The Pokédex, as today | The Pokédex is given |
| POKéMON | The party | The first POKéMON |
| BAG | The bag | The start |
| BOX | The stored POKéMON | The first POKéMON |
| DEXNAV | adv_dex's DexNav | adv_dex is installed and its row would show |
| RADIO | What is on the air | It is given |
| PHONE | The contacts | The first number |
| PASSPORT | The passport | The start |
| SAVE | Saving | The start |
| MAP | The map of the three regions | The start |
| TODAY | The day's events | The start |
| OPTIONS | Text speed, sound and rules | The start |

A tile that is not there yet leaves its place empty, so the others never
move and the hand learns where each one is.

The top bar says the region, the weekday and the time. The bottom line says
what the tile under the cursor is for, or the news of the phone.

## What the engine has (gen1recomp v0.4.20)

- START is `ui/game3/start_menu`: a list `ENTRIES` of `{id, label,
  onSelect}`, its `kind` (normal, safari, union and the Battle Frontier's),
  `move`, `confirm`, `draw`. Mods add rows with the hook
  `ui.start_menu.items`.
- Emerald has calls already: `core/game3/rse/match_call` counts steps, picks
  a trainer and starts the call (`tryStartMatchCall`, `startCall`), and the
  PokéNav lists who can be called. It knows only Hoenn's maps and trainers.
- The clock is Emerald's (`core/game3/rtc`), so the three regions share the
  weekday and the time.
- The map of the three regions and the passport are this mod's own screens.

## How it is built

- **The rows stay the truth.** The POKéPAD reads the same `ENTRIES` START
  builds, after the other mods' hooks, and draws them as tiles. Choosing a
  tile runs the row's own `onSelect`. A game rule that hides a row hides its
  tile.
- **Rows it does not know** (another mod's) get a plain tile with the row's
  label, on the second page. Nothing another mod adds is lost.
- **Safari Zone, Battle Frontier, link rooms and the catching lesson** keep
  their own short lists, drawn inside the same cover as a list, not as tiles:
  they have three to six rows and some are words ("RETIRE", "REST").
- **As fast as START.** No opening animation longer than the menu's own
  sound. The cursor is where it was left.
- **An option row, MENU: POKéPAD or CLASSIC**, in case someone wants the
  list back.
- **Hoenn's calls go through the same box.** Emerald's Match Call keeps
  choosing who calls and what is said; only the box changes. Its trainers are
  the Hoenn page of PHONE.
- **Kanto's and Johto's calls are ours**: a table of who calls, when (a flag,
  a badge count, a day), where it may ring (outside, as in Emerald) and the
  lines, written by us. One call at a time, with a gap of steps shared by
  all of them.
- **TODAY is a list other code adds to**: each event gives its region, its
  days, its hours and one line. The mod fills it for its own regions; other
  mods may add theirs through an export.

## What PR 1 settled

- The engine's menu stays open underneath and keeps the cursor
  (`StartMenu.cursor` is the row's number), so `confirm`, the question of EXIT
  and other mods' code go on as they were. `src/Pokepad.lua` changes its
  `draw`, `update` and `handleInput` when it opens and puts them back before
  the next time.
- **BOX has MAP's old place** (gpicart, 2026-12-26), MAP is before TODAY.
  RADIO and OPTIONS are the sixth column (gpicart, 2026-12-27): the other ten
  stayed in their order. The second page has five columns, as OPTIONS'. BOX opens the stored POKéMON anywhere, healed as in a PC. Not while `frontier.challengeStatus` is set,
  since the team is then a copy that the real one replaces.
- **A second page** holds the rows that are not on the first: other mods',
  and then MODS and EXIT, always the last. L and R turn it, and so does going past the
  last column.
- **EXIT's question** is asked on the bottom line.
- **The POKéNAV had the PHONE's place** until PR 3; now it is on the second
  page, for its map and ribbons. With it adv_dexnav moves DEXNAV inside the
  POKéNAV, so in Hoenn that tile went away until PR 7.
- **MAP is there already**, with the same screen as the TOWN MAP. TODAY is
  an empty place until its PR.
- **The time** is the one the rest of the mod goes by: Advance Day's hour when
  it is there, or the real one, with the real weekday, as Johto's events do.
- **MENU** is on the page REGIONS of OPTIONS.

## What PR 2 settled

- **The short lists are in `src/PadPlaces.lua`**, by the engine's name for
  each one: safari, pyramid, pike, multi_partner, link and union. A list that
  is not there stays the engine's. The rows keep the names and the colours of
  the tiles; seven fit, and longer ones move with the cursor.
- **Each place has a postcard** (`src/PadPictures.lua`, painted by
  `src/PadPostcard.lua`), picked by gpicart. What the engine said in a small
  window is under it: the Safari Zone's BALLS and steps, in Hoenn too, and the
  floor of the Battle Pyramid, which is lit in the picture.
- **Devon's lesson**, about the POKéNAV, had the tiles too. It is gone with a
  POKéPAD: see what PR 7 settled.
- **Saving** (`src/PadSave.lua`) is the engine's menu with our drawing: the
  photo, the place, badges, POKéDEX and time, its questions on two lines, and a
  stamp. The Battle Frontier's and the Union Room's saving look the same.
- **What the screens share is in `src/PadFrame.lua`**: the cover coming up, the
  bar on top, the line of words and the questions.
- **With MENU on CLASSIC** all of it is the engine's.

## What PR 3 settled

- **Who can be called is `src/PhoneContacts.lua`**, a row for each person with
  an id ("kanto.mom"), a picture and what they say. `hasNumber(id)` tells
  whether the player has them. Kanto's and Johto's have the mother, the
  professor and ATLAS so far; the trainers come with PRs 5 and 8. What they
  say is in `src/PhoneWords.lua`, chosen by badges, POKéDEX and where ATLAS
  waits.
- **Hoenn's page is Emerald's own list** (`src/PhoneHoenn.lua`): the same
  people, in the same order, with Emerald's words.
- **A person with no battle picture is seen at home**: `src/PhoneScene.lua`
  paints a piece of their real map with them in it. Picked by gpicart. Oak and
  Birch have the picture of their opening speech.
- **The marks**: red when someone has something the player has not heard,
  green when a trainer wants another battle.
- **A region has a page once the player has a number there**, and the PHONE's
  tile is there from the first number in any of them.
- **Where Emerald allows no call**, indoors, the PHONE opens and says that a
  call can't be made from there.

Later, with the 85 trainers that Kanto had then and up to 64 in Hoenn, one
list was too long, and gpicart picked tabs over folders and over titles in one
list:

- **A region's page has three tabs** (`src/PhoneTabs.lua`): PEOPLE, those of
  the story; BATTLE, who waits for one (green) and who will ask for one when
  called (orange); and ROADS, the trainers by the place they are in. A contact
  with a `road` is a trainer, and one without it is of the story.
- **Left and right go to the tab beside, L and R to another region**, and B
  closes an open road before it leaves.
- **A road's picture** is a piece of its map with its trainers on it, where
  most of them are together (`PhoneScene.middle`).

## What PR 4 settled

- **The engine's window stays** (`rse/pokenav/call_window`): it is on the
  screens' pile and tells who waits when it closes. `src/CallBox.lua` changes
  what it does in a frame and how it looks, so every call of Emerald goes
  through our box with no list of them.
- **Emerald's texts lose their first and last page** ("Beep!" and "Click!")
  **and the caller's name before the words**, which goes to the tab. Its
  trainers' names come from the engine.
- **Two rings**, a little over two seconds; A or B goes on to the words.
- **When**: at the end of a step, where Emerald lets its own ring (towns,
  cities, routes and the sea), and after 300 steps with no call. A save that
  was just opened starts that count again. Ours are asked first, then
  Emerald's trainers by their own rule. The calls of Hoenn's story do not
  wait: they are part of its scripts.
- **The table is `src/CallList.lua`**, and it says at its top what a row can
  ask for: flags, badges, the League, days, hours, once or once a day. It is
  empty until PR 5. What has rung is kept in the mod's own part of the save.
- **PHONE calls through the same box**: `CallBox:start({ session, name, text,
  onDone })`.

## What PR 5 settled

- **Who**: 53 trainers, one or two of each place: 34 in Kanto and 19 in the
  Sevii Islands. They are among the 85 that FireRed's VS. SEEKER list brings
  back with a stronger team. All 85 gave their number at first; gpicart asked
  for two on each route at most. Those chosen have the best last teams or the
  best words, and the other 32 still come back with the VS. SEEKER. A save
  with the number of one of those no longer has it. The table is
  `src/PhoneTrainers.lua`, with what only each of them would say, and
  `src/PhoneVoices.lua` has what their kinds say.
- **The number comes with the first victory**, with a line that says so. It is
  read from the flag the game keeps of that battle, so older saves have them.
- **Who wants a battle** (`src/Rematches.lua`): one in five each day, the same
  ones all day, if the VS. SEEKER's rules open a team other than their first,
  and not on the day they were beaten. They say it when they are called or
  when they call; from then on they wait, on the map with a hand up, until
  they are beaten. The VS. SEEKER works as before, beside it.
- **The list** has who waits for a battle first, after the story's people.
- **When trainers call**: in their own region, after 900 steps with no call,
  three times in ten every ten steps, and each one once a day.
- **The story's calls** are twelve rows of `src/CallList.lua`: MOM, PROF. OAK
  and ATLAS. `most` keeps old news from a save that is further on.
- For PR 8: a list `johto` in `src/PhoneTrainers.lua`, and its rows in
  `src/CallList.lua`. `Rematches` takes the region's list; the teams come from
  the engine's VS. SEEKER table, where Johto's have to be added.

## What PR 6 settled

- **The list is `src/TodayBook.lua`**, which says at its top what an event is.
  In place of hours an event has `state()`, asked when the list is opened: a
  word or two on how it goes, and whether it is done for today.
- **A tab for each day of the week.** Another day shows what is always there
  on it, with no word on how it goes; news (an outbreak, a sale, Mirage
  Island) are on today's only.
- **Only what the player has met**: Hoenn's after visiting the town beside it,
  Johto's after being on its map (`src/TodayPlaces.lua`, in the mod's part of
  the save). A new game has an empty list.
- **Kanto's row is REMATCHES** (`src/TodayRematches.lua`): FireRed has no
  clock, but some of the PHONE's trainers want a battle each day. It counts
  those who wait and those who will ask when they are called; A opens the list
  of who they are and where (`rows()` of an event's state). Johto's gets the
  same row with its list of trainers. Advance Challenge adds the GYM LEADERS,
  who fight again once a day.
- **Other mods** call `mod.find("adv_across_the_sea").exports.today.add(event)`
  from `game.ready` on.
- **Johto's days are in `src/TodayJohto.lua`**, taken from the maps that are
  done: whoever writes a new place adds its row, and `tests/today_test.lua`
  fails when a person who waits for a day is not there.

## What PR 7 settled

- **The POKéNAV has no tile** (`src/PadNav.lua`). Its row is taken out of
  START's list before the other mods see it, so adv_dexnav, which gives its row
  up to a POKéNAV, keeps DEXNAV with no change of its own.
- **CONTESTS, one tile for CONDITION and RIBBONS**, gpicart's idea, on the
  second page. It opens the engine's menu of CONDITION with RIBBONS as one more
  line; leaving it comes back to the POKéPAD. Rows in a POKéMON's menu were
  turned down: with four HMs they do not fit, since the engine draws nine at
  most.
- **MODS is always the last tile**, after other mods' ones, with only EXIT
  after it.
- **MENU on CLASSIC** has the POKéNAV as it was, with Devon's lesson.
- **Devon's scenes say where the POKéNAV went** (`src/NavScenes.lua`), added
  later. MR. STONE has one box more when he gives it. Outside, the scientist
  puts MATCH CALL in the PHONE in a few words, and the player opens nothing:
  Emerald's lesson was about a POKéNAV that is not there. The flags it sets are
  the same.

## What PR 8 settled

- **Who**: 32 trainers, those of our Johto who already gave their number in
  Crystal or in HeartGold and SoulSilver. It was all 111 met outside at first;
  gpicart picked the classic ones, so that a number is something special. The
  others are beaten once. The table is `src/PhoneJohto.lua`, by the name of
  each one's battle in `src/JohtoStory.lua`.
- **Their later teams are made, not written** (`src/OwnRematches.lua`): the
  same POKéMON, grown, at level 22, 29 and 37 with four, six and eight badges.
  A team that would not be at least three levels stronger is left out. Stones,
  trades and friendship have done their work from level 30 on.
- Those teams have numbers of their own, 1000 past the region's first trainer
  and four for each battle, and are added to the engine's VS. SEEKER table. So
  `src/Rematches.lua`, the hands up and TODAY are Kanto's, with no change.
- **A script that a trainer's eyes start has two battles**: the first, and one
  that the engine passes over until they want it.
- **Ten calls** of MOM and PROF. ELM, each by the flags of the story. The radio
  still tells of the RADIO TOWER, at the seventh badge; ELM calls about it if
  the player walks away from it.
- ATLAS does not wait in Johto yet, so he does not call there.

## The PRs

Each one sends its picture before it is coded, and has a driver.

1. **The cover and the tiles.** START opens the POKéPAD on the map.
   Cursor, labels, bottom line, top bar, rows of other mods, the option row.
2. **The short lists**: Safari Zone, Battle Frontier, link rooms, the
   catching lesson, saving and its questions, inside the cover.
3. **PHONE.** The contacts by region with L and R, the card with the
   contact's picture, calling someone. Hoenn's page reads Match Call's list.
4. **Calls coming in.** The ring, the box with the name tab, where and how
   often it may ring. Hoenn's calls shown through it.
5. **Who calls in Kanto.** The table, the lines, the numbers given in the
   story, and its trainers in the PHONE: dozens, with their rematches.
6. **TODAY.** The list, Hoenn's and Kanto's events, the export for other
   mods.
7. **DEXNAV and MAP as tiles**, with adv_dex there and without it; Condition
   and Ribbons moved; the guide, the CHANGELOG, a driver that opens every
   tile in the three regions.
8. **Who calls in Johto, and Johto's days in TODAY.** Written with each
   stretch of [johto-plan.md](johto-plan.md), since both follow its story.

PRs 1 to 7 need nothing of Johto and can start before its maps are done.
PRs 3 and 4 can be written side by side once 1 is merged, and 6 too.

## Rules

- **Nothing of Crystal in the repository.** The idea of a phone that rings is
  Crystal's; every line said on it is ours.
- **Functions of up to about 40 lines**, data apart from code: the tiles, the
  callers and the day's events are tables.
- **Pictures first**, drawn with the game's font and sprites.
