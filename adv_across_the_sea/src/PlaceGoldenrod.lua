-- Goldenrod City, the biggest one of Johto, by the sea.  While TEAM ROCKET has
-- the RADIO TOWER, its people stay at home (src/RadioNews.lua).
local CornerPrizes = require((...):gsub("[^.]+$", "") .. "CornerPrizes")
local ROCKET, HERS = "OBJ_EVENT_GFX_ROCKET_M", "OBJ_EVENT_GFX_ROCKET_F"

local function guard(who, x, y, facing, says)
  return { who, x, y, facing, name = "rocket" .. x, hidden = "RADIO_ROCKETS_OFF", talk = { { "say", says } } }
end

-- He sells what he knows for coins, on two days of the week, to who has won
-- at the LEAGUE.
local SELLS = CornerPrizes.steps("streetMoves",
  "You won at the LEAGUE, didn't you?\nI know three moves worth having.\\pThey cost 4000 COINS. Which one?")
local MOVES = {
  { "ifSet", "CHAMPION", yes = {
    { "ifDay", "wednesday", yes = SELLS, no = { { "ifDay", "saturday", yes = SELLS, no = {
      { "say", "I play on every other day. Come back\non WEDNESDAY or on SATURDAY!" },
    } } } },
  }, no = {
    { "say", "Do you play? I do. I know the best\nmoves there are, too.\\p"
      .. "I'd only teach them to somebody who\nhas won at the LEAGUE." },
  } },
}

return {
  id = "JO_GOLDENROD_CITY",
  mapType = 2, -- a city
  song = "MUS_RG_CELADON",
  border = "t",
  grid = [[
    wwwwwwwwtttttttttttttttttttttttttttttttttttttttttttttttt
    wwwwwwwwtttttttttttttttttttttttttttttttttttttttttttttttt
    wwwwwwwwttttttssssssssssssssssssssssssssssssss,,,,,,tttt
    wwwwwwwwttttttssssssssssssssssssssssssssssssss,ff,,,tttt
    wwwwwwwwttttttssssssssssssssssssssssssssssssss,,,,,,tttt
    wwwwwwwwttttttssssssssssssssssssssssssssssssss,ff,,,tttt
    wwwwwwwwttttttssssssssssssssssssssssssssssssss,,,,,htttt
    wwwwwwwwttttttssssssssssssssssssssssssssssbsssssssshtttt
    wwrrwwwwttttssssssssssssssssssssssssssssssssssssssshtttt
    wwrrwwwwttttssssssssssssssssssssssssssssssssssssssshtttt
    wwwwwwww~~hsssssssssssssssssssssssssssssssssssssssshtttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hsssssssssssssssshhhsssshhhhhhhhhhhhhhhhhhtttt
    wwwwwwww~~hsssssssssssssssssssssssssssssssssssssssssssss
    wwwwwwww~~hsssssssssssssssssssssssssssssssssssssssssssss
    wwwwrrww~~hsssssssssssssssshhhsssshhhhhhhhhhhhhhhhhhtttt
    wwwwrrww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwrr~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwrr~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hhhhhssssssssssssssssssssssssssssssssssssstttt
    wwrrwwww~~~~~~sssssssssssssssssssssssssssssssssssssstttt
    wwrrwwww~~~~~~sssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~~~~~sssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~~~~~sssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hhhhhssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwrrww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwrrww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwrrwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwrrwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hssssssssssssssssssssssssssssssssssssssssstttt
    wwwwwwww~~hhhhhhhhhhhhhhhhhhhhsssshhhhhhhhhhhhhhhhhhtttt
    wwwwwwww~~sssssssssssssssssssssssssssssssssssssssssstttt
  ]],
  -- In the order they are drawn: who is further back, first.
  things = {
    { "mainStreet", 30, 44 }, { "streetNorthWest", 18, 11 }, { "streetNorthEast", 34, 11 }, { "streetWest", 12, 21 },
    { "streetEast", 34, 21 }, { "streetSouthWest", 24, 37 }, { "streetSouthEast", 34, 37 },
    { "track", 26, 15 },
    { "track", 28, 15 }, { "track", 34, 15 }, { "track", 36, 15 }, { "track", 38, 15 }, { "track", 40, 15 },
    { "track", 42, 15 }, { "track", 44, 15 }, { "track", 46, 15 }, { "track", 48, 15 }, { "track", 50, 15 },
    { "track", 52, 15 }, { "track", 54, 15 }, { "crossing", 30, 15 }, { "crossing", 32, 15 },
    -- North of the railway.
    { "flatsBack", 35, 3 }, { "flats", 14, 5 }, { "brickFlats", 19, 6 }, { "cityHouse", 25, 4 }, { "flats", 47, 5 },
    { "cityGate", 29, 5 }, { "flowerShop", 42, 6 }, { "cityHouse", 14, 7 }, { "undergroundHut", 18, 7 },
    { "slimHouse", 22, 7 }, { "nameTent", 24, 8 }, { "cityGym", 35, 8 }, { "cityHome", 47, 10 },
    -- Down to the second street.
    { "station", 18, 17 }, { "radioTower", 11, 19 }, { "cityHouse", 36, 19 }, { "terrace", 40, 19 },
    { "offices", 47, 21 },
    -- West: a row of houses hides the lanes behind it.
    { "cityHouse", 14, 26 }, { "terrace", 18, 26 }, { "gameCorner", 22, 26 }, { "houseTop", 24, 31 },
    { "billsHome", 11, 32 }, { "cityHouse", 17, 32 }, { "slimHouse", 21, 32 }, { "cityCenter", 24, 35 },
    { "cityHouse", 11, 38 }, { "undergroundHut", 17, 38 }, { "slimHouse", 21, 38 }, { "flatsWall", 23, 43 },
    { "brickTower", 11, 44 }, { "cityHouse", 15, 44 }, { "terrace", 19, 44 },
    -- East: the BIKE SHOP is at the end of an alley.
    { "flatsBack", 35, 25 }, { "houseBack", 40, 25 }, { "cityHome", 46, 26 }, { "deptStore", 35, 35 },
    { "slimHouse", 44, 32 }, { "slimHouse", 49, 32 }, { "slimFlats", 49, 38 }, { "bikeShop", 44, 37 },
    { "cityHouse", 35, 44 }, { "flatsWall", 39, 43 }, { "cityHouse", 44, 44 }, { "terrace", 48, 44 },
    { "citySign", 28, 6 }, { "citySign", 18, 19 }, { "citySign", 23, 9 }, { "citySign", 25, 18 },
    { "citySign", 47, 38 }, { "citySign", 27, 27 }, { "citySign", 34, 35 }, { "citySign", 21, 8 },
    { "citySign", 20, 39 }, { "citySign", 34, 12 }, { "citySign", 46, 7 }, { "cityGymSign", 34, 8 },
    { "cityArch", 30, 44 }, { "lamp", 29, 9 }, { "lamp", 35, 12 }, { "lamp", 29, 19 }, { "lamp", 34, 23 },
    { "lamp", 29, 30 }, { "lamp", 34, 39 }, { "lamp", 29, 41 }, { "lamp", 34, 18 },
  },
  doors = {
    { 26, 35, "door", to = "JO_GOLDENROD_CENTER", at = 1 },
    { 38, 8, "door", to = "JO_GOLDENROD_GYM", at = 1 },
    { 26, 8, "door", to = "JO_GOLDENROD_NAMES_HOUSE", at = 1 },
    { 43, 6, "door", to = "JO_GOLDENROD_FLOWER_SHOP", at = 1 },
    { 22, 17, "door", to = "JO_GOLDENROD_STATION", at = 1 },
    { 45, 37, "door", to = "JO_GOLDENROD_BIKE_SHOP", at = 1 },
    { 47, 26, "door", to = "JO_GOLDENROD_FRIENDS_HOUSE", at = 1 },
    { 37, 35, "door", to = "JO_GOLDENROD_STORE_1F", at = 1 },
    { 41, 35, "door", to = "JO_GOLDENROD_STORE_1F", at = 2 },
    { 25, 26, "door", to = "JO_GOLDENROD_GAME_CORNER", at = 1 },
    { 48, 10, "door", to = "JO_GOLDENROD_POINTS_HOUSE", at = 1 },
    { 14, 19, "door", to = "JO_RADIO_TOWER_1F", at = 1 },
    { 31, 5, "opening", to = "JO_ROUTE_35_GATE", at = 1 },
    { 30, 5, "opening", to = "JO_ROUTE_35_GATE", at = 1, aside = true },
    { 32, 5, "opening", to = "JO_ROUTE_35_GATE", at = 1, aside = true },
    { 33, 5, "opening", to = "JO_ROUTE_35_GATE", at = 1, aside = true },
    { 19, 7, "opening", to = "JO_GOLDENROD_SWITCH_ROOM", at = 8 },
    { 18, 38, "opening", to = "JO_GOLDENROD_SWITCH_ROOM", at = 5 },
    { 12, 32, "door", to = "JO_GOLDENROD_BILLS_HOUSE", at = 1 },
  },
  connections = {
    { map = "JO_ROUTE_34", dir = "south", offset = 14 },
  },
  people = {
    { "OBJ_EVENT_GFX_FAT_MAN", 12, 21, "up", hidden = "CITY_AWAY", talk = {
      { "say", "The old RADIO TOWER creaked. You could\nhear it in the news!\\p"
        .. "So they built this one. Isn't it\ntall?" },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 31, 26, "down", restless = true, hidden = "CITY_AWAY", talk = {
      { "say", "There's a new BIKE SHOP, they told me.\\p"
        .. "I've been all over the city. Where did\nthey put it?" },
    } },
    { "OBJ_EVENT_GFX_BALDING_MAN", 21, 27, "left", hidden = "CITY_AWAY", talk = {
      { "ifSet", "PLAIN_BADGE", yes = {
        { "say", "That man in black was a real one? One\nof TEAM ROCKET?\\pAnd I laughed at him…" },
      }, no = {
        { "say", "There's a man dressed in black by the\nTOWER. Like TEAM ROCKET!\\pSome people never grow up." },
      } },
    } },
    { "OBJ_EVENT_GFX_WORKER_M", 20, 18, "right", name = "black", hidden = "SCOUT_GONE", talk = {
      { "say", "…So this is the RADIO TOWER.\\p…What do you want? Out of the way!" },
    } },
    { "OBJ_EVENT_GFX_LASS", 21, 9, "down", restless = true, hidden = "CITY_AWAY", talk = {
      { "say", "The man in that house looks at the\nnames of your POKéMON.\\p"
        .. "He can even give them another one!" },
    } },
    { "OBJ_EVENT_GFX_LITTLE_BOY", 33, 18, "right", wanders = true, hidden = "CITY_AWAY", talk = {
      { "say", "He he he…\\pThey caught me playing in the cellar\nof the DEPT. STORE!" },
    } },
    { "moveTutor", 23, 27, "down", name = "moves", hidden = "CITY_AWAY", talk = MOVES },
    { "OBJ_EVENT_GFX_YOUNGSTER", 28, 38, "right", restless = true, hidden = "CITY_AWAY", talk = {
      { "say", "This city is huge! I've been here for\na week, and I still get lost." },
    } },
    { "OBJ_EVENT_GFX_OLD_WOMAN", 22, 33, "left", hidden = "CITY_AWAY", talk = {
      { "say", "I come from the south, on foot. In my\nday there was nothing here but sea." },
    } },
    guard(ROCKET, 17, 21, "down", "The RADIO TOWER is closed! Orders of\nTEAM ROCKET. Go home!"),
    guard(HERS, 23, 19, "down", "The trains don't run today. Nobody\ncomes in, and nobody goes out."),
    guard(ROCKET, 31, 10, "down", "Take over the TOWER and… What was\nnext? It's a secret, anyway!"),
    guard(ROCKET, 31, 30, "right", "Out of the way! TEAM ROCKET is\nworking here!"),
    guard(HERS, 33, 24, "left", "Did you hear us on the radio? Weren't\nwe wonderful?"),
    guard(ROCKET, 21, 39, "up", "The UNDERGROUND? There's nothing down\nthere. Nothing at all! Go away!"),
    guard(ROCKET, 43, 12, "left", "GIOVANNI must have heard us by now. He\nhas to come back!"),
  },
  signs = {
    { 28, 6, "ROUTE 35 through the gate" },
    { 18, 19, "GOLDENROD CITY RADIO TOWER" },
    { 23, 9, "NAME RATER\\pLet him hear what you call your\nPOKéMON!" },
    { 25, 18, "GOLDENROD CITY STATION\\pTHE MAGNET TRAIN" },
    { 47, 38, "The world is one long cycle path!\nBIKE SHOP" },
    { 27, 27, "Here everybody plays!\nGOLDENROD CITY GAME CORNER" },
    { 34, 35, "Everything for you and your POKéMON!\nGOLDENROD CITY DEPT. STORE" },
    { 21, 8, "UNDERGROUND ENTRANCE" },
    { 20, 39, "UNDERGROUND ENTRANCE" },
    { 34, 12, "GOLDENROD CITY\\pBig, bright and never quiet." },
    { 46, 7, "Everything's in bloom!\nFLOWER SHOP" },
    { 34, 8, "GOLDENROD CITY POKéMON GYM\nLEADER: WHITNEY\\pThe prettiest girl there is!" },
  },
}
