-- The inside of the RUINS OF ALPH, on Crystal's plan: four chambers, each with
-- its picture in pieces, what is behind its wall, the words that were left
-- there, and the hall they all fall to, where the UNOWN are.
local folder = (...):gsub("[^.]+$", "")
local RuinWords = require(folder .. "RuinWords")

local OUTSIDE, HALL = "JO_RUINS_OF_ALPH", "JO_RUINS_INNER_CHAMBER"
local INSIDE = 8 -- a map type
local SONG = "MUS_RG_SEVII_DUNGEON"
local ROOM, LONG = { 6, 11 }, { 18, 13 }

local function id(chamber, room) return ("JO_RUINS_%s%s"):format(chamber.id, room or "") end

local function place(name, size, more)
  more.id, more.mapType, more.song = name, INSIDE, SONG
  more.room = { walls = "ruins", width = size[1], height = size[2] }
  more.people, more.signs, more.scenes = more.people or {}, more.signs or {}, more.scenes or {}
  return more
end

local function out(x, y, to, at)
  return { x, y, "down", to = to, at = at }, { x + 1, y, "down", to = to, at = at, aside = true }
end

-- The four rooms are the same, but for the colour of their keys.
local CHAMBERS = {
  { id = "KABUTO", name = "Kabuto", key = "orangeKey", door = 4, lands = 2, items = {
    "ITEM_ORAN_BERRY", "ITEM_PECHA_BERRY", "ITEM_HEAL_POWDER", "ITEM_ENERGY_POWDER" } },
  { id = "OMANYTE", name = "Omanyte", key = "blueKey", door = 5, lands = 5, items = {
    "ITEM_LEPPA_BERRY", "ITEM_MYSTIC_WATER", "ITEM_STARDUST", "ITEM_STAR_PIECE" } },
  { id = "AERODACTYL", name = "Aerodactyl", key = "grayKey", door = 6, lands = 8, items = {
    "ITEM_SITRUS_BERRY", "ITEM_MOON_STONE", "ITEM_HEAL_POWDER", "ITEM_ENERGY_ROOT" } },
  { id = "HO_OH", name = "HoOh", key = "yellowKey", door = 7, lands = 11, items = {
    "ITEM_SITRUS_BERRY", "ITEM_LEPPA_BERRY", "ITEM_REVIVAL_HERB", "ITEM_CHARCOAL" } },
}
-- Where each one falls to: the cell on the left of its two, and that below for
-- who falls from its words.
local LANDS = { { 2, 20 }, { 14, 5 }, { 2, 26 }, { 14, 30 } }
local SPOTS = { { 1, 7 }, { 4, 7 }, { 1, 5 }, { 4, 5 } }

local function chamber(it, number)
  local solved, wall, words = "RUINS_SOLVED_" .. it.id, "RUINS_WALL_" .. it.id, RuinWords[it.name]
  local first, second = out(2, 10, OUTSIDE, it.door)
  local panel = RuinWords.panel(number, solved, HALL, LANDS[number])
  local secret = RuinWords.secret(words, wall)
  return place(id(it), ROOM, {
    things = { { "frieze6", 0, 1 }, { it.key, 1, 0 }, { it.key, 4, 0 }, { "ruinMouth", 3, 0 },
      { "lowStatue", 1, 3 }, { "lowStatue", 4, 3 }, { "panel" .. it.name, 2, 2 }, { "ruinHole", 2, 4 },
      { "dais", 1, 5 }, { "ruinSill", 2, 10 } },
    doors = { first, second, { 3, 1, "opening", to = id(it, "_ITEMS"), at = 1 },
      { 2, 4, "hole", to = HALL, at = it.lands }, { 3, 4, "hole", to = HALL, at = it.lands + 1 } },
    gates = { { solved, "ruinSlabs", 2, 4 }, { wall, "ruinPlug", 3, 0 } },
    signs = { { 2, 3, panel }, { 3, 3, panel }, { 2, 1, secret }, { 3, 1, secret },
      { 1, 4, RuinWords.STATUE }, { 4, 4, RuinWords.STATUE } },
    people = words.people,
  })
end

local function items(it)
  local people, first, second = {}, out(2, 10, id(it), 3)
  for i, item in ipairs(it.items) do
    people[i] = { "OBJ_EVENT_GFX_ITEM_BALL", SPOTS[i][1], SPOTS[i][2], "down", found = item,
      hidden = ("RUINS_%s_%d"):format(it.id, i) }
  end
  return place(id(it, "_ITEMS"), ROOM, {
    things = { { "frieze6", 0, 1 }, { "ruinArch", 2, 0 }, { "lowStatue", 1, 1 }, { "lowStatue", 4, 1 },
      { "dais", 1, 3 }, { "ruinSill", 2, 10 } },
    doors = { first, second, { 2, 1, "opening", to = id(it, "_WORDS"), at = 1 },
      { 3, 1, "opening", to = id(it, "_WORDS"), at = 2 } },
    signs = { { 1, 2, RuinWords.STATUE }, { 4, 2, RuinWords.STATUE } },
    people = people,
  })
end

local function words(it)
  local things = { { "frieze18", 0, 1 }, { "ruinPit", 16, 11 }, { "ruinSill", 8, 12 } }
  for line, text in ipairs(RuinWords[it.name].floor) do
    for at = 1, #text do
      local letter = text:sub(at, at)
      if letter ~= " " then things[#things + 1] = { "rune" .. letter, at, 2 + line * 2 } end
    end
  end
  return place(id(it, "_WORDS"), LONG, { things = things, doors = {
    { 8, 12, "down", to = id(it, "_ITEMS"), at = 3 }, { 9, 12, "down", to = id(it, "_ITEMS"), at = 4 },
    { 16, 11, "hole", to = HALL, at = it.lands + 2 },
  } })
end

-- The walls between its halls, and where each lets through.
local WALLS = { { 6, 2 }, { 12, 14 }, { 18, 2 }, { 24, 14 } }
local STATUES = { { 4, true }, { 10, true }, { 16, false }, { 22, true }, { 29, true } }

local function hallThings()
  local things, signs = { { "frieze18", 0, 1 }, { "ruinLadder", 9, 15 } }, {}
  for _, wall in ipairs(WALLS) do
    local y, gap = wall[1], wall[2]
    local after = gap + 2
    for _, name in ipairs({ "ruinWall", "frieze" }) do
      local top = name == "frieze" and y + 1 or y
      things[#things + 1] = { name .. gap, 0, top }
      things[#things + 1] = { name .. 18 - 2 - gap, after, top }
    end
    things[#things + 1] = { "grayKey", gap - 1, y }
    things[#things + 1] = { "grayKey", after, y }
  end
  for _, row in ipairs(STATUES) do
    for x = 1, 16, 3 do
      if row[2] or x == 1 or x == 16 then
        things[#things + 1] = { "lowStatue", x, row[1] - 1 }
        signs[#signs + 1] = { x, row[1], RuinWords.STATUE }
      end
    end
  end
  return things, signs
end

local function hall()
  local things, signs = hallThings()
  local doors = { { 9, 16, "ladder", to = OUTSIDE, at = 8 } }
  for number, cell in ipairs(LANDS) do
    local from = CHAMBERS[number]
    doors[#doors + 1] = { cell[1], cell[2], "landing", to = id(from), at = 4 }
    doors[#doors + 1] = { cell[1] + 1, cell[2], "landing", to = id(from), at = 5 }
    doors[#doors + 1] = { cell[1], cell[2] + 1, "landing", to = id(from, "_WORDS"), at = 3 }
  end
  return place(HALL, { 18, 32 }, { things = things, signs = signs, people = RuinWords.HALL, doors = doors })
end

local places = { hall() }
for number, it in ipairs(CHAMBERS) do
  places[#places + 1] = chamber(it, number)
  places[#places + 1] = items(it)
  places[#places + 1] = words(it)
end
return places
