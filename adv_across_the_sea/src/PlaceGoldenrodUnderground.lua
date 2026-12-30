-- What is under Goldenrod City: a tunnel with a salon and some stalls, the
-- switch room, the warehouse where the DIRECTOR is kept, and the cellar of
-- the DEPT. STORE.
local folder = (...):gsub("[^.]+$", "")
local Haircuts = require(folder .. "Haircuts")
local Plans = require(folder .. "UndergroundPlans")
local SideStairs = require(folder .. "SideStairs")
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

local function person(who, x, y, facing, name, talk, hidden)
  return { who, x, y, facing, name = name, hidden = hidden,
    talk = type(talk) == "table" and talk or { { "say", talk } } }
end

local basementStairs, basementDoor = SideStairs.at("iron", "DownRight", 23, 27)

local BOARD = "NO ENTRY BEYOND THIS POINT"

local tunnel = {
  id = TUNNEL,
  mapType = 8,
  song = "MUS_RG_GAME_CORNER",
  arrives = Haircuts.ARRIVES,
  room = { walls = "underground", plan = Plans.tunnel, floor = "arcade",
    zones = { { 17, 24, 9, 10, "works" }, { 6, 11, 2, 3, "boards" }, { 6, 15, 2, 3, "salon" },
      { 6, 21, 2, 4, "straw" } } },
  gates = { { "BASEMENT_OPEN", "ironDoor", 18, 6 } },
  things = {
    -- From the street to the first stall.
    { "notePosterLeft", 2, 0 }, { "streetUp", 3, 0 }, { "ballPoster", 5, 0 }, { "drinksMachine", 5, 2 },
    { "lightTube", 6, 6 }, { "cityMap", 8, 6 }, { "storeAdvert", 11, 6 }, { "lightTube", 15, 6 },
    { "darkWay", 18, 6 }, { "noEntry", 19, 6 }, { "trafficCone", 19, 8 }, { "redDrum", 19, 9 }, { "fuseBox", 17, 6 },
    { "palmWall", 2, 10 }, { "wallBench", 2, 12 }, { "capsules", 2, 14 }, { "canBin", 2, 16 },
    { "treeWall", 2, 20 }, { "wallBench", 2, 22 }, { "palmWall", 2, 24 }, { "canBin", 2, 26 },
    -- The bargains, the salon and the herbs.
    { "junk", 7, 9 }, { "bargainCounter", 6, 11 }, { "blueStool", 5, 11 }, { "blueStool", 5, 12 },
    { "salonPole", 7, 13 }, { "salonCounter", 6, 15 }, { "roseStool", 5, 15 }, { "roseStool", 5, 16 },
    { "salonPole", 7, 17 }, { "herbCabinet", 7, 19 }, { "herbCounter", 6, 21 }, { "greenStool", 5, 21 },
    { "greenStool", 5, 22 }, { "sprouts", 7, 24 },
    { "tealSeat", 5, 29 }, { "tealSeat", 5, 30 }, { "tealSeat", 5, 31 }, { "tealSeat", 5, 32 },
    -- The hall of the southern stairs.
    { "lightTube", 6, 32 }, { "streetUp", 8, 32 }, { "cityMap", 10, 32 },
    { "palmWall", 11, 34 },
    -- Behind the iron door.
    { "fuseBox", 20, 24 }, { "ventGrille", 22, 24 }, { "redDrum", 19, 25 }, basementStairs,
    { "drainGrate", 19, 27 }, { "smallCrates", 24, 32 }, { "streetMat", 21, 33 },
  },
  doors = {
    { 3, 3, "ladder", to = SWITCHES, at = 7 },
    { 8, 35, "ladder", to = SWITCHES, at = 4 },
    { 18, 7, "opening", to = TUNNEL, at = 4 },
    { 21, 33, "down", to = TUNNEL, at = 3 },
    { 22, 33, "down", to = TUNNEL, at = 3, aside = true },
    { 23, 27, basementDoor, to = SWITCHES, at = 1 },
    { 4, 3, "ladder", to = SWITCHES, at = 7, aside = true },
    { 9, 35, "ladder", to = SWITCHES, at = 4, aside = true },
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
    person("OBJ_EVENT_GFX_ROCKER", 7, 15, "left", "older", Story.OLDER, "OLDER_BARBER_OFF"),
    person("OBJ_EVENT_GFX_ROCKER", 7, 16, "left", "younger", Story.YOUNGER, "YOUNGER_BARBER_OFF"),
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
  room = { walls = "underground", plan = Plans.switches, floor = "works", zones = { { 0, 18, 27, 13, "arcade" } } },
  gates = SwitchDoors.gates(),
  things = {
    { "ironUp", 24, 0 }, { "switch1", 17, 0 }, { "switch2", 11, 0 }, { "switch3", 3, 0 }, { "switchSOS", 21, 10 },
    { "darkWay", 23, 9 }, { "darkWay", 24, 9 }, { "fuseBox", 22, 0 }, { "ventGrille", 15, 0 }, { "fuseBox", 1, 0 },
    { "ventGrille", 9, 0 }, { "redDrum", 6, 1 }, { "redDrum", 1, 11 }, { "trafficCone", 26, 2 },
    { "puddle", 13, 4 }, { "puddle", 8, 13 }, { "drainGrate", 4, 8 }, { "drainGrate", 15, 13 },
    -- The hall of the southern stairs, and that of the northern ones.
    { "lightTube", 2, 20 }, { "coinsAdvert", 4, 20 }, { "cityMap", 7, 20 }, { "palmWall", 1, 21 },
    { "palmWall", 10, 21 }, { "bladesWall", 1, 28 }, { "bladesWall", 10, 28 }, { "shopsDown", 4, 23 },
    { "streetMat", 5, 29 }, { "storeAdvert", 18, 20 }, { "lightTube", 21, 20 }, { "cityMap", 24, 20 },
    { "treeWall", 17, 21 }, { "treeWall", 26, 21 }, { "shopsDownWide", 19, 23 },
    { "bladesWall", 19, 26 }, { "bladesWall", 24, 26 }, { "streetMat", 21, 29 },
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
    { 5, 25, "ladder", to = TUNNEL, at = 2, aside = true },
    { 21, 25, "ladder", to = TUNNEL, at = 1, aside = true },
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
    ball("ball2", 15, 8, "SWITCH_FULL_HEAL", "ITEM_FULL_HEAL"),
    { "silver", 24, 3, "down", name = "silver", hidden = "SILVER_OFF_UNDERGROUND" },
  },
  buried = { { 9, 9, "ITEM_MAX_POTION", hidden = "SWITCH_HIDDEN_POTION" },
    { 2, 8, "ITEM_REVIVE", hidden = "SWITCH_HIDDEN_REVIVE" } },
  signs = { { 17, 1, SwitchDoors.switch(1) }, { 11, 1, SwitchDoors.switch(2) }, { 3, 1, SwitchDoors.switch(3) },
    { 21, 11, SwitchDoors.emergency() } },
  scenes = Story.silverScenes(),
}

local storeStairs, storeDoor = SideStairs.at("iron", "UpRight", 17, 3)
local cellarStairs, cellarDoor = SideStairs.at("iron", "DownRight", 17, 2)

local warehouse = {
  id = WAREHOUSE,
  mapType = 8,
  song = "MUS_RG_ROCKET_HIDEOUT",
  room = { walls = "underground", plan = Plans.warehouse, floor = "store" },
  things = {
    { "rocketCrate", 2, 3 }, { "cartons", 2, 5 }, { "storeRack", 10, 3 }, { "woodCrate", 10, 9 },
    { "smallCrates", 12, 9 }, { "drums", 10, 11 }, { "drums", 6, 18 }, { "rocketCrate", 12, 18 },
    { "woodCrate", 14, 18 }, { "cartons", 16, 18 }, storeStairs, { "streetMat", 2, 16 },
    { "ventGrille", 5, 0 }, { "ventGrille", 13, 0 }, { "fuseBox", 9, 0 }, { "drainGrate", 8, 16 },
  },
  doors = {
    { 2, 16, "down", to = SWITCHES, at = 2 },
    { 3, 16, "down", to = SWITCHES, at = 3 },
    { 17, 3, storeDoor, to = CELLAR, at = 1 },
  },
  people = {
    rocket(MAN, "store1", 9, 11, "up", 3, "We'll wait for GIOVANNI as long as it\ntakes. And we'll do what it takes!"),
    rocket(MAN, "store2", 8, 19, "up", 3, "GIOVANNI… Forgive me! I lost against a\nkid!"),
    rocket(MAN, "store3", 14, 4, "right", 3, "Hyuck hyuck! You did it to me again! I\nwon't forget that face."),
    { "OBJ_EVENT_GFX_GENTLEMAN", 12, 11, "left", name = "director", hidden = "RADIO_ROCKETS_OFF",
      talk = Story.DIRECTOR },
    ball("ball1", 18, 19, "WAREHOUSE_ETHER", "ITEM_MAX_ETHER"),
    ball("ball2", 13, 12, "WAREHOUSE_TAUNT", "ITEM_TM12"),
    ball("ball3", 2, 2, "WAREHOUSE_ULTRA_BALL", "ITEM_ULTRA_BALL"),
  },
  signs = {},
}

local cellar = {
  id = CELLAR,
  mapType = 8,
  song = "MUS_RG_CELADON",
  room = { walls = "underground", plan = Plans.cellar, floor = "cellar" },
  gates = { { "CARD_KEY_GIVEN", "lowBoxes", 16, 7 }, { "CARD_KEY_GIVEN", "cartons", 10, 11 },
    { "CARD_KEY_GIVEN", "woodCrate", 4, 13 }, { "CARD_KEY_GIVEN", "giftBoxes", 10, 17 } },
  things = {
    { "cartons", 4, 3 }, { "giftBoxes", 6, 11 }, { "smallCrates", 6, 13 }, { "storeRack", 14, 11 },
    { "woodCrate", 16, 20 }, cellarStairs, { "liftDoor", 9, 6 }, { "ventGrille", 3, 0 },
    { "fuseBox", 15, 0 }, { "lightTube", 5, 0 }, { "lightTube", 13, 0 },
  },
  doors = {
    { 17, 2, cellarDoor, to = WAREHOUSE, at = 3 },
    { 9, 7, "opening", to = LIFT, at = 1, aside = true },
    { 10, 7, "opening", to = LIFT, at = 1, aside = true },
  },
  people = {
    ball("ball1", 10, 21, "CELLAR_ETHER", "ITEM_ETHER"),
    ball("ball2", 14, 3, "CELLAR_COIN", "ITEM_AMULET_COIN"),
    ball("ball3", 6, 4, "CELLAR_HEAL", "ITEM_BURN_HEAL"),
    ball("ball4", 15, 21, "CELLAR_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    person(WORKER, 9, 13, "up", "worker1", "Hey! We work down here so that nobody\nsees us. Don't stand in the way!"),
    person(WORKER, 4, 11, "right", "worker2", "If somebody looks at me, I can't work.\nGo on, off with you!"),
    person(WORKER, 6, 17, "right", "worker3", "What's on the floor is rubbish. Take\nit, if you want it!"),
    { "OBJ_EVENT_GFX_MACHOKE", 7, 10, "down", name = "machoke",
      talk = { { "cry", "MACHOKE" }, { "say", "MACHOKE: Maaacho!" } } },
  },
  signs = {},
}

return { tunnel, switches, warehouse, cellar }
