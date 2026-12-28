-- What is under Goldenrod City: a tunnel with a salon and some stalls, the
-- switch room, the warehouse where the DIRECTOR is kept, and the cellar of
-- the DEPT. STORE.
local folder = (...):gsub("[^.]+$", "")
local Plans = require(folder .. "UndergroundPlans")
local Story = require(folder .. "UndergroundStory")
local SwitchDoors = require(folder .. "SwitchDoors")

local TOWN, LIFT = "JO_GOLDENROD_CITY", "JO_GOLDENROD_STORE_LIFT"
local TUNNEL, SWITCHES = "JO_GOLDENROD_UNDERGROUND", "JO_GOLDENROD_SWITCH_ROOM"
local WAREHOUSE, CELLAR = "JO_GOLDENROD_WAREHOUSE", "JO_GOLDENROD_CELLAR"
local MAN, WOMAN, BALL = "OBJ_EVENT_GFX_ROCKET_M", "OBJ_EVENT_GFX_ROCKET_F", "OBJ_EVENT_GFX_ITEM_BALL"
local WORKER = "OBJ_EVENT_GFX_WORKER_M"

local function foe(who, name, x, y, facing, sight, says, hidden)
  return { who, x, y, facing, name = name, trainer = name, sight = sight, hidden = hidden,
    talk = { { "say", says } } }
end

local function rocket(who, name, x, y, facing, sight, says)
  return foe(who, name, x, y, facing, sight, says, "RADIO_ROCKETS_OFF")
end

local function ball(name, x, y, flag, item)
  return { BALL, x, y, "down", name = name, hidden = flag, found = item }
end

local function person(who, x, y, facing, name, talk)
  return { who, x, y, facing, name = name, talk = type(talk) == "table" and talk or { { "say", talk } } }
end

local BOARD = "NO ENTRY BEYOND THIS POINT"

local tunnel = {
  id = TUNNEL,
  mapType = 8,
  song = "MUS_RG_GAME_CORNER",
  room = { walls = "basement", plan = Plans.tunnel, tint = "tunnel" },
  gates = { { "BASEMENT_OPEN", "ironDoor", 18, 6 } },
  things = {
    { "cellarUp", 3, 3 }, { "cellarUp", 3, 35 }, { "darkWay", 18, 6 }, { "noEntry", 19, 6 }, { "cellarDown", 22, 28 },
    { "streetMat", 21, 32 },
    { "plantBox2", 5, 3 }, { "plantBox2", 7, 9 }, { "plantBox2", 2, 11 }, { "flowerBox2", 2, 13 },
    { "plantBox2", 2, 15 }, { "longTable", 6, 11 }, { "longTable", 6, 15 }, { "longTable", 6, 21 },
    { "redSeat", 5, 11 }, { "redSeat", 5, 12 }, { "redSeat", 7, 12 }, { "redSeat", 5, 15 }, { "redSeat", 5, 16 },
    { "redSeat", 7, 16 }, { "redSeat", 5, 21 }, { "redSeat", 5, 22 }, { "redSeat", 7, 22 },
    { "flowerBox1", 7, 14 }, { "flowerBox1", 7, 18 }, { "plantBox2", 7, 19 }, { "flowerBox1", 7, 24 },
    { "plantBox2", 2, 21 }, { "flowerBox2", 2, 23 }, { "plantBox2", 2, 25 },
    { "redSeat", 5, 29 }, { "redSeat", 5, 30 }, { "redSeat", 5, 31 }, { "redSeat", 5, 32 },
  },
  doors = {
    { 3, 3, "ladder", to = SWITCHES, at = 7 },
    { 3, 35, "ladder", to = SWITCHES, at = 4 },
    { 18, 7, "opening", to = TUNNEL, at = 4 },
    { 21, 32, "down", to = TUNNEL, at = 3 },
    { 22, 32, "down", to = TUNNEL, at = 3, aside = true },
    { 22, 28, "ladder", to = SWITCHES, at = 1 },
  },
  people = {
    foe("OBJ_EVENT_GFX_POKE_MANIAC", "eric", 5, 32, "left", 3,
      "…Grumble… I'll have to win at the GAME\nCORNER like everybody else."),
    foe("OBJ_EVENT_GFX_POKE_MANIAC", "teru", 6, 10, "up", 2,
      "I know every type by heart. Pity that\nI only use one."),
    foe("OBJ_EVENT_GFX_POKE_MANIAC", "issac", 3, 28, "right", 3,
      "Get your POKéMON a haircut. It'll love\nyou for it!"),
    foe("OBJ_EVENT_GFX_POKE_MANIAC", "donald", 2, 7, "right", 3,
      "Are you filling your POKéDEX? Talk to\nthe HIKERS. They see everything."),
    ball("coinCase", 7, 26, "UNDERGROUND_COIN_CASE", "ITEM_COIN_CASE"),
    person("OBJ_EVENT_GFX_BALDING_MAN", 7, 12, "left", "bargain", Story.BARGAIN),
    person("OBJ_EVENT_GFX_ROCKER", 7, 15, "left", "older", Story.OLDER),
    person("OBJ_EVENT_GFX_ROCKER", 7, 16, "left", "younger", Story.YOUNGER),
    person("OBJ_EVENT_GFX_OLD_WOMAN", 7, 22, "left", "herbs", { { "shop", "herbs" } }),
  },
  buried = { { 6, 14, "ITEM_PARALYZE_HEAL", hidden = "UNDERGROUND_HIDDEN_HEAL" },
    { 4, 19, "ITEM_SUPER_POTION", hidden = "UNDERGROUND_HIDDEN_POTION" },
    { 17, 9, "ITEM_ANTIDOTE", hidden = "UNDERGROUND_HIDDEN_ANTIDOTE" } },
  signs = { { 18, 7, Story.IRON_DOOR }, { 19, 7, BOARD } },
}

local switches = {
  id = SWITCHES,
  mapType = 8,
  song = "MUS_RG_GAME_CORNER",
  room = { walls = "basement", plan = Plans.switches, tint = "cellar" },
  gates = SwitchDoors.gates(),
  things = {
    { "cellarUp", 24, 3 }, { "lever", 17, 1 }, { "lever", 11, 1 }, { "lever", 3, 1 }, { "redLever", 21, 11 },
    { "darkWay", 23, 9 }, { "darkWay", 24, 9 }, { "cellarDown", 6, 25 }, { "cellarDown", 22, 25 },
    { "plantBox1", 1, 22 }, { "plantBox1", 10, 22 }, { "plantBox1", 1, 29 }, { "plantBox1", 10, 29 },
    { "flowerBox1", 4, 23 }, { "plantBox1", 5, 23 }, { "plantBox1", 6, 23 }, { "flowerBox1", 7, 23 },
    { "plantBox1", 4, 24 }, { "flowerBox2", 4, 25 }, { "flowerBox1", 7, 24 }, { "plantBox2", 7, 25 },
    { "flowerBox1", 19, 23 }, { "plantBox1", 20, 23 }, { "flowerBox1", 21, 23 }, { "plantBox1", 22, 23 },
    { "flowerBox1", 23, 23 }, { "plantBox1", 24, 23 }, { "plantBox2", 19, 24 }, { "flowerBox2", 19, 26 },
    { "flowerBox2", 24, 24 }, { "plantBox2", 24, 26 }, { "streetMat", 5, 29 }, { "streetMat", 21, 29 },
  },
  doors = {
    { 24, 3, "ladder", to = TUNNEL, at = 6 },
    { 23, 10, "opening", to = WAREHOUSE, at = 1 },
    { 24, 10, "opening", to = WAREHOUSE, at = 2 },
    { 6, 25, "ladder", to = TUNNEL, at = 2 },
    { 5, 29, "down", to = TOWN, at = 18 },
    { 6, 29, "down", to = TOWN, at = 18, aside = true },
    { 22, 25, "ladder", to = TUNNEL, at = 1 },
    { 21, 29, "down", to = TOWN, at = 17 },
    { 22, 29, "down", to = TOWN, at = 17, aside = true },
  },
  people = {
    foe("OBJ_EVENT_GFX_FISHER", "duncan", 10, 12, "right", 1,
      "Steal it, and sell it. That's the\nwhole of the trade!", "RADIO_ROCKETS_OFF"),
    foe("OBJ_EVENT_GFX_FISHER", "eddie", 5, 8, "left", 2,
      "They left all this half built. There\nmust be something worth taking!", "RADIO_ROCKETS_OFF"),
    rocket(MAN, "switch1", 18, 2, "down", 3, "I don't get it, either. Begin with the\none at the end, I think…"),
    rocket(MAN, "switch2", 12, 2, "down", 3, "A hint! Change the order, and other\nshutters will move."),
    rocket(MAN, "switch3", 4, 2, "down", 3, "Go wherever you like, then. And get\nlost, for all I care!"),
    rocket(WOMAN, "switch4", 20, 12, "down", 2, "The WAREHOUSE? What for? There's\nnothing at all in there!"),
    person("OBJ_EVENT_GFX_WOMAN_2", 4, 27, "down", "passer1",
      "There are shops down there, and people\nwho want to fight. I'm not going!"),
    person("OBJ_EVENT_GFX_POKE_MANIAC", 20, 27, "down", "passer2",
      "Somebody wanted a battle with me down\nthere. Watch out!"),
    ball("ball1", 2, 12, "SWITCH_SMOKE_BALL", "ITEM_SMOKE_BALL"),
    ball("ball2", 15, 9, "SWITCH_FULL_HEAL", "ITEM_FULL_HEAL"),
    { "silver", 24, 3, "down", name = "silver", hidden = "SILVER_OFF_UNDERGROUND" },
  },
  buried = { { 9, 9, "ITEM_MAX_POTION", hidden = "SWITCH_HIDDEN_POTION" },
    { 2, 8, "ITEM_REVIVE", hidden = "SWITCH_HIDDEN_REVIVE" } },
  signs = { { 17, 1, SwitchDoors.switch(1) }, { 11, 1, SwitchDoors.switch(2) }, { 3, 1, SwitchDoors.switch(3) },
    { 21, 11, SwitchDoors.emergency() } },
  scenes = Story.silverScenes(),
}

-- Crates side by side: { x, y, wide, high } each, in piles of two.
local function crates(piles, things)
  for _, pile in ipairs(piles) do
    for y = pile[2], pile[2] + pile[4] - 1, 2 do
      for x = pile[1], pile[1] + pile[3] - 1 do things[#things + 1] = { "crates", x, y } end
    end
  end
  return things
end

local warehouse = {
  id = WAREHOUSE,
  mapType = 8,
  song = "MUS_RG_ROCKET_HIDEOUT",
  room = { walls = "basement", plan = Plans.warehouse },
  things = crates({ { 2, 3, 2, 4 }, { 10, 3, 4, 2 }, { 10, 7, 4, 2 }, { 10, 9, 2, 2 }, { 6, 15, 2, 2 },
    { 12, 15, 6, 2 } }, { { "cellarUp", 17, 3 }, { "streetMat", 2, 13 },
    { "vent", 5, 0 }, { "vent", 13, 0 }, { "wallPhone", 9, 0 } }),
  doors = {
    { 2, 13, "down", to = SWITCHES, at = 2 },
    { 3, 13, "down", to = SWITCHES, at = 3 },
    { 17, 3, "ladder", to = CELLAR, at = 1 },
  },
  people = {
    rocket(MAN, "store1", 9, 9, "up", 3, "We'll wait for GIOVANNI as long as it\ntakes. And we'll do what it takes!"),
    rocket(MAN, "store2", 8, 16, "up", 3, "GIOVANNI… Forgive me! I lost against a\nkid!"),
    rocket(MAN, "store3", 14, 4, "right", 3, "Hyuck hyuck! You did it to me again! I\nwon't forget that face."),
    { "OBJ_EVENT_GFX_GENTLEMAN", 12, 9, "left", name = "director", hidden = "RADIO_ROCKETS_OFF",
      talk = Story.DIRECTOR },
    ball("ball1", 18, 16, "WAREHOUSE_ETHER", "ITEM_MAX_ETHER"),
    ball("ball2", 13, 10, "WAREHOUSE_TAUNT", "ITEM_TM12"),
    ball("ball3", 2, 2, "WAREHOUSE_ULTRA_BALL", "ITEM_ULTRA_BALL"),
  },
  signs = {},
}

local cellar = {
  id = CELLAR,
  mapType = 8,
  song = "MUS_RG_CELADON",
  room = { walls = "basement", plan = Plans.cellar },
  gates = { { "CARD_KEY_GIVEN", "crateRow", 16, 5 }, { "CARD_KEY_GIVEN", "crateStack", 10, 9 },
    { "CARD_KEY_GIVEN", "crateStack", 4, 11 }, { "CARD_KEY_GIVEN", "crateStack", 10, 13 } },
  things = crates({ { 4, 3, 2, 2 }, { 6, 9, 2, 2 }, { 6, 11, 2, 2 }, { 14, 9, 4, 2 }, { 16, 15, 2, 2 } },
    { { "cellarDown", 17, 3 }, { "liftDoor", 9, 4 }, { "vent", 3, 0 }, { "vent", 14, 0 } }),
  doors = {
    { 17, 3, "ladder", to = WAREHOUSE, at = 3 },
    { 9, 5, "opening", to = LIFT, at = 1, aside = true },
    { 10, 5, "opening", to = LIFT, at = 1, aside = true },
  },
  people = {
    ball("ball1", 10, 16, "CELLAR_ETHER", "ITEM_ETHER"),
    ball("ball2", 14, 3, "CELLAR_COIN", "ITEM_AMULET_COIN"),
    ball("ball3", 6, 4, "CELLAR_HEAL", "ITEM_BURN_HEAL"),
    ball("ball4", 15, 16, "CELLAR_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    person(WORKER, 9, 11, "up", "worker1", "Hey! We work down here so that nobody\nsees us. Don't stand in the way!"),
    person(WORKER, 4, 9, "right", "worker2", "If somebody looks at me, I can't work.\nGo on, off with you!"),
    person(WORKER, 6, 14, "right", "worker3", "What's on the floor is rubbish. Take\nit, if you want it!"),
    { "OBJ_EVENT_GFX_MACHOKE", 7, 8, "down", name = "machoke",
      talk = { { "cry", "MACHOKE" }, { "say", "MACHOKE: Maaacho!" } } },
  },
  signs = {},
}

return { tunnel, switches, warehouse, cellar }
