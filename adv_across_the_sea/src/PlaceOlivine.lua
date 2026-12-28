-- Olivine City, the port of Johto: its lighthouse, a GYM without its LEADER,
-- and the road to the beach on the west.
local SILVER_X, SILVER_Y = 10, 12 -- in front of the GYM
local AWAY = 8 -- steps until he is not seen

local function add(walk, count, way)
  for _ = 1, count do walk[#walk + 1] = way end
  return walk
end

-- What he says, and he goes away to the right; `down`: whether the player is
-- in his way.  `come`: how he gets to the player, if he was not there.
local function silver(come, down)
  local steps = {
    { "walk", "silver", "!", "wait" },
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "say", "SILVER: …You again?\\p"
      .. "Don't make that face. I don't waste\nmy time on weaklings like you.\\p"
      .. "And speaking of weaklings, the LEADER\nof this GYM isn't here.\\p"
      .. "She's up in the LIGHTHOUSE, nursing a\nsick POKéMON. Boo-hoo!\\p"
      .. "A POKéMON that can't battle is of no\nuse. Let it go and be done with it!\\p"
      .. "Go and train in the LIGHTHOUSE. Maybe\nyou'll be a little less weak." },
    { "song", "MUS_RG_RIVAL_EXIT" },
    add(down and { "walk", "silver", "down" } or { "walk", "silver" }, AWAY, "right"),
    { "leave", "silver" },
    { "set", "SILVER_LEFT_OLIVINE" },
    { "var", "OLIVINE", 1 },
    { "song" },
  }
  for i, step in ipairs(come or {}) do table.insert(steps, 2 + i, step) end
  return steps
end

-- He comes to the cell above the player's or, in his own row, beside it.
local function meets(x, y)
  local isBeside = y == SILVER_Y
  local steps, way = math.abs(x - SILVER_X) - (isBeside and 1 or 0), x < SILVER_X and "left" or "right"
  local come = add({ "walk", "silver" }, steps, way)
  if not isBeside then come[#come + 1] = "look down" end
  local look = not isBeside and "up" or way == "left" and "right" or "left"
  return { cells = { { x, y } }, var = "OLIVINE", is = 0,
    steps = silver({ come, { "walk", "player", "look " .. look } }, isBeside and way == "right") }
end

local function meetings()
  local out = { meets(8, SILVER_Y), meets(12, SILVER_Y) }
  for x = 6, 14 do out[#out + 1] = meets(x, SILVER_Y + 1) end
  return out
end

return {
  id = "JO_OLIVINE_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_VERMILLION",
  border = "w",
  grid = [[
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttttt.]....[.tttttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttttttttttttt,,.]....[.,,tttttttttttttttttt
    tttt,,................,...........tttttttttt
    tttt,,f,,,,,,,FFFF....FFFFFFFFFFFFtttttttttt
    tttt,]f,,,,,,,,ff,....[,,,,,,,,,,,tttttttttt
    tttt,],,,,,,,,,f,i....[,,,,,,,,,,,tttttttttt
    tttt,]................[...........tttttttttt
    tttt,]................[...........tttttttttt
    tttt,]ff..f,,,,,,,......,,,,,,f,,,tttttttttt
    tttt,]f,..f,,,,,,,......,,,,f,,f,,tttttttttt
    tttt,]FF..FF,,,,,F......~~~~~~~~~~~~ttttttww
    tttt,],,..,,,,,,,,......~ww~~~~~~~~~ttttttww
    tttt,]..................~~~~~~~~~~~~ttttttww
    tttt,]..................~~~~~~~~~~~~ttttttww
    tttt,],,,,,F,,,,,,......~~~~~~~~~~w~ttttttww
    tttt,],,,,,,,,,,,,......~~~~~~~~~~~~ttttttww
    ,,,,,],,,,,,,,,,,,......~~~~~~~~~~~~~~~~~~ww
    FFFFFF,,,,,,,,,,,,......~~~~~~~~~~~~~~~~~~ww
    ....................................wwwwwwww
    ....................................wwwwwwww
    yyyyyyyyyy~~~~~~~......~~~..,,,,,,,f~~rrrrww
    yyyyyyyyyy~~~~~~~......~~~..,,,,,,,,~~rrrrww
    ~~~~~~~~~~~~~~~~~......~~~..,,,,,,,f~w~~rrww
    ~~~~~~~ww~~~~~~~~......~~~..........~~~~rrww
    ~~~~~~~~~~~wwwww~,,,,,,~~~..........~~~~rrww
    ~~~~~~~~~~~wwwww~,,,,,,~~~..........~w~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~w~~~~~~~~~~~~~~~rrww
    ~~~~w~~~~~~~~~~w~,,,,,,~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~,,,,,,~~~~~~~www~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~~~~~www~~~~~~~rrww
    rrrrrrrrrrrrrrrrwwwwwwwwrrrrrrrrrrrrrrrrrrww
    rrrrrrrrrrrrrrrrwwwwwwwwrrrrrrrrrrrrrrrrrrww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
  ]],
  connections = {
    { map = "JO_ROUTE_39", dir = "north", offset = 6 },
    { map = "JO_ROUTE_40", dir = "west", offset = 20 },
  },
  things = {
    { "olivineQuay", 0, 41 }, { "pierMat", 19, 29 }, { "towel", 5, 27 }, { "towel", 1, 26 },
    { "gym", 7, 11 }, { "gymSign", 14, 11 }, { "coralHome", 24, 11 }, { "sandHome", 29, 11 },
    { "fishersHome", 12, 17 }, { "mart", 18, 19 }, { "harbourCafe", 6, 23 }, { "center", 12, 23 },
    { "lighthouse", 28, 29 }, { "lighthouseLamp", 28, 19 }, { "portHall", 17, 34 },
    { "harbourSign", 21, 26 }, { "harbourSign", 33, 31 }, { "chain", 17, 29 }, { "chain", 22, 29 },
    { "harbourLamp", 24, 14 }, { "harbourLamp", 17, 14 }, { "harbourLamp", 11, 23 }, { "harbourLamp", 22, 26 },
    { "harbourLamp", 27, 31 }, { "harbourLamp", 35, 31 }, { "harbourLamp", 35, 24 },
    { "anchor", 25, 15 }, { "bench", 28, 14 }, { "flowerTub", 33, 14 }, { "flowerTub", 17, 26 }, { "cargo", 17, 28 },
    { "nets", 10, 17 }, { "cargo", 17, 35 }, { "nets", 20, 35 }, { "redParasol", 3, 27 }, { "blueParasol", 8, 27 },
    { "fishingBoat", 11, 31 }, { "sailingBoat", 30, 35 }, { "rowingBoat", 25, 17 }, { "rowingBoat", 7, 29 },
    { "buoy", 37, 28 }, { "buoy", 17, 37 }, { "buoy", 20, 37 }, { "buoy", 23, 37 }, { "buoy", 4, 33 },
    { "gullPost", 24, 32 }, { "gullPost", 15, 33 }, { "gullPost", 37, 31 }, { "gullPost", 34, 20 },
  },
  doors = {
    { 14, 23, "door", to = "JO_OLIVINE_CENTER", at = 1 },
    { 20, 19, "door", to = "JO_OLIVINE_MART", at = 1 },
    { 10, 11, "door", to = "JO_OLIVINE_GYM", at = 1 },
    { 7, 23, "door", to = "JO_OLIVINE_CAFE", at = 1 },
    { 30, 11, "door", to = "JO_OLIVINE_FAMILY_HOUSE", at = 1 },
    { 25, 11, "door", to = "JO_OLIVINE_HEALED_HOUSE", at = 1 },
    { 13, 17, "door", to = "JO_OLIVINE_FISHERS_HOUSE", at = 1 },
    { 31, 29, "door", to = "JO_LIGHTHOUSE_1F", at = 1 },
    { 19, 29, "down", to = "JO_OLIVINE_PORT", at = 1 },
    { 20, 29, "down", to = "JO_OLIVINE_PORT", at = 1, aside = true },
  },
  people = {
    { "silver", SILVER_X, SILVER_Y, "down", hidden = "SILVER_LEFT_OLIVINE", talk = {
      { "ifFacing", "left", yes = silver(nil, true), no = silver() },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 26, 29, "right", name = "lookout", talk = {
      { "ifIs", "AMPHY", 2, yes = {
        { "say", "The light is back! Now no ship will\nlose its way." },
      }, no = {
        { "say", "A dark road is dangerous, but the sea\nat night is far worse!\\p"
          .. "Without the light of the LIGHTHOUSE\nno ship can sail." },
      } },
    } },
    { "OBJ_EVENT_GFX_BOY", 20, 13, "left", name = "boy", restless = true, talk = {
      { "say", "Is that a POKéDEX? Wow! How many are\nin it?" },
    } },
    { "OBJ_EVENT_GFX_SAILOR", 17, 23, "up", name = "singer", wanders = true, talk = {
      { "say", "Oh, how sweet is the sea! And the sun\ngoing down on it!\\p"
        .. "Sing with me! Yo-ho-ho!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 7, 25, "down", name = "girl", talk = {
      { "say", "The beach is that way, on ROUTE 40.\\p"
        .. "With SURF you can go on to CIANWOOD,\nacross the sea." },
    } },
  },
  signs = {
    { 14, 11, "OLIVINE CITY POKéMON GYM\nLEADER: JASMINE\\pA girl with a heart of steel" },
    { 17, 11, "OLIVINE CITY\nThe port closest to foreign lands" },
    { 21, 26, "OLIVINE PORT\nPier of the FAST SHIP" },
    { 33, 31, "OLIVINE LIGHTHOUSE\nIts friends call it GLITTER." },
  },
  scenes = meetings(),
}
