-- The tiles of the POKéPAD (docs/dev/pokepad-plan.md).  Each one has its
-- place from the start, so that the hand learns where it is: a tile whose row
-- is not on START's list leaves its place empty.
--
-- `rows`: the ids of START's rows it stands for, the first that is there;
-- `icon`: its drawing (src/PadIcons.lua); `color`: the tile under it; `hint`:
-- the bottom line.  `room`: how wide its name may be, if not as its column, and
-- `aside`: how far that is from the middle, away from a long one beside it.
local PadTiles = {}

PadTiles.COLUMNS, PadTiles.LINES = 5, 2
PadTiles.MAIN = 6 -- the columns of the first page

PadTiles.PLACES = {
  { name = "POKéDEX", rows = { "pokedex" }, icon = "dex", color = "f0968c", aside = -1,
    hint = "Every POKéMON you have met." },
  { name = "POKéMON", rows = { "pokemon" }, icon = "ball", color = "fac478", aside = 2,
    hint = "Your team of up to six." },
  { name = "BAG", rows = { "bag" }, icon = "bag", color = "b0dca8", hint = "Items, balls, TMs and berries." },
  { name = "BOX", rows = { "box" }, icon = "box", color = "f0c8a0", hint = "Your stored POKéMON, without a PC." },
  { name = "DEXNAV", rows = { "dexnav" }, icon = "dexnav", color = "a0e0b8", hint = "Wild POKéMON of this place." },
  { name = "RADIO", rows = { "radio" }, icon = "radio", color = "a8dcd0", hint = "What is on the air around here." },
  { name = "PHONE", rows = { "phone" }, icon = "phone", color = "8cd0e0", hint = "Who you can call." },
  { name = "PASSPORT", rows = { "trainer" }, icon = "passport", color = "bec4f0", room = 42,
    hint = "Your badges and your journey." },
  { name = "SAVE", rows = { "save" }, icon = "save", color = "c4b4f0", hint = "Write down your adventure." },
  { name = "MAP", rows = { "map" }, icon = "map", color = "96c8f0", hint = "Where you are, on each shore." },
  { name = "TODAY", rows = { "today" }, icon = "today", color = "f8bccc", hint = "The day's events." },
  { name = "OPTIONS", rows = { "option" }, icon = "gear", color = "c8cedc", hint = "Text speed, sound and rules." },
}

-- Rows of the game that have a drawing but no place among the twelve.
PadTiles.OTHERS = {
  -- Only on the short lists of some places (src/PadPlaces.lua).
  pokenav = { name = "POKéNAV", icon = "pokenav", color = "f8b0a8", hint = "HOENN's map and ribbons." },
  contests = { name = "CONTESTS", icon = "ribbons", color = "f8e09c", hint = "Your team's condition and ribbons." },
  mods = { name = "MODS", icon = "mods", color = "b0d4f0", hint = "The mods that are installed." },
  exit = { name = "EXIT", icon = "exit", color = "c4b8e0", hint = "Leave the game for the title." },
}

-- Any other mod's row: its own label over this.
PadTiles.PLAIN = { icon = "card", color = "e8d8b0", hint = "Added by another mod." }

return PadTiles
