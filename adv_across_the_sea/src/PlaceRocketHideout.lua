-- What is under the odd shop of Mahogany Town: three floors of TEAM ROCKET,
-- with cameras, traps, and the machine that drives the GYARADOS wild.  The
-- variable ROCKETS says how far the story is (src/JohtoStory.lua).
local folder = (...):gsub("[^.]+$", "")
local HideoutBoss = require(folder .. "HideoutBoss")
local HideoutPlans = require(folder .. "HideoutPlans")
local HideoutTraps = require(folder .. "HideoutTraps")
local SHOP, FIRST, SECOND, THIRD = "JO_MAHOGANY_SHOP", "JO_ROCKET_HIDEOUT_B1F", "JO_ROCKET_HIDEOUT_B2F",
  "JO_ROCKET_HIDEOUT_B3F"

local MAN, WOMAN = "OBJ_EVENT_GFX_ROCKET_M", "OBJ_EVENT_GFX_ROCKET_F"
local CAT = "A golden statue of PERSIAN. Its eyes\nhave an odd shine…"

local function floor(id, number, row)
  row.id, row.mapType, row.song = id, 8, "MUS_RG_ROCKET_HIDEOUT"
  row.room = { walls = "hideout", plan = HideoutPlans[number] }
  return row
end

local function foe(who, name, x, y, facing, sight, says, won)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, hidden = "HIDEOUT_GONE", won = won,
    talk = { { "say", says } } }
end

local function ball(name, x, y, flag, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = flag, found = item }
end

local function with(list, more)
  for _, row in ipairs(more) do list[#list + 1] = row end
  return list
end

-- The same thing in several cells: `rows`, and the columns of all of them.
local function each(name, columns, rows)
  local out = {}
  for _, y in ipairs(rows) do
    for _, x in ipairs(columns) do out[#out + 1] = { name, x, y } end
  end
  return out
end

-- A PERSIAN on each cell, and the light in its eyes.
local function persians(cells)
  local out = {}
  for _, cell in ipairs(cells) do
    for _, name in ipairs({ "persian", "persianEyes" }) do out[#out + 1] = { name, cell[1] - 1, cell[2] - 2 } end
  end
  return out
end

-- Stairs, which are where those of the other floor are: { x, y, "Up" or
-- "Down", floor, which of its doors }.
local function stairs(rows, things)
  local doors = {}
  for i, row in ipairs(rows) do
    things[#things + 1] = { "rocket" .. row[3], row[1], row[2] }
    doors[i] = { row[1], row[2], "ladder", to = row[4], at = row[5] }
  end
  return things, doors
end

local function first()
  local things, doors = stairs({ { 27, 3, "Up", SHOP, 2 }, { 3, 15, "Down", SECOND, 1 } },
    with(persians({ { 6, 2 }, { 24, 2 }, { 24, 6 }, { 8, 16 }, { 22, 16 } }), {
      { "vent", 10, 0 }, { "vent", 15, 0 }, { "vent", 20, 0 }, { "wallPhone", 2, 0 },
      { "hideoutDesk3", 18, 11 }, { "lowShelf", 20, 11 }, { "stoolLeft", 18, 13 }, { "officePlant", 13, 13 },
      { "officePlant", 14, 13 }, { "warpPlate", 5, 16 },
    }))
  with(things, each("crates", { 8, 9, 10, 11, 12, 13 }, { 7 }))
  with(things, each("crates", { 26, 27 }, { 11 }))
  return floor(FIRST, 1, {
    things = things,
    doors = doors,
    people = with(HideoutTraps.guards(), {
      foe("OBJ_EVENT_GFX_SCIENTIST", "jed", 18, 13, "left", 4,
        "The floor near the stairs is full of\nTRAPS. This was a house of NINJA."),
      foe(MAN, "trapper", 2, 5, "right", 3,
        "Not even I know where the TRAPS are.\nJust be brave, and walk."),
      ball("ball1", 27, 7, "B1F_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball("ball2", 14, 16, "B1F_NUGGET", "ITEM_NUGGET"),
      ball("ball3", 21, 13, "B1F_GUARD_SPEC", "ITEM_GUARD_SPEC"),
    }),
    buried = { { 3, 12, "ITEM_REVIVE", hidden = "B1F_HIDDEN_REVIVE" } },
    signs = { { 6, 2, CAT }, { 24, 2, CAT }, { 8, 16, CAT }, { 22, 16, CAT }, { 24, 6, CAT },
      { 18, 12, HideoutTraps.SWITCH }, { 19, 12, HideoutTraps.SWITCH }, { 20, 12, HideoutTraps.SWITCH },
      { 21, 12, HideoutTraps.SWITCH }, { 2, 1, "“If you see a kid, call the boss.”" } },
    scenes = HideoutTraps.scenes(FIRST),
  })
end

local function second()
  local things, doors = stairs({ { 3, 15, "Up", FIRST, 2 }, { 3, 3, "Down", THIRD, 1 }, { 27, 3, "Down", THIRD, 2 },
      { 3, 7, "Down", THIRD, 3 }, { 27, 15, "Down", THIRD, 4 } },
    with(with(each("signalCables", { 8, 18 }, { 6, 8, 10 }), { { "transmitter", 12, 4 } }), {
      { "gauges", 24, 7 }, { "monitor", 25, 7 }, { "gauges", 26, 7 }, { "monitor", 27, 7 },
      { "hideoutDesk3", 24, 8 }, { "vent", 8, 0 }, { "vent", 14, 0 }, { "vent", 21, 0 }, { "wallPhone", 26, 0 },
    }))
  return floor(SECOND, 2, {
    things = things,
    doors = doors,
    people = HideoutBoss.machinePeople({
      foe(MAN, "sentry", 21, 15, "left", 4,
        "The door? It asks for a password that\nonly TEAM ROCKET knows. Bad luck!"),
      foe(WOMAN, "recruit", 25, 14, "down", 3,
        "On my last job, a kid with red hair\nand an awful look beat me, too…"),
      foe(MAN, "patrol", 4, 2, "right", 1,
        "Nobody told me that the stairs go in\ncircles. I've been lost since Monday."),
      ball("ball1", 3, 11, "B2F_THIEF", "ITEM_TM46"),
    }),
    buried = { { 26, 8, "ITEM_FULL_HEAL", hidden = "B2F_HIDDEN_HEAL" } },
    signs = HideoutBoss.machineSigns(),
    scenes = HideoutBoss.machineScenes(),
  })
end

-- Who has a password: what they say once beaten.
local PASSWORDS = {
  { { "say", "All right, stop! I'll tell you.\\p"
    .. "One of the boss's passwords is\nSLOWPOKETAIL." }, { "set", "FIRST_PASSWORD" } },
  { { "say", "Hee hee hee! You're good! One of the\npasswords is… er…\\p"
    .. "RATICATE TAIL, I think." }, { "set", "SECOND_PASSWORD" } },
}

local function officeThings()
  return {
    -- The boss's office.
    { "gauges", 8, 1 }, { "monitor", 9, 1 }, { "orangeShelf", 10, 0 }, { "orangeShelf", 12, 0 },
    { "hideoutDesk3", 8, 2 }, { "steelTable", 11, 4 }, { "stoolLeft", 11, 3 }, { "stoolLeft", 13, 3 },
    { "stoolLeft", 11, 6 }, { "stoolLeft", 13, 6 }, { "officePlant", 8, 7 }, { "officePlant", 13, 7 },
    -- The laboratory.
    { "hideoutDesk3", 20, 6 }, { "hideoutDesk1", 22, 6 }, { "hideoutDesk2", 24, 6 },
    { "hideoutDesk2", 20, 10 }, { "hideoutDesk3", 22, 10 }, { "hideoutDesk1", 24, 10 },
    -- Where they meet.
    { "officePlant", 2, 13 }, { "officePlant", 2, 15 }, { "orangeShelf", 4, 12 }, { "orangeShelf", 6, 12 },
    { "steelTable", 9, 14 }, { "stoolLeft", 9, 13 }, { "stoolLeft", 11, 13 }, { "stoolLeft", 9, 16 },
    { "stoolLeft", 11, 16 }, { "vent", 18, 0 }, { "vent", 24, 0 }, { "wallPhone", 21, 0 }, { "vent", 3, 0 },
  }
end

local BOOKS, TEST = "Books about how to be boss.", "“Test 9: GYARADOS, 100 percent.”"
local OFFICE_SIGNS = { { 10, 2, BOOKS }, { 11, 2, BOOKS }, { 12, 2, BOOKS }, { 13, 2, BOOKS }, { 4, 14, BOOKS },
  { 5, 14, BOOKS }, { 6, 14, BOOKS }, { 7, 14, BOOKS }, { 22, 7, TEST }, { 24, 11, TEST } }

local function third()
  local things, doors = stairs({ { 3, 3, "Up", SECOND, 2 }, { 27, 3, "Up", SECOND, 3 }, { 3, 7, "Up", SECOND, 4 },
    { 27, 15, "Up", SECOND, 5 } }, officeThings())
  return floor(THIRD, 3, {
    things = things,
    doors = doors,
    people = HideoutBoss.officePeople({
      foe(MAN, "keeper1", 5, 15, "down", 4, "It's no use with only one password.\nThere are two!", PASSWORDS[1]),
      foe(WOMAN, "keeper2", 21, 8, "up", 1, "A deal is a deal. Now go, and don't\nsay that I told you!",
        PASSWORDS[2]),
      foe("OBJ_EVENT_GFX_SCIENTIST", "ross", 23, 12, "up", 1,
        "A signal that drives POKéMON mad…\nThe test was a success, after all!"),
      foe("OBJ_EVENT_GFX_SCIENTIST", "mitch", 11, 16, "right", 3,
        "And if the whole country heard it on\nthe radio… What an idea!"),
      ball("ball1", 1, 13, "B3F_PROTEIN", "ITEM_PROTEIN"),
      ball("ball2", 3, 13, "B3F_X_SPECIAL", "ITEM_X_SPECIAL"),
      ball("ball3", 28, 10, "B3F_FULL_HEAL", "ITEM_FULL_HEAL"),
      ball("ball4", 17, 3, "B3F_ICE_HEAL", "ITEM_ICE_HEAL"),
      ball("ball5", 14, 11, "B3F_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    }),
    signs = OFFICE_SIGNS,
    scenes = HideoutBoss.officeScenes(),
  })
end

return { first(), second(), third() }
