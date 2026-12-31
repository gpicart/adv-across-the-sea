-- What is under the odd shop of Mahogany Town: three floors of TEAM ROCKET,
-- with cameras, traps, and the machine that drives the GYARADOS wild.  The
-- variable ROCKETS says how far the story is (src/JohtoStory.lua).
local folder = (...):gsub("[^.]+$", "")
local HideoutBoss = require(folder .. "HideoutBoss")
local HideoutPlans = require(folder .. "HideoutPlans")
local HideoutTraps = require(folder .. "HideoutTraps")
local SideStairs = require(folder .. "SideStairs")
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

-- The stairs of a floor: { x, y, way (src/SideStairs.lua), floor, which of its
-- doors }.
local function stairs(rows, things)
  local doors = {}
  for i, row in ipairs(rows) do
    local flight, kind = SideStairs.at("rocket", row[3], row[1], row[2])
    things[#things + 1] = flight
    doors[i] = { row[1], row[2], kind, to = row[4], at = row[5] }
  end
  return things, doors
end

local function first()
  local things, doors = stairs({ { 27, 2, "UpRight", SHOP, 2 }, { 2, 21, "DownLeft", SECOND, 1 } },
    with(persians({ { 6, 2 }, { 24, 2 }, { 24, 7 }, { 8, 22 }, { 22, 22 } }), {
      { "vent", 10, 0 }, { "vent", 15, 0 }, { "vent", 20, 0 }, { "wallPhone", 2, 0 },
      { "hideoutDesk3", 18, 16 }, { "lowShelf", 20, 16 }, { "stoolLeft", 18, 18 }, { "officePlant", 13, 17 },
      { "officePlant", 14, 17 }, { "warpPlate", 5, 22 },
    }))
  with(things, each("crates", { 8, 9, 10, 11, 12, 13 }, { 8 }))
  with(things, each("crates", { 26, 27 }, { 16 }))
  return floor(FIRST, 1, {
    things = things,
    doors = doors,
    people = with(HideoutTraps.guards(), {
      foe("OBJ_EVENT_GFX_SCIENTIST", "jed", 18, 18, "left", 4,
        "The floor near the stairs is full of\nTRAPS. This was a house of NINJA."),
      foe(MAN, "trapper", 2, 5, "right", 3,
        "Not even I know where the TRAPS are.\nJust be brave, and walk."),
      ball("ball1", 27, 9, "B1F_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball("ball2", 14, 22, "B1F_NUGGET", "ITEM_NUGGET"),
      ball("ball3", 21, 18, "B1F_GUARD_SPEC", "ITEM_GUARD_SPEC"),
    }),
    buried = { { 3, 17, "ITEM_REVIVE", hidden = "B1F_HIDDEN_REVIVE" } },
    signs = { { 6, 2, CAT }, { 24, 2, CAT }, { 8, 22, CAT }, { 22, 22, CAT }, { 24, 7, CAT },
      { 18, 17, HideoutTraps.SWITCH }, { 19, 17, HideoutTraps.SWITCH }, { 20, 17, HideoutTraps.SWITCH },
      { 21, 17, HideoutTraps.SWITCH }, { 2, 1, "“If you see a kid, call the boss.”" } },
    scenes = HideoutTraps.scenes(FIRST),
  })
end

local function second()
  local things, doors = stairs({ { 2, 22, "UpLeft", FIRST, 2 }, { 2, 3, "DownLeft", THIRD, 1 },
      { 27, 3, "DownRight", THIRD, 2 }, { 4, 10, "DownRight", THIRD, 3 }, { 27, 22, "DownRight", THIRD, 4 } },
    with(HideoutBoss.machine("transmitter", "leftCable", "rightCable"), {
      { "gauges", 24, 11 }, { "monitor", 25, 11 }, { "gauges", 26, 11 }, { "monitor", 27, 11 },
      { "hideoutDesk3", 24, 12 }, { "vent", 8, 0 }, { "vent", 14, 0 }, { "vent", 21, 0 }, { "wallPhone", 26, 0 },
    }))
  return floor(SECOND, 2, {
    things = things,
    doors = doors,
    people = HideoutBoss.machinePeople({
      foe(MAN, "sentry", 21, 21, "left", 4,
        "The door? It asks for a password that\nonly TEAM ROCKET knows. Bad luck!"),
      foe(WOMAN, "recruit", 25, 21, "down", 3,
        "On my last job, a kid with red hair\nand an awful look beat me, too…"),
      foe(MAN, "patrol", 4, 2, "right", 1,
        "Nobody told me that the stairs go in\ncircles. I've been lost since Monday."),
      ball("ball1", 3, 16, "B2F_THIEF", "ITEM_TM46"),
    }),
    buried = { { 26, 12, "ITEM_FULL_HEAL", hidden = "B2F_HIDDEN_HEAL" } },
    arrives = HideoutBoss.MACHINE_ARRIVES,
    gates = HideoutBoss.machineGates(),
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
    { "stoolLeft", 11, 6 }, { "stoolLeft", 13, 6 }, { "officePlant", 8, 8 }, { "officePlant", 13, 8 },
    -- The laboratory.
    { "hideoutDesk3", 20, 7 }, { "hideoutDesk1", 22, 7 }, { "hideoutDesk2", 24, 7 },
    { "hideoutDesk2", 20, 12 }, { "hideoutDesk3", 22, 12 }, { "hideoutDesk1", 24, 12 },
    -- Where they meet.
    { "officePlant", 2, 17 }, { "officePlant", 2, 19 }, { "orangeShelf", 4, 16 }, { "orangeShelf", 6, 16 },
    { "steelTable", 9, 19 }, { "stoolLeft", 9, 18 }, { "stoolLeft", 11, 18 }, { "stoolLeft", 9, 21 },
    { "stoolLeft", 11, 21 }, { "vent", 18, 0 }, { "vent", 24, 0 }, { "wallPhone", 21, 0 }, { "vent", 3, 0 },
  }
end

local BOOKS, TEST = "Books about how to be boss.", "“Test 9: GYARADOS, 100 percent.”"
local OFFICE_SIGNS = { { 10, 2, BOOKS }, { 11, 2, BOOKS }, { 12, 2, BOOKS }, { 13, 2, BOOKS }, { 4, 18, BOOKS },
  { 5, 18, BOOKS }, { 6, 18, BOOKS }, { 7, 18, BOOKS }, { 22, 8, TEST }, { 24, 13, TEST } }

local function third()
  local things, doors = stairs({ { 2, 3, "UpLeft", SECOND, 2 }, { 27, 2, "UpRight", SECOND, 3 },
    { 2, 8, "UpLeft", SECOND, 4 }, { 27, 20, "UpLeftPost", SECOND, 5 } }, officeThings())
  return floor(THIRD, 3, {
    things = things,
    doors = doors,
    people = HideoutBoss.officePeople({
      foe(MAN, "keeper1", 5, 20, "down", 4, "It's no use with only one password.\nThere are two!", PASSWORDS[1]),
      foe(WOMAN, "keeper2", 21, 9, "up", 1, "A deal is a deal. Now go, and don't\nsay that I told you!",
        PASSWORDS[2]),
      foe("OBJ_EVENT_GFX_SCIENTIST", "ross", 23, 14, "up", 1,
        "A signal that drives POKéMON mad…\nThe test was a success, after all!"),
      foe("OBJ_EVENT_GFX_SCIENTIST", "mitch", 11, 21, "right", 3,
        "And if the whole country heard it on\nthe radio… What an idea!"),
      ball("ball1", 1, 17, "B3F_PROTEIN", "ITEM_PROTEIN"),
      ball("ball2", 3, 17, "B3F_X_SPECIAL", "ITEM_X_SPECIAL"),
      ball("ball3", 28, 12, "B3F_FULL_HEAL", "ITEM_FULL_HEAL"),
      ball("ball4", 17, 3, "B3F_ICE_HEAL", "ITEM_ICE_HEAL"),
      ball("ball5", 14, 13, "B3F_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    }),
    gates = HideoutBoss.OFFICE_GATES,
    signs = HideoutBoss.officeSigns(OFFICE_SIGNS),
    scenes = HideoutBoss.officeScenes(),
  })
end

return { first(), second(), third() }
