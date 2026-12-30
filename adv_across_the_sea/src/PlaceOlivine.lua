-- Olivine City, the port of Johto: its lighthouse, a GYM without its LEADER,
-- and the road to the beach on the west.
local SILVER_X, SILVER_Y = 10, 12 -- in front of the GYM
local UNSEEN = 8 -- columns from the player
local FENCE, ROAD = 21, 19 -- the last column to the right, and the way up beside it

local function add(walk, count, way)
  for _ = 1, count do walk[#walk + 1] = way end
  return walk
end

-- From column `x`, until the player in `playerX` does not see him: to the
-- right, or up the road where the fence is in the way.  `round`: the player is
-- in front of him.
local function goesAway(x, playerX, round)
  local walk = { "walk", "silver" }
  if round then
    for _, way in ipairs({ "down", "right", "right", "up" }) do walk[#walk + 1] = way end
    x = x + 2
  end
  if playerX + UNSEEN <= FENCE then return add(walk, playerX + UNSEEN - x, "right") end
  return add(add(walk, ROAD - x, "right"), 6, "up")
end

-- What he says, and he goes away.  `come`: how he gets to the player, if he
-- was not there.
local function silver(away, come)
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
    away,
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
  local his = isBeside and x + (way == "left" and 1 or -1) or x
  local look = not isBeside and "up" or way == "left" and "right" or "left"
  return { cells = { { x, y } }, var = "OLIVINE", is = 0,
    steps = silver(goesAway(his, x, isBeside and way == "right"), { come, { "walk", "player", "look " .. look } }) }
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
    tttt.............]....[...........tttttttttt
    tttt..FF,,,,,,FFFF....FFFFFFFFFFFFtttttttttt
    tttt.],,,,,,,,,,,,....[...........tttttttttt
    tttt.],,,,,,,,,,,i....[...........tttttttttt
    tttt.],,..............[...........tttttttttt
    tttt.],,..............[...........tttttttttt
    tttt.]................[.~~~~~~~~~~~~tttttttt
    tttt.]................[.~~~~~~~~~~~~tttttttt
    tttt.]FF..FF.....F....[.~~~~~~~~~~~~ttttttww
    tttt.]................[.~~~~~~~~~~~~ttttttww
    tttt.]................[.~~~~~~~~~~~~ttttttww
    tttt.]................F.~~~~~~~~~~~~ttttttww
    tttt.].....F............~~~~~~~~~~~~ttttttww
    tttt.]..................~~~~~~~~~~~~ttttttww
    .....]..................~~~~~~~~~~~~^^~~~~ww
    FFFFFF.....F............~~~~~~~~~~~~^^~~~~ww
    ............................~~~~~~~~~~wwwwww
    ............................~~~~~~~~~~wwwwww
    yyyyyyyyyy^^~~^^~......~~~..~~~~~~~~~~rrrrww
    yyyyyyyyyy^^~~^^~......~~~.........~~~rrrrww
    ~~~~~~~~~~~~~~~~~......~~~.........~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~.........~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~.........~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~.........~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~~~~~~~~~~~~~~~rrww
    ~~~~~~~~~~~~~~~~~......~~~~~~~~~~~~~~~~~rrww
    rrrrrrrrrrrrrrrr^^~~~~^^rrrrrrrrrrrrrrrrrrww
    rrrrrrrrrrrrrrrr^^~~~~^^rrrrrrrrrrrrrrrrrrww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
    wwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwwww
  ]],
  -- The woods go on to the north, at both sides of ROUTE 39.
  past = { { "t", -12, -12, 56, 12 } },
  connections = {
    { map = "JO_ROUTE_39", dir = "north", offset = 6 },
    { map = "JO_ROUTE_40", dir = "west", offset = 20 },
    { map = "JO_OLIVINE_WOODS", dir = "west", offset = 0 },
  },
  things = {
    { "olivineQuay", 0, 41 }, { "pierMat", 19, 30 },
    { "gym", 7, 11 }, { "gymSign", 14, 11 }, { "coralHome", 24, 11 }, { "sandHome", 29, 11 },
    { "fishersHome", 12, 17 }, { "mart", 18, 19 }, { "harbourCafe", 6, 23 }, { "center", 12, 23 },
    { "lighthouse", 28, 29 }, { "lighthouseLamp", 28, 19 }, { "portHall", 17, 34 },
    { "harbourSign", 20, 26 }, { "harbourSign", 33, 30 }, { "chain", 17, 29 }, { "chain", 18, 29 }, { "chain", 21, 29 },
    { "chain", 22, 29 },
    { "harbourLamp", 22, 26 }, { "harbourLamp", 27, 31 }, { "harbourLamp", 34, 31 },
    { "cargo", 17, 35 }, { "nets", 20, 35 }, { "redParasol", 3, 27 }, { "blueParasol", 7, 27 },
  },
  doors = {
    { 14, 23, "door", to = "JO_OLIVINE_CENTER", at = 1 },
    { 20, 19, "door", to = "JO_OLIVINE_MART", at = 1 },
    { 10, 11, "door", to = "JO_OLIVINE_GYM", at = 1 },
    { 7, 23, "door", to = "JO_OLIVINE_CAFE", at = 1 },
    { 30, 11, "door", to = "JO_OLIVINE_FAMILY_HOUSE", at = 1 },
    { 25, 11, "door", to = "JO_OLIVINE_HEALED_HOUSE", at = 1 },
    { 13, 17, "door", to = "JO_OLIVINE_FISHERS_HOUSE", at = 1 },
    { 31, 27, "door", to = "JO_LIGHTHOUSE_1F", at = 1 },
    { 19, 29, "down", to = "JO_OLIVINE_PORT", at = 1 },
    { 20, 29, "down", to = "JO_OLIVINE_PORT", at = 1, aside = true },
  },
  people = {
    { "silver", SILVER_X, SILVER_Y, "down", hidden = "SILVER_LEFT_OLIVINE", talk = {
      { "ifFacing", "left", yes = silver(goesAway(SILVER_X, SILVER_X + 1, true)),
        no = silver(goesAway(SILVER_X, SILVER_X)) },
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
    { 20, 26, "OLIVINE PORT\nPier of the FAST SHIP" },
    { 33, 30, "OLIVINE LIGHTHOUSE\nIts friends call it GLITTER." },
  },
  scenes = meetings(),
}
