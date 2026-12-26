-- What is under the odd shop of Mahogany Town: three floors of TEAM ROCKET,
-- with cameras, traps, and the machine that drives the GYARADOS wild.  The
-- variable ROCKETS says how far the story is (src/JohtoStory.lua).
local folder = (...):gsub("[^.]+$", "")
local HideoutBoss = require(folder .. "HideoutBoss")
local HideoutTraps = require(folder .. "HideoutTraps")
local SHOP, FIRST, SECOND, THIRD = "JO_MAHOGANY_SHOP", "JO_ROCKET_HIDEOUT_B1F", "JO_ROCKET_HIDEOUT_B2F",
  "JO_ROCKET_HIDEOUT_B3F"

-- The rooms of each floor (src/PlanWalls.lua).
local PLANS = {
  {
    "                                  ",
    "                                  ",
    "                                  ",
    "  ..............................  ",
    "  ..............................  ",
    "  ..............................  ",
    "  .....           ..       .....  ",
    "  .....           ..       .....  ",
    "  .....           ..       .....  ",
    "  .....           ..       .....  ",
    "  .....   ..............   .....  ",
    "  .....   ..............   .....  ",
    "  .....   ..............   .....  ",
    "  .....   ..............   .....  ",
    "  .....                    ..     ",
    "  .....                    ..     ",
    "  .....                    ..     ",
    "  .....                    .....  ",
    "  .....   ..............   .....  ",
    "  ......................   .....  ",
    "  ......................   .....  ",
    "          ..............   .....  ",
  },
  {
    "                                  ",
    "                                  ",
    "                                  ",
    "                                  ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "     ........................     ",
    "                ..                ",
    "                ..                ",
    "                ..                ",
    "                ..                ",
    "                ..                ",
    "  ..............................  ",
    "  ..............................  ",
    "  ..............................  ",
    "  ..............................  ",
  },
  {
    "                                  ",
    "                                  ",
    "                                  ",
    "  ......      ..................  ",
    "  ......      ..................  ",
    "  ......      ..................  ",
    "  ......      ..................  ",
    "  ......         ..               ",
    "  ......         ..               ",
    "  ......         ..               ",
    "  ......         ..               ",
    "  ......   ............   ......  ",
    "  ......   ............   ......  ",
    "  ......   ............   ......  ",
    "  .....................   ......  ",
    "  .....................   ......  ",
    "  ......   ............   ......  ",
    "  ......   ............   ......  ",
    "  ......   .....................  ",
    "  ......   .....................  ",
    "  ......   ............   ......  ",
  },
}

local MAN, WOMAN = "OBJ_EVENT_GFX_ROCKET_M", "OBJ_EVENT_GFX_ROCKET_F"
local CAT = "The statue of a cat. Its eyes have an\nodd shine…"

local function floor(id, number, row)
  row.id, row.mapType, row.song = id, 8, "MUS_RG_ROCKET_HIDEOUT"
  row.room = { walls = "hideout", plan = PLANS[number] }
  return row
end

local function foe(who, name, x, y, facing, sight, says, won)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, hidden = "HIDEOUT_GONE", won = won,
    talk = { { "say", says } } }
end

local function ball(name, x, y, flag, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = flag, found = item }
end

local function crates(columns, y)
  local out = {}
  for _, x in ipairs(columns) do out[#out + 1] = { "crates", x, y } end
  return out
end

local function with(list, more)
  for _, row in ipairs(more) do list[#list + 1] = row end
  return list
end

return {
  floor(FIRST, 1, {
    things = with({
      { "hideoutUp", 2, 1 }, { "hideoutDown", 29, 15 }, { "vent", 8, 1 }, { "catStatue", 12, 1 }, { "vent", 15, 1 },
      { "wallPhone", 21, 1 }, { "catStatue", 24, 1 }, { "officePlant", 31, 3 }, { "tallMachine", 10, 16 },
      { "gauges", 11, 17 }, { "gauges", 12, 17 }, { "monitor", 13, 17 }, { "orangeShelf", 22, 16 },
      { "officeDesk", 15, 18 }, { "stoolLeft", 14, 19 }, { "officePlant", 6, 3 }, { "vent", 18, 16 },
    }, crates({ 10, 11, 12, 13, 14, 21, 22, 23 }, 10)),
    doors = {
      { 4, 3, "stairsLeft", to = SHOP, at = 2 },
      { 29, 17, "stairsRight", to = SECOND, at = 1 },
    },
    people = {
      { MAN, 18, 8, "up", name = "guard1", hidden = "GUARD_1_AWAY" },
      { MAN, 19, 8, "up", name = "guard2", hidden = "GUARD_2_AWAY" },
      foe("OBJ_EVENT_GFX_SCIENTIST", "jed", 14, 20, "left", 4,
        "The floor near the stairs is full of\nTRAPS. This was a house of NINJA."),
      foe(MAN, "trapper", 28, 4, "left", 3,
        "Not even I know where the TRAPS are.\nJust be brave, and walk."),
      ball("ball1", 11, 13, "B1F_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball("ball2", 22, 13, "B1F_NUGGET", "ITEM_NUGGET"),
      ball("ball3", 21, 20, "B1F_GUARD_SPEC", "ITEM_GUARD_SPEC"),
    },
    buried = { { 3, 16, "ITEM_REVIVE", hidden = "B1F_HIDDEN_REVIVE" } },
    signs = { { 12, 2, CAT }, { 24, 2, CAT }, { 13, 18, HideoutTraps.SWITCH },
      { 21, 2, "“If you see a kid, call the boss.”" } },
    scenes = HideoutTraps.scenes(),
  }),
  floor(SECOND, 2, {
    things = { { "transmitter", 12, 3 }, { "catStatue", 7, 2 }, { "catStatue", 26, 2 }, { "hideoutUp", 2, 15 },
      { "hideoutDown", 29, 15 }, { "vent", 8, 15 }, { "vent", 12, 15 }, { "vent", 20, 15 }, { "vent", 25, 15 },
      { "officePlant", 15, 17 }, { "officePlant", 18, 17 } },
    doors = {
      { 4, 17, "stairsLeft", to = FIRST, at = 2 },
      { 29, 17, "stairsRight", to = THIRD, at = 1 },
    },
    people = HideoutBoss.machinePeople({
      foe(MAN, "sentry", 11, 18, "left", 4,
        "The door? It asks for a password that\nonly TEAM ROCKET knows. Bad luck!"),
      foe(WOMAN, "recruit", 23, 20, "up", 3,
        "On my last job, a kid with red hair\nand an awful look beat me, too…"),
      ball("ball1", 6, 11, "B2F_THIEF", "ITEM_TM46"),
    }),
    buried = { { 27, 5, "ITEM_FULL_HEAL", hidden = "B2F_HIDDEN_HEAL" } },
    signs = HideoutBoss.machineSigns(),
    scenes = HideoutBoss.machineScenes(),
  }),
  floor(THIRD, 3, {
    things = { { "hideoutUp", 2, 1 }, { "vent", 6, 1 }, { "longSteelTable", 13, 12 }, { "longSteelTable", 13, 16 },
      { "stoolRight", 19, 13 }, { "stoolRight", 19, 17 }, { "robot", 11, 9 }, { "gauges", 20, 10 },
      { "monitor", 21, 10 }, { "tallMachine", 22, 9 }, { "orangeShelf", 30, 9 }, { "officeDesk", 27, 13 },
      { "stoolRight", 30, 14 }, { "crates", 26, 19 }, { "officePlant", 14, 3 }, { "officePlant", 31, 3 },
      { "orangeShelf", 15, 1 }, { "monitor", 20, 2 }, { "monitor", 21, 2 }, { "officeDesk", 25, 3 },
      { "sofa", 21, 4 }, { "officePlant", 31, 5 }, { "wallPhone", 28, 1 } },
    doors = { { 4, 3, "stairsLeft", to = SECOND, at = 2 } },
    people = HideoutBoss.officePeople({
      foe(MAN, "keeper1", 28, 18, "left", 4, "It's no use with only one password.\nThere are two!", {
        { "say", "All right, stop! I'll tell you.\\p"
          .. "One of the boss's passwords is\nSLOWPOKETAIL." },
        { "set", "FIRST_PASSWORD" },
      }),
      foe(WOMAN, "keeper2", 13, 20, "up", 1, "A deal is a deal. Now go, and don't\nsay that I told you!", {
        { "say", "Hee hee hee! You're good! One of the\npasswords is… er…\\p"
          .. "RATICATE TAIL, I think." },
        { "set", "SECOND_PASSWORD" },
      }),
      foe("OBJ_EVENT_GFX_SCIENTIST", "ross", 20, 14, "left", 1,
        "A signal that drives POKéMON mad…\nThe test was a success, after all!"),
      foe("OBJ_EVENT_GFX_SCIENTIST", "mitch", 20, 18, "down", 2,
        "And if the whole country heard it on\nthe radio… What an idea!"),
      ball("ball1", 3, 19, "B3F_PROTEIN", "ITEM_PROTEIN"),
      ball("ball2", 6, 19, "B3F_X_SPECIAL", "ITEM_X_SPECIAL"),
      ball("ball3", 31, 12, "B3F_FULL_HEAL", "ITEM_FULL_HEAL"),
      ball("ball4", 12, 20, "B3F_ICE_HEAL", "ITEM_ICE_HEAL"),
      ball("ball5", 29, 12, "B3F_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    }),
    signs = { { 15, 3, "Books about how to be boss." }, { 21, 3, "“Test 9: GYARADOS, 100 percent.”" } },
    scenes = HideoutBoss.officeScenes(),
  }),
}
