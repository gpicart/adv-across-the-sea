-- Violet City: SPROUT TOWER at the end of its avenue between two ponds, the
-- GYM, EARL's academy, and the way south to Route 32.
local WayLists = require((...):gsub("[^.]+$", "") .. "WayLists")
local times, step = WayLists.times, WayLists.step

-- EARL goes round on himself.
local function spin()
  local ways = { "walk", "earl" }
  for _, way in ipairs({ "down", "left", "up", "right" }) do step(ways, "look " .. way, "wait") end
  return ways
end

-- From where he stands, (13, 32), to the door of his academy, (30, 33), with
-- the player behind him.  `way`: the one to his place from the player's, who
-- is not walked through: he goes to the right first when they are below.
local function toAcademy(way)
  local aside = way == "left" and 0 or 1
  return step({ "follow", "earl", way }, times(aside, "right"), "down", "down", times(17 - aside, "right"))
end

return {
  id = "JO_VIOLET_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_CELADON",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttttttttttttttt,,,,,,,,tttttttttttttttttt
    tttttttt,,,,,,tttttt,,,,,,,,tttttttttttttttttt
    tttttttt,,,,,,tttttt,,,,,,,,tttttttttttttttttt
    tttttttt,f,,,,tttttt,,,,,,,,tttttttttttttttttt
    tttttttt,ff,,,tttttt,i,,,,,,tttttttttttttttttt
    ________ttoooooooo,,,,,,,,,,,,ooooootttttttttt
    ________ttoooooooo,,,,,,,,,,,,ooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttoooooooooooooooooooooooooo,,,,tttttt
    tttttt__ttoooooooooooooooooooooooooo,,,,tttttt
    tttttt__ttoooooooooooooooooooooooooo,,,,tttttt
    tttttt__ttoooooooooooooooooooooooooo,,,,tttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    tttttt__ttooooooooooooooooooooooooootttttttttt
    ,,,,,,__tttttttttttt,,____,,tttttttttttttttttt
    ,,,,,,__tttttttttttt,,____,,tttttttttttttttttt
    ,,,,,,__,,,,,,,,,,,,,,____,,,,,,,,tttttttttttt
    ,,,,,,__,,,,,,,,,,,,,,____,,,,,,,,tttttttttttt
    ,,,,,,__,,,,,f,,,,,,,,____f,,,,,,,,,f,tttttttt
    ,,,,,,__,,,,,f,,,,,,,,____f,,,,,,,,,,ftttttttt
    tt______,,,,,,,,,,,,,,____,,,,,,,,,,,,tttttttt
    tt______,,,,,,,,,,,,,,____i,,,,,,,,,,,tttttttt
    tttt,,__________________________bbbb,,tttttttt
    tttt,,__________________________bbbb,btttttttt
    ttttttbb,ff,,,,,,,ff,,__i_______,bbb,b,,,,,,,,
    ttttttbbbbbb,,,,,,f,,,_______,,,,,,,,b,,,,,,,,
    tttttttttttt,,,,,,tttttttt___,,,,,bbtt,,,,,,,,
    tttttttttttt,,bbbbttttttttv_v_,,,,bbtt,,,,,,,,
    tttttttttttt,,ttttttbbbbbb____,,,,bb__________
    tttttttttttt,,tttttt,,,,,,____,,,,,,__________
    tttttttttttt,,tttttt,,,,,,________i___tttttttt
    tttttttttttt,,tttttt,,,,,,____________tttttttt
    tttttttttttt,,,,tttt,,,,,,____ff,,fftttttttttt
    tttttttttttt,,,,tttt,,,,,,____f,,,f,tttttttttt
    tttttttttttt,,,,tttt__________,,bbtttttttttttt
    tttttttttttt,,,itttt__________bbbbtttttttttttt
    tttttttttttttt,,tttttttttttttttttttttttttttttt
    tttttttttttttt,,tttttttttttttttttttttttttttttt
    tttttttttttttt,,tttttttttttttttttttttttttttttt
    tttttttttttttt,,tttttttttttttttttttttttttttttt
  ]],
  things = {
    { "tower", 20, 9 }, { "bridge", 22, 17 }, { "stoneIsle", 20, 21 }, { "bridge", 22, 25 },
    { "pineIsle", 30, 24 }, { "stoneLamp", 19, 12 }, { "stoneLamp", 28, 12 }, { "stoneLamp", 21, 26 },
    { "stoneLamp", 26, 26 }, { "isleLamp", 21, 19 }, { "isleLamp", 26, 19 },
    { "gym", 16, 33 }, { "gymSign", 15, 33 }, { "mart", 8, 33 }, { "oldHome", 1, 31 },
    { "academy", 27, 33 }, { "center", 29, 41 }, { "oldHome", 20, 45 }, { "sideGate", 38, 41 },
  },
  doors = {
    { 31, 41, "door", to = "JO_VIOLET_CENTER", at = 1 },
    { 10, 33, "door", to = "JO_VIOLET_MART", at = 1 },
    { 19, 33, "door", to = "JO_VIOLET_GYM", at = 1 },
    { 30, 33, "door", to = "JO_VIOLET_ACADEMY", at = 1 },
    { 23, 9, "door", to = "JO_SPROUT_TOWER_1F", at = 1 },
    { 2, 31, "door", to = "JO_VIOLET_NAMES_HOUSE", at = 1 },
    { 21, 45, "door", to = "JO_VIOLET_TRADES_HOUSE", at = 1 },
    { 38, 40, "right", to = "JO_ROUTE_31_GATE", at = 1 },
    { 24, 9, "door", to = "JO_SPROUT_TOWER_1F", at = 1, leaf = "right", aside = true },
  },
  connections = {
    { map = "JO_ROUTE_32", dir = "south", offset = -4 },
    { map = "JO_ROUTE_36", dir = "west", offset = 4 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 36, 35, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_BALDING_MAN", 13, 32, "down", name = "earl", hidden = "EARL_INSIDE", restless = true, talk = {
      { "say", "Hello! TRAINER you are, yes?\\pThe GYM LEADER, have you beaten?" },
      { "ifSet", "ZEPHYR_BADGE", yes = {
        { "say", "Ooh! Very well done, that is!\\pStill, more to learn there always is." },
      }, no = {
        { "say", "No? Then study, you must!\nWonderful at teaching, I am." },
      } },
      { "say", "To my academy come!\nBehind me, stay you must." },
      { "song", "MUS_RG_FOLLOW_ME" },
      spin(),
      { "ifFacing", "left", yes = { toAcademy("left") }, no = {
        { "ifFacing", "up", yes = { toAcademy("up") }, no = {
          { "ifFacing", "down", yes = { toAcademy("down") }, no = { toAcademy("right") } },
        } },
      } },
      spin(),
      { "walk", "earl", "look left" },
      { "say", "My academy, this is! Come in, and\nmuch you will learn." },
      { "sound", "SE_DOOR" },
      { "walk", "earl", "up" },
      { "leave", "earl" },
      { "song" },
      { "set", "EARL_INSIDE" },
      { "clear", "EARL_OUTSIDE" },
    } },
    { "OBJ_EVENT_GFX_LASS", 28, 44, "down", wanders = true, talk = {
      { "say", "They say there are ghosts in SPROUT\nTOWER when it gets dark.\\p"
        .. "NORMAL-type moves go right through\nthem! I'm not going in there." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 24, 30, "left", talk = {
      { "ifSet", "ZEPHYR_BADGE", yes = {
        { "say", "Is that a ZEPHYRBADGE?\nThen you're the real thing!" },
      }, no = {
        { "say", "A TRAINER? Go and try the GYM.\\p"
          .. "Whoever beats FALKNER can go\nanywhere. That's what I hear." },
      } },
    } },
    { "OBJ_EVENT_GFX_OLD_MAN_1", 17, 36, "up", talk = {
      { "say", "FALKNER is a fine LEADER.\\p"
        .. "The GYM was his father's. He looks\nafter it, and his father's birds." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 5, 34, "down", restless = true, talk = {
      { "say", "I saw a tree that wiggles!\\p"
        .. "I touched it and it danced. Nobody\nbelieves me. It's on the road north." },
    } },
    { "fruitTree", 14, 45, "down", talk = { { "fruit", "TREE_VIOLET", "ITEM_RAWST_BERRY" } } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 9, 9, "down", name = "ball1", hidden = "VIOLET_BALL", found = "ITEM_PP_UP" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 38, 17, "down", name = "ball2", hidden = "VIOLET_CANDY", found = "ITEM_RARE_CANDY" },
  },
  buried = { { 37, 30, "ITEM_HYPER_POTION", hidden = "VIOLET_HIDDEN_POTION" } },
  signs = {
    { 24, 36, "VIOLET CITY\n“It smells of days gone by.”" },
    { 34, 42, "East, ROUTE 31 and CHERRYGROVE.\nNorth, SPROUT TOWER." },
    { 15, 33, "VIOLET CITY POKéMON GYM\nLEADER: FALKNER\\pElegant master of the birds" },
    { 21, 11, "SPROUT TOWER\n“Here POKéMON are the masters.”" },
    { 26, 33, "EARL'S POKéMON ACADEMY" },
    { 15, 47, "ROUTE 32\nAZALEA TOWN to the south" },
  },
  scenes = {},
}
