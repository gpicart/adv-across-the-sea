-- Olivine City's lighthouse: six floors (src/TowerFloor.lua), and at the top
-- JASMINE with AMPHY, the AMPHAROS that lights the sea and is ill.  Some
-- corners are only reached by falling through a hole.
local folder = (...):gsub("[^.]+$", "")
local LighthouseRooms = require(folder .. "LighthouseRooms")
local SideStairs = require(folder .. "SideStairs")
local TowerFloor = require(folder .. "TowerFloor")
local WayLists = require(folder .. "WayLists")
local TOWN = "JO_OLIVINE_CITY"
local FINISH = { "hall", [6] = "lantern" } -- src/LighthouseWalls.lua; the rest have boards

local function id(number) return "JO_LIGHTHOUSE_" .. number .. "F" end

-- Through the holes of a floor to the same cell of the one below.
local function falls(number)
  local out = {}
  for i, cell in ipairs(TowerFloor.holes("lighthouse" .. number)) do
    out[i] = { cells = { cell }, var = "GYM_FLOOR", is = 0, steps = {
      { "sound", "SE_FALL" },
      { "go", id(number - 1), cell[1], cell[2] },
    } }
  end
  return out
end

-- `ways`: its stairs, { way (src/SideStairs.lua), column, row, floor, which of
-- its doors }.
local function floor(number, ways, more)
  local name, things, doors = "lighthouse" .. number, {}, more.doors or {}
  for _, row in ipairs(LighthouseRooms[number]) do things[#things + 1] = row end
  for _, hole in ipairs(TowerFloor.holes(name)) do
    if hole[1] % 2 == 0 then things[#things + 1] = { "brokenBoards", hole[1], hole[2] } end
  end
  for _, way in ipairs(ways) do
    local stairs, kind = SideStairs.at("lighthouse", way[1], way[2], way[3])
    things[#things + 1] = stairs
    doors[#doors + 1] = { way[2], way[3], kind, to = id(way[4]), at = way[5] }
  end
  return { id = id(number), mapType = 8, song = "MUS_RG_POKE_TOWER", things = things, doors = doors,
    room = { walls = "lighthouse", plan = TowerFloor.plan(name), floor = FINISH[number] or "deck" },
    people = more.people, signs = more.signs or {}, buried = more.buried, scenes = falls(number), gates = more.gates }
end

local function ball(x, y, flag, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", hidden = flag, found = item }
end

local DOWN = WayLists.times(6, "down")

-- She turns to the player, on whichever side they are.
local THANKS = { "ifFacing", "up", yes = { { "walk", "jasmine", "look down", "wait" } }, no = {
  { "ifFacing", "down", yes = { { "walk", "jasmine", "look up", "wait" } },
    no = { { "walk", "jasmine", "look left", "wait" } } },
} }

-- And to the ladder: round AMPHY if the player is in the way.
local LEAVES = { "ifFacing", "up", yes = {
  { "walk", "jasmine", "up", "right", "right", "down", "down", "down", "down", "left", "down", "down", "down", "down" },
}, no = { WayLists.step({ "walk", "jasmine" }, DOWN, "right", "down") } }

local JASMINE = {
  { "ifItem", "ITEM_SECRETPOTION", yes = {
    { "say", "JASMINE: …Is that… the medicine?\nWill it make AMPHY well?" },
    { "take", "ITEM_SECRETPOTION" },
    { "got", "{PLAYER} handed JASMINE\nthe SECRETPOTION." },
    { "say", "JASMINE: …Um, please don't take it\nbadly…\\pAMPHY only eats what I give it…" },
    { "walk", "jasmine", "look right", "wait" },
    { "walk", "amphy", "look left", "wait" },
    { "heal" },
    { "say", "JASMINE: AMPHY… How do you feel?" },
    { "cry", "AMPHAROS" },
    { "walk", "amphy", "hop left", "hop left" },
    { "say", "AMPHY: Palu! Palulu!" },
    { "set", "JASMINE_OFF_TOWER" },
    { "sound", "SE_SWITCH" },
    { "gates" },
    { "say", "The great lamp shines again!" },
    THANKS,
    { "say", "JASMINE: …Oh, what a relief…\\p"
      .. "Thank you. Thank you so very much.\\pNow I can go back to the GYM…" },
    { "var", "AMPHY", 2 },
    LEAVES,
    { "walk", "amphy", "look down" },
    { "sound", "SE_EXIT" },
    { "leave", "jasmine" },
    { "clear", "JASMINE_OFF_GYM" },
  }, no = { { "ifIs", "AMPHY", 1, yes = {
    { "say", "JASMINE: The PHARMACY is in CIANWOOD,\nacross the sea from ROUTE 40…\\p"
      .. "…AMPHY, hold on a little longer!" },
  }, no = {
    { "say", "JASMINE: …This POKéMON has always lit\nup the sea at night.\\p"
      .. "…But all of a sudden it fell ill, and\nit can hardly breathe…\\p"
      .. "…They say there's a wonderful PHARMACY\nin CIANWOOD…\\p"
      .. "But it's far across the sea, and I\ncan't leave AMPHY alone…" },
    { "ask", "…Could you bring me a medicine from\nthere? Please?", yes = {
      { "var", "AMPHY", 1 },
      { "say", "JASMINE: …Thank you… We'll wait for\nyou here." },
    }, no = {
      { "say", "JASMINE: …I understand…\\p…AMPHY, hold on!" },
    } },
  } } } },
}

local AMPHY = {
  { "ifIs", "AMPHY", 2, yes = {
    { "cry", "AMPHAROS" },
    { "say", "AMPHY: Palu! Palulu!\\pIts tail shines like a star." },
  }, no = {
    { "cry", "AMPHAROS", "weak" },
    { "say", "AMPHY: …Pa… paloo…\\pIt breathes with great effort." },
  } },
}

return {
  floor(1, { { "UpLeft", 1, 10, 2, 1 } }, {
    doors = { { 8, 17, "down", to = TOWN, at = 8 }, { 9, 17, "down", to = TOWN, at = 8, aside = true } },
    people = {
      { "OBJ_EVENT_GFX_SAILOR", 6, 2, "down", name = "greeter", talk = {
        { "say", "Everybody comes to train in here, so\ngetting to the top isn't easy." },
      } },
      { "OBJ_EVENT_GFX_OLD_WOMAN", 14, 9, "left", name = "granny", talk = {
        { "say", "Long ago it was POKéMON that lit the\nsea by night.\\p"
          .. "This LIGHTHOUSE was built to thank\nthem." },
      } },
    },
  }),
  floor(2, { { "DownLeft", 1, 12, 1, 3 }, { "UpLeft", 3, 2, 3, 2 } }, {
    people = {
      { "OBJ_EVENT_GFX_SAILOR", 7, 3, "right", name = "huey", trainer = "huey", sight = 4, talk = {
        { "say", "What strength! Wouldn't you like to\ncome to sea with me?" },
      } },
      { "OBJ_EVENT_GFX_GENTLEMAN", 12, 4, "up", name = "alfred", trainer = "alfred", sight = 1, talk = {
        { "say", "The POKéMON at the top keeps the light\nburning.\\p"
          .. "But I hear it's ill, and no ordinary\nmedicine will do." },
      } },
    },
  }),
  floor(3, { { "UpLeft", 11, 3, 4, 1 }, { "DownLeft", 1, 4, 2, 2 }, { "UpLeft", 7, 5, 4, 4 } }, {
    people = {
      { "OBJ_EVENT_GFX_YOUNGSTER", 1, 9, "up", name = "theo", trainer = "theo", sight = 3, talk = {
        { "say", "How on earth do you get up? I want to\nsee how the POKéMON is, and I can't." },
      } },
      { "OBJ_EVENT_GFX_GENTLEMAN", 11, 5, "right", name = "preston", trainer = "preston", sight = 4, talk = {
        { "say", "JASMINE used to have ROCK POKéMON.\nONIX and the like." },
      } },
      { "OBJ_EVENT_GFX_SAILOR", 7, 2, "down", name = "terrell", trainer = "terrell", sight = 1, talk = {
        { "say", "Every time I'm back in OLIVINE I drop\nby the GYM.\\p"
          .. "The LEADER changed her type, and\nnobody told me!" },
      } },
      ball(6, 2, "LIGHTHOUSE_ETHER", "ITEM_ETHER"),
    },
  }),
  floor(4, { { "DownRight", 12, 2, 3, 1 }, { "UpLeft", 1, 5, 5, 2 }, { "UpRight", 7, 6, 5, 3 },
    { "DownLeft", 7, 4, 3, 3 } }, {
    people = {
      { "OBJ_EVENT_GFX_SAILOR", 5, 14, "left", name = "kent", trainer = "kent", sight = 4, talk = {
        { "say", "Speaking of illness, in CIANWOOD\nthere's a very good PHARMACY." },
      } },
      { "OBJ_EVENT_GFX_LASS", 9, 2, "down", name = "connie", trainer = "connie", sight = 3, talk = {
        { "say", "You're right. If my POKéMON were hurt\nI'd stay with it, too.\\p"
          .. "I hope it gets well, and that JASMINE\ncan come back." },
      } },
    },
  }),
  floor(5, { { "UpRight", 8, 14, 6, 1 }, { "DownLeft", 1, 4, 4, 2 }, { "DownLeft", 7, 6, 4, 3 } }, {
    people = {
      { "OBJ_EVENT_GFX_SAILOR", 6, 11, "right", name = "ernest", trainer = "ernest", sight = 3, talk = {
        { "say", "Being strong isn't enough for a\nLEADER. You need a heart, too." },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 6, 3, "left", name = "denis", trainer = "denis", sight = 4, talk = {
        { "say", "My POKéMON learned to FLY in CIANWOOD.\\p"
          .. "I lost, so I'm going to fly far away\nover the sea…" },
      } },
      ball(13, 12, "LIGHTHOUSE_CANDY", "ITEM_RARE_CANDY"),
      ball(4, 15, "LIGHTHOUSE_REPEL", "ITEM_SUPER_REPEL"),
      ball(0, 13, "LIGHTHOUSE_BALL", "ITEM_GREAT_BALL"),
    },
    buried = { { 1, 13, "ITEM_HYPER_POTION", hidden = "LIGHTHOUSE_HIDDEN_POTION" } },
  }),
  floor(6, { { "DownRight", 7, 14, 5, 1 } }, {
    -- The lamp is AMPHY's: dark until it is well.
    gates = { { "JASMINE_OFF_TOWER", "lampsShade", 0, 6 }, { "JASMINE_OFF_TOWER", "darkLamp", 3, 8 } },
    people = {
      { "jasmine", 6, 8, "down", hidden = "JASMINE_OFF_TOWER", talk = JASMINE },
      { "ampharos", 7, 8, "down", name = "amphy", talk = AMPHY },
      ball(1, 4, "LIGHTHOUSE_POTION", "ITEM_SUPER_POTION"),
    },
    signs = { { 5, 10, "The great lamp of the lighthouse." } },
  }),
}
