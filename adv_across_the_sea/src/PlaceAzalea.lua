-- Azalea Town: KURT's house, the well of the SLOWPOKE, the GYM among trees and
-- the charcoal makers.  The gate of Ilex Forest is in the west.
local WEST = 11 -- the column where Silver catches up with the player
local COMES_FROM = { x = 17, y = 12 }

local function times(count, way)
  local out = {}
  for i = 1, count do out[i] = way end
  return out
end

local function walk(who, ...)
  local out = { "walk", who }
  for _, list in ipairs({ ... }) do
    for _, word in ipairs(type(list) == "table" and list or { list }) do out[#out + 1] = word end
  end
  return out
end

-- Silver, who has heard that TEAM ROCKET lost.
local function silver(y)
  local rows = y - COMES_FROM.y
  local steps = {
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "clear", "SILVER_OFF_AZALEA" },
    { "appear", "silver" },
    { "walk", "player", "look right", "!", "wait" },
    walk("silver", times(math.abs(rows), rows > 0 and "down" or "up"), times(COMES_FROM.x - WEST - 1, "left")),
    { "say", "SILVER: …Tell me something.\\p"
      .. "They say TEAM ROCKET is back, and\nthat you beat them. You!\\p"
      .. "I don't believe a word of it.\nShow me!" },
    { "fight", "silver2", won = { { "say", "SILVER: …Humph! Useless POKéMON.\\p"
      .. "You won because they're weak. That's\nall there is to it." } },
      lost = { { "say", "SILVER: …Humph! I knew it was a lie." } } },
    { "say", "SILVER: I can't stand the weak.\nPeople, POKéMON, all the same.\\p"
      .. "And TEAM ROCKET is the worst! So big\nwhen they're many, and alone…\\p"
      .. "I'll finish them myself.\nKeep out of my way." },
    { "song", "MUS_RG_RIVAL_EXIT" },
    walk("silver", times(COMES_FROM.x - WEST, "right")),
    { "leave", "silver" },
    { "set", "SILVER_OFF_AZALEA" },
    { "var", "AZALEA", 2 },
    { "song" },
  }
  return { cells = { { WEST, y } }, var = "AZALEA", is = 1, steps = steps }
end

local YAWN = { { "say", "SLOWPOKE: …\\p… … … Yawn?" } }

return {
  id = "JO_AZALEA_TOWN",
  mapType = 1, -- a town
  song = "MUS_RG_FUCHSIA",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttt^^tttt^^^^^^^^^^
    tttttttttttttttttttttttttttttt^^tttt^^^^^^^^^^
    ttttttttttttf,,,,,,,^^tt^^,,,,tttttt^^^^^^^^^^
    ttttttttttttf,,,,,,,^^tt^^,,,,tttttt^^^^^^^^^^
    tttttttttttt,,,,,,,,,,,,,,,,,,tt^^,,,,,,tttt^^
    tttttttttttt,,,,,,,,,,,,,,,,,,tt^^,,,,,,tttt^^
    ,,,,,,,,^^tt,,..,,tt,,,,,,....tttt,,,,,,tttttt
    ,,,,,,,,^^ttvv..vvtt,,,,,,....tttt,i,,,,tttttt
    ,,,,,,,,,f,f,,..,ftt,,,,,,....ff,,,,,,,,tt^^tt
    ,,,,,,,,FFFF,,..iftt,,,,,i....,,,,ff,,,,tt^^tt
    ..............................,,,,f,,,,,tttttt
    ..............................,,,,vvv,vvtttttt
    tttttttttttt..,,,,,,,,..,,,,,,,,tt,,,,,,tttttt
    tttttttttttt..,,,,,,,,..,,,,,,,,tt,,,,,,tttttt
    tttttttttttt..,,,,,,,,..,,,,,,,,tt,,,,,,,,,,,,
    tttttttttttt..,,,,,,,,..,i,,,,,,tt,,,,,,,,,,,,
    tttttttttttt..,,,,,,,,........^^ttff..........
    tttttttttttt..,,,,,,,i........^^tt,f..........
    tttttttttttt............,ftt^^tttttttttttttttt
    tttttttttttt............fftt^^tttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "kurtsHome", 13, 7 }, { "center", 20, 11 }, { "mart", 26, 7 }, { "gym", 14, 19 }, { "gymSign", 21, 19 },
    { "kiln", 26, 17 }, { "logs", 18, 6 }, { "logs", 31, 15 }, { "well", 36, 10 }, { "sideGate", 1, 13 },
  },
  doors = {
    { 14, 7, "door", to = "JO_KURTS_HOUSE", at = 1 },
    { 22, 11, "door", to = "JO_AZALEA_CENTER", at = 1 },
    { 28, 7, "door", to = "JO_AZALEA_MART", at = 1 },
    { 17, 19, "door", to = "JO_AZALEA_GYM", at = 1 },
    { 27, 17, "door", to = "JO_CHARCOAL_KILN", at = 1 },
    { 37, 10, "opening", to = "JO_SLOWPOKE_WELL_B1F", at = 1 },
    { 8, 12, "left", to = "JO_AZALEA_GATE", at = 2 },
  },
  connections = {
    { map = "JO_ROUTE_33", dir = "east", offset = 4 },
  },
  people = {
    { "OBJ_EVENT_GFX_ROCKET_M", 37, 11, "down", name = "guard", hidden = "WELL_OPEN", talk = {
      { "say", "It's dangerous down there, so I'm\nkeeping everybody out.\\pAren't I nice?" },
    } },
    { "OBJ_EVENT_GFX_ROCKET_M", 17, 20, "down", name = "gymGuard", hidden = "ROCKETS_GONE", talk = {
      { "say", "Ever tasted a SLOWPOKETAIL? They say\nit's delicious!\\p"
        .. "The GYM? Closed. BUGSY's busy looking\nfor some lost POKéMON." },
    } },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 27, 12, "up", talk = {
      { "ifSet", "ROCKETS_GONE", yes = {
        { "say", "The SLOWPOKE are back!\\p"
          .. "Knowing them, they may not even have\nnoticed that they were away." },
      }, no = {
        { "say", "There isn't a SLOWPOKE left in town.\\p"
          .. "And somebody is selling their TAILS.\nWhat are we coming to?" },
      } },
    } },
    { "OBJ_EVENT_GFX_WOMAN_1", 21, 17, "left", wanders = true, talk = {
      { "say", "Have you come for KURT's BALLS?\\p"
        .. "People cross all of JOHTO for them." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 13, 11, "up", talk = {
      { "say", "ILEX FOREST begins behind that gate.\\p"
        .. "A tree is in the way in there. The\ncharcoal maker's POKéMON can CUT it." },
    } },
    { "silver", COMES_FROM.x, COMES_FROM.y, "left", hidden = "SILVER_OFF_AZALEA", talk = {
      { "say", "SILVER: …" },
    } },
    { "OBJ_EVENT_GFX_SLOWPOKE", 14, 21, "left", name = "slowpoke1", hidden = "SLOWPOKE_AWAY", talk = YAWN },
    { "OBJ_EVENT_GFX_SLOWPOKE", 26, 10, "right", name = "slowpoke2", hidden = "SLOWPOKE_AWAY", talk = YAWN },
    { "OBJ_EVENT_GFX_SLOWPOKE", 35, 11, "left", name = "slowpoke3", hidden = "SLOWPOKE_AWAY", talk = YAWN },
    { "OBJ_EVENT_GFX_SLOWPOKE", 21, 16, "down", name = "slowpoke4", hidden = "SLOWPOKE_AWAY", talk = YAWN },
    { "fruitTree", 12, 6, "down", talk = { { "fruit", "TREE_AZALEA", "ITEM_WHITE_APRICORN" } } },
  },
  buried = { { 37, 8, "ITEM_FULL_HEAL", hidden = "AZALEA_HIDDEN_HEAL" } },
  signs = {
    { 25, 11, "AZALEA TOWN\n“Where people and POKéMON get on.”" },
    { 16, 11, "KURT'S HOUSE" },
    { 21, 19, "AZALEA TOWN POKéMON GYM\nLEADER: BUGSY\\pWho knows all about BUG POKéMON" },
    { 35, 9, "SLOWPOKE WELL\\pWhen a SLOWPOKE yawns, it rains. This\nis where it ended a great drought." },
    { 25, 17, "CHARCOAL KILN" },
  },
  scenes = { silver(12), silver(13) },
}
