-- The cave of MT. SILVER, over Route 28: a dark hall of high floors, a second
-- one with two falls of water that keep two small rooms, and the top, where
-- somebody waits without a word.
local HALL, FALLS, TOP, ROOMS = "JO_MT_SILVER_1F", "JO_MT_SILVER_2F", "JO_MT_SILVER_TOP", "JO_MT_SILVER_ROOMS"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border = id, 4, "MUS_RG_VICTORY_ROAD", "#"
  fields.dark = id == HALL
  fields.people, fields.signs, fields.scenes = fields.people or {}, {}, {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

-- RED, or LEAF (src/SilverPass.lua), says nothing, wins or loses, and is not
-- there anymore when the light comes back; until the LEAGUE is won again
-- (src/OwnLeague.lua).
local function battle(id)
  return { { "fight", id, won = {
    { "say", "… …" },
    { "dark", { "set", "RED_GONE" }, { "leave", "peak" } },
  } } }
end
local SILENCE = { { "say", "…" }, { "call", "whoWaits", cases = { battle("red"), battle("leaf") } } }

return {
  cave(HALL, {
    grid = [[
      ####################
      ###############c####
      ##EuuuuuuuuuuE*c**##
      ##EuuuuuuuuuuEcc**##
      ##EuuuuuuuuuuEcc**##
      ##EEEnEuuEEEnEccc*##
      ##ccccEuuE*cccccc*##
      ##KKKKEuuEccc***c*##
      ##ccccEuuuuuuuuEc*##
      ##c*ccEuuuuuuuuEcc##
      ##ccccEuuuuuuuuE*c##
      ##KKKKEEnEEEEuuE*c##
      ##ccccccccc*EuuE*c##
      ##******ccccEuuE**##
      ##EuuuuuuEccEuuuuE##
      ##EuuuuuuEKKEuuuuE##
      ##EuuuuuuEccEuuuuE##
      ##EuuEEEnEKKEEEnEE##
      ##EuuE*cccccccccc*##
      ##EuuE**ccccccccc*##
      ##EuuuuuuuuuuEcccc##
      ##EuuuuuuuuuuEKKKK##
      ##EuuuuuuuuuuEcccc##
      ##EEEEEEEEEuuEcc*c##
      ##**ccccc*EuuEcccc##
      ##*cccccccEEnEKKKK##
      ##cc####cccccccccc##
      ##KK####ccccccc***##
      ##cc####ccEuuuuuuE##
      ##cc####ccEuuuuuuE##
      ##ccccc#ccEuuuuuuE##
      ##KKKKK#ccEEEnEEEE##
      ##ccccccccccccccc*##
      ##******ccc*******##
      ####################
      ####################
    ]],
    things = { { "caveExit", 8, 34 }, { "caveWay", 15, 1 } },
    doors = {
      { 9, 33, "down", to = "JO_MT_SILVER", at = 2 },
      { 15, 1, "opening", to = FALLS, at = 1 },
    },
    people = {
      ball(4, 9, "ball1", "SILVER_1F_MAX_ELIXIR", "ITEM_MAX_ELIXIR"),
      ball(15, 29, "ball2", "SILVER_1F_PROTEIN", "ITEM_PROTEIN"),
      ball(5, 30, "ball3", "SILVER_1F_ESCAPE_ROPE", "ITEM_ESCAPE_ROPE"),
      ball(7, 18, "ball4", "SILVER_1F_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    },
    buried = {
      { 16, 23, "ITEM_DIRE_HIT", hidden = "SILVER_1F_HIDDEN_DIRE_HIT" },
      { 17, 12, "ITEM_ULTRA_BALL", hidden = "SILVER_1F_HIDDEN_BALL" },
    },
  }),
  cave(FALLS, {
    grid = [[
      ####WWWW######################
      ####WWWW######################
      ####WWWW######################
      ####WWWW###############u######
      ####WWWW##########EuuuuuuE####
      ####WWWW###U######EuuuuuuE####
      ####OOOOEUUUUU####EuuuuuuE####
      ####OOOOEUUUUUE###EEEnEuuE####
      ####EUUUUUUUUUE###OOOcEuuE####
      ####EUUUUUUUUUE###OOOOEuuE####
      ####EUUUUUUUUUE###WWWWEuuE####
      ####EUUEEEEnEEE###WWWWEEEE####
      ####EUUE**OcOO####WWWW########
      ####EUUE**OOOO####WWWW########
      ####EUUUUUUEOOOOOOOOOO########
      ####EUUUUUUEOOOOOOOOOO########
      ####EUUUUUUUUUUUUUUUUE########
      ####EEEUUUUUUUUUUUUUUE########
      ######EUUUUUUUUUUUUUUE########
      ######EEEEEEEEEEEUUUUE########
      ####cc##########EUUUUE########
      ####*c#######u##EUUUUE########
      ####OOOOEuuuuuuEEUUUUE########
      ####OOOOEuuuuuuEEEEnEE########
      ######OOEuuuuuuEEUUUUEc*######
      ######OOEEEnEuuEEEEnEEc*######
      ######OOOOOcEuuEEuuuuEc*######
      ######OOOOOOEEEEEEEnEEcc######
      ######WWWWWW####cccccccc######
      ######WWWWWW####cccccccc######
      ##**OOOOOOOOOOccccccccccc***##
      ##**OOOOOOOOOO*cccccccccc***##
      ##############################
      ##############################
      ##############################
      ##############################
    ]],
    things = { { "caveExit", 16, 32 }, { "caveWay", 11, 5 }, { "caveWay", 13, 21 }, { "caveWay", 23, 3 } },
    doors = {
      { 17, 31, "down", to = HALL, at = 2 },
      { 11, 5, "opening", to = TOP, at = 1 },
      { 13, 21, "opening", to = ROOMS, at = 1 },
      { 23, 3, "opening", to = ROOMS, at = 2 },
    },
    people = {
      ball(24, 10, "ball1", "SILVER_2F_CALCIUM", "ITEM_CALCIUM"),
      ball(22, 24, "ball2", "SILVER_2F_ULTRA_BALL", "ITEM_ULTRA_BALL"),
      ball(4, 20, "ball3", "SILVER_2F_PP_UP", "ITEM_PP_UP"),
    },
    buried = { { 14, 31, "ITEM_MAX_POTION", hidden = "SILVER_2F_HIDDEN_POTION" } },
  }),
  cave(TOP, {
    grid = [[
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ######EUUUUUUE######
      ######EUUUUUUE######
      ####EuEUUUUUUEuE####
      ####EuEUUUUUUEuE####
      ####EuEUUUUUUEuE####
      ####EuEEEnEEEEuE####
      ####EuuuuuuuuuuE####
      ####EEEuuuuuuEEE####
      ######EuuuuuuE######
      ######EEEuuEEE######
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EuuE########
      ########EEnE########
      ########cccc########
      ########cccc########
      ####################
      ####################
    ]],
    things = { { "caveExit", 8, 34 } },
    doors = { { 9, 33, "down", to = FALLS, at = 2 } },
    people = { { "peak", 9, 10, "down", name = "peak", hidden = "RED_GONE", talk = SILENCE } },
  }),
  cave(ROOMS, {
    grid = [[
      ####################
      ####################
      ####cccccccccccc####
      ####cccccccccccc####
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ####cccccccccccccc##
      ####cccccccccccccc##
      ####cccc############
      ####cccc############
      ####cccc############
      ####cccc############
      ####################
      ####################
    ]],
    things = { { "caveExit", 12, 4 }, { "caveExit", 6, 16 } },
    doors = {
      { 13, 3, "down", to = FALLS, at = 3 },
      { 7, 15, "down", to = FALLS, at = 4 },
    },
    people = {
      ball(6, 3, "ball1", "SILVER_ROOMS_REVIVE", "ITEM_MAX_REVIVE"),
      ball(15, 11, "ball2", "SILVER_ROOMS_RESTORE", "ITEM_FULL_RESTORE"),
    },
  }),
}
