-- INDIGO PLATEAU, where Johto's TRAINERS and Kanto's come to the same LEAGUE,
-- and its POKéMON CENTER: both are Kanto's own (src/OwnMaps.lua, `like`).
local SilverWeek = require((...):gsub("[^.]+$", "") .. "SilverWeek")
local CENTER, INSIDE = "FR_INDIGO_PLATEAU_POKEMON_CENTER_1F", 8
local PLATEAU, OWN_CENTER = "JO_LEAGUE_PLATEAU", "JO_LEAGUE_CENTER"

local BACK = { { "go", "JO_VICTORY_ROAD", 15, 4 } }

local ABRA = {
  { "say", "Are you here for the ELITE FOUR?\nAre you sure you're ready?\\p"
    .. "If you'd rather train some more, my\nABRA can take you home." },
  { "ask", "Do you want to go home now?", yes = {
    { "say", "All right. Think of your house,\nas clearly as you can…" },
    { "cry", "ABRA" },
    { "say", "ABRA: Aabra…" },
    { "sound", "SE_WARP_IN" },
    { "go", "JO_NEW_BARK_TOWN", 30, 12 },
  }, no = { { "say", "As you like. Good luck in there!" } } },
}

return {
  {
    id = PLATEAU,
    mapType = 1,
    like = "FR_INDIGO_PLATEAU_EXTERIOR",
    doors = {
      { 11, 18, "landing", to = "JO_VICTORY_ROAD", at = 10 },
      { 11, 6, "door", to = OWN_CENTER, at = 1 },
    },
    people = {},
    signs = {},
    scenes = { { cells = { { 10, 19 }, { 11, 19 }, { 12, 19 } }, var = "LEAGUE_ROOM", is = 0, steps = BACK } },
  },
  {
    id = OWN_CENTER,
    mapType = INSIDE,
    like = CENTER,
    heal = 11,
    healAt = { 13, 12 },
    doors = {
      { 11, 16, "down", to = PLATEAU, at = 2 },
      { 4, 1, "door", to = "JO_WILLS_ROOM", at = 2 },
    },
    people = {
      { "OBJ_EVENT_GFX_NURSE", 13, 10, "down", same = { CENTER, 2 } },
      { "OBJ_EVENT_GFX_CLERK", 0, 7, "right", talk = { { "shop", "league" } } },
      { "OBJ_EVENT_GFX_COOLTRAINER_F", 6, 5, "left", name = "cooltrainer", talk = {
        { "say", "In the LEAGUE the ELITE FOUR put you\nto the test, one after the other.\\p"
          .. "You have to beat them all. If you\nlose, you start again from the first!" },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 17, 14, "up", name = "teleporter", talk = ABRA },
      { "abra", 16, 14, "down", talk = { { "cry", "ABRA" }, { "say", "ABRA: Aabra…" } } },
      { "silver", SilverWeek.CENTER.x, SilverWeek.CENTER.y, "up", hidden = "SILVER_OFF_CENTER",
        talk = SilverWeek.AT_THE_LEAGUE },
    },
    signs = {},
    arrives = SilverWeek.CENTER_ARRIVES,
    scenes = { { cells = { SilverWeek.CENTER.door }, var = "SILVER_WAITS", is = 1, steps = SilverWeek.AT_THE_DOOR } },
  },
}
