-- The WHIRL ISLANDS, under the four of Route 41: a way in on each of them, one
-- big floor below that joins them all, the lake under it and, behind its
-- falls, the hall where LUGIA waits for who brings the SILVER WING.  Little is
-- seen in them without FLASH.
local NW, NE, SW, SE = "JO_WHIRL_ISLAND_NW", "JO_WHIRL_ISLAND_NE", "JO_WHIRL_ISLAND_SW", "JO_WHIRL_ISLAND_SE"
local CAVE, B1F, B2F = "JO_WHIRL_ISLAND_CAVE", "JO_WHIRL_ISLAND_B1F", "JO_WHIRL_ISLAND_B2F"
local CHAMBER, SEA = "JO_WHIRL_ISLAND_CHAMBER", "JO_ROUTE_41"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border = id, 4, "MUS_RG_MT_MOON", "#"
  fields.dark = id ~= CHAMBER
  fields.people, fields.signs, fields.scenes = fields.people or {}, {}, fields.scenes or {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

local RAN = 4 -- what GetBattleOutcome says of who left the battle

-- It is in the water only for who has the wing.  Leaving the battle, it is
-- there again the next time.
local LUGIA = {
  { "say", "Gyaaas!" },
  { "cry", "LUGIA" },
  { "wild", "LUGIA", 60 },
  { "outcome" },
  { "leave", "lugia" },
  { "ifAnswer", RAN, yes = { { "clear", "LUGIA_OFF_ISLANDS" } }, no = { { "set", "LUGIA_MET" } } },
}

-- For who has LUGIA from another region (src/OneOfEach.lua).
local NOBODY = { { "ifSet", "LUGIA_MET", yes = {}, no = { { "ifSet", "LUGIA_CAUGHT", yes = {
  { "walk", "player", "look up" },
  { "say", "The water is still. Whoever slept here\nleft long ago.\\pSomething shines by the shore…" },
  { "item", "ITEM_BIG_PEARL" },
  { "set", "LUGIA_MET" },
}, no = {} } } } }

return {
  cave(NW, {
    grid = [[
      ##########
      ##########
      ##**ccc*##
      ##*ccccc##
      ####cc####
      ####cc####
      ####cc####
      ####cc####
      ##########
      ##########
      ##########
      ##########
      ##########
      ##########
      ##cccccc##
      ##cccccc##
      ##########
      ##########
    ]],
    things = { { "caveExit", 4, 8 }, { "ladderDown", 5, 3 }, { "ladderDown", 3, 15 }, { "ladderUp", 7, 14 } },
    doors = {
      { 5, 7, "down", to = SEA, at = 1 },
      { 5, 3, "ladder", to = B1F, at = 1 },
      { 3, 15, "ladder", to = SW, at = 4 },
      { 7, 15, "ladder", to = CAVE, at = 2 },
    },
  }),
  cave(NE, {
    grid = [[
      ####################
      ####################
      ################cc##
      ################cc##
      ################cc##
      ################*c##
      ########****####cc##
      ########**cc####cc##
      ##ccc}ccccccc}ccc*##
      ##*cc}ccccccc}cc**##
      ##ccc}ccccEuuuuuuE##
      ##ccc}ccccEuuuuuuE##
      ##cc####ccEuuuuuuE##
      ##cc####ccEEEEEnEE##
      ########ccccc}cc####
      ########*cccc}cc####
      ####################
      ####################
    ]],
    things = { { "caveExit", 2, 14 }, { "ladderDown", 17, 3 }, { "ladderDown", 13, 11 } },
    doors = {
      { 3, 13, "down", to = SEA, at = 2 },
      { 17, 3, "ladder", to = B1F, at = 2 },
      { 13, 11, "ladder", to = B1F, at = 3 },
    },
    people = { ball(11, 11, "ball1", "WHIRL_NE_ULTRA_BALL", "ITEM_ULTRA_BALL") },
  }),
  cave(SW, {
    grid = [[
      ####################
      ####################
      ##ccc*####OOOO*ccc##
      ##ccc*####OOOO**cc##
      ##ccccccOOOOOOOOcc##
      ##*cccccOOOOOOOOcc##
      ####cc##############
      ####cc##############
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ##ccccOOOOOOOOcccc##
      ##ccccOOOOOOOOcccc##
      ####################
      ####################
    ]],
    things = { { "caveExit", 4, 8 }, { "ladderDown", 17, 3 }, { "ladderDown", 3, 3 }, { "ladderUp", 3, 14 },
      { "ladderDown", 17, 15 } },
    doors = {
      { 5, 7, "down", to = SEA, at = 3 },
      { 17, 3, "ladder", to = B1F, at = 5 },
      { 3, 3, "ladder", to = B1F, at = 4 },
      { 3, 15, "ladder", to = NW, at = 3 },
      { 17, 15, "ladder", to = B2F, at = 4 },
    },
    people = { ball(15, 2, "ball1", "WHIRL_SW_ULTRA_BALL", "ITEM_ULTRA_BALL") },
  }),
  cave(SE, {
    grid = [[
      ##########
      ##########
      ##########
      ##EuuuuE##
      ##EuuuuE##
      ##EuuuuE##
      ##EEEnEE##
      ####cc####
      ####cc####
      ####cc####
      ####cc####
      ####cc####
      ####cc####
      ####cc####
      ##########
      ##########
      ##########
      ##########
    ]],
    things = { { "caveExit", 4, 14 }, { "ladderDown", 5, 3 } },
    doors = {
      { 5, 13, "down", to = SEA, at = 4 },
      { 5, 3, "ladder", to = B1F, at = 6 },
    },
  }),
  cave(CAVE, {
    grid = [[
      ##########
      ##########
      ######**##
      ######cc##
      ##*ccccc##
      ##*ccccc##
      ##cc######
      ##cc######
      ##cc######
      ##cc######
      ##*c######
      ##cc######
      ##cc######
      ##cc######
      ##########
      ##########
      ##########
      ##########
    ]],
    things = { { "caveExit", 6, 6 }, { "ladderDown", 3, 13 } },
    doors = {
      { 7, 5, "down", to = B1F, at = 9 },
      { 3, 13, "ladder", to = NW, at = 4 },
    },
  }),
  cave(B1F, {
    grid = [[
      ########################################
      ########################################
      ####EuuE########################EuuuuE##
      ####EuuE########################EuuuuE##
      ##EuuuuE####EuuuuuuuuuuE####ccc*EuuuuE##
      ##EuuuuE####EuuuuuuuuuuE####cc**EEEuuE##
      ##EuuuuE##c*EuuuuuuuuuuE####cc####EuuE##
      ##EuuEnE##c*EuuEEEEEEnEE####cc####EuuE##
      ##EuuEccccccEuuE*cccccc}c}cccc####EuuE##
      ##EuuEccc*ccEuuE**ccccc}c}cccc####EuuE##
      ##EuuEcc**ccEuuuuuuEcc######cc####EuuE##
      ##EuuEccc*ccEuuuuuuEKK######cc####EuuE##
      ##EuuE**c}ccEuuuuuuEcc######cccc##EuuE##
      ##EuuE*cc}ccEEEnEEEEKK######cccc##EuuE##
      ##EuuuuEc*cccccccccccccccc{cccc*EuuuuE##
      ##EuuuuEK*cccccccccccccccc{cc***EuuuuE##
      ##EuuuuEcccccc**cc**cc**EuuuuuuuuuuuuE##
      ##EEEuuE**ccc*******cc**EuuuuuuuuuuEEE##
      ##ccEuuE******EuuuuEccEuuuuuuuuuuuuEc*##
      ##ccEuuE******EuuuuEKKEuuuuEEEEEEEEEc*##
      ##ccEuuEEuuuuEEuuuuEccEuuuuE**cccccccc##
      ##ccEEnEEuuuuEEEEcEEc*EuuuuE**cccccccc##
      ##ccccccEuuuuuuEccc*ccEuuuuE*cccEuuEcc##
      ##*cccccEEEnEuuEKKK*ccEEEuuEccccEuuEcc##
      ######*cccccEuuEccccccccEuuEccc*EuuEcc##
      ######****ccEuuEccccccccEEEEccccEuuEcc##
      ##########EuuuuE*ccc***c*ccccc**EuuEc*##
      ##########EuuuuE*cc**ccc*cccc***EuuEc*##
      ##########EuuuuEcc####c*ccccEuuuuuuEc*##
      ##########EEEEEEcc####ccccccEuuuuEnEcc##
      ########cccccccccc####ccccc*EuuuuEcccc##
      ########ccccccccc*####ccccc*EuuEEEcccc##
      ############cccc########cc**EuuE*cccc*##
      ############cc**########****EEEE*ccc**##
      ########################################
      ########################################
    ]],
    things = { { "ladderUp", 5, 4 }, { "ladderUp", 35, 3 }, { "ladderUp", 29, 8 }, { "ladderUp", 9, 30 },
      { "ladderUp", 23, 30 }, { "ladderUp", 31, 28 }, { "ladderDown", 25, 21 }, { "ladderDown", 13, 27 },
      { "caveWay", 17, 21 } },
    doors = {
      { 5, 5, "ladder", to = NW, at = 2 },
      { 35, 4, "ladder", to = NE, at = 2 },
      { 29, 9, "ladder", to = NE, at = 3 },
      { 9, 31, "ladder", to = SW, at = 3 },
      { 23, 31, "ladder", to = SW, at = 2 },
      { 31, 29, "ladder", to = SE, at = 2 },
      { 25, 21, "ladder", to = B2F, at = 1 },
      { 13, 27, "ladder", to = B2F, at = 2 },
      { 17, 21, "opening", to = CAVE, at = 1 },
    },
    people = {
      ball(7, 13, "ball1", "WHIRL_B1F_FULL_RESTORE", "ITEM_FULL_RESTORE"),
      ball(2, 18, "ball2", "WHIRL_B1F_CARBOS", "ITEM_CARBOS"),
      ball(33, 23, "ball3", "WHIRL_B1F_CALCIUM", "ITEM_CALCIUM"),
      ball(17, 8, "ball4", "WHIRL_B1F_NUGGET", "ITEM_NUGGET"),
      ball(19, 26, "ball5", "WHIRL_B1F_ESCAPE_ROPE", "ITEM_ESCAPE_ROPE"),
      { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", 23, 26, "down", name = "boulder" },
    },
    buried = {
      { 30, 4, "ITEM_RARE_CANDY", hidden = "WHIRL_HIDDEN_RARE_CANDY" },
      { 36, 18, "ITEM_ULTRA_BALL", hidden = "WHIRL_HIDDEN_ULTRA_BALL" },
      { 2, 23, "ITEM_FULL_RESTORE", hidden = "WHIRL_HIDDEN_FULL_RESTORE" },
    },
  }),
  cave(B2F, {
    grid = [[
      ####################
      ####################
      ####################
      ####################
      ####OOccccccOO######
      ####OOccccccOO######
      ####OOOOOOOOOO**####
      ####OOOOOOOOOO**####
      ####**OOOOOOOO######
      ####**OOOOOOOO######
      ####EuuuuuuEOO######
      ####EuuuuuuEOO######
      ####EuuuuuuEOO######
      ####EEEEEEEEOO######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      ############WW######
      #######c####WW######
      ##**OOccccOOOO**####
      ##**OOccccOOOO**####
      ####OOOOOOOOOO######
      ####OOOOOO##########
      ####OOOOOO##########
      ####OOOOOOcccc######
      ######**##cccc######
      ######**############
      ####################
      ####################
    ]],
    things = { { "ladderUp", 11, 4 }, { "ladderUp", 7, 11 }, { "caveWay", 7, 25 }, { "ladderUp", 13, 30 } },
    doors = {
      { 11, 5, "ladder", to = B1F, at = 7 },
      { 7, 12, "ladder", to = B1F, at = 8 },
      { 7, 25, "opening", to = CHAMBER, at = 1 },
      { 13, 31, "ladder", to = SW, at = 5 },
    },
    people = {
      ball(10, 11, "ball1", "WHIRL_B2F_FULL_RESTORE", "ITEM_FULL_RESTORE"),
      ball(6, 4, "ball2", "WHIRL_B2F_MAX_REVIVE", "ITEM_MAX_REVIVE"),
      ball(5, 12, "ball3", "WHIRL_B2F_MAX_ELIXIR", "ITEM_MAX_ELIXIR"),
    },
  }),
  cave(CHAMBER, {
    grid = [[
      ####################
      ####################
      ####################
      ####################
      ########OOOO########
      ########OOOO########
      OO####OOOOOOOO####OO
      OO####OOOOOOOO####OO
      OOOO##OOOOOOOO##OOOO
      OOOO##OOOOOOOO##OOOO
      OO####OOOOOOOO####OO
      OO####OOOOOOOO####OO
      OO######cccc######OO
      OO######cccc######OO
      OOOO############OOOO
      OOOO############OOOO
      ####################
      ####################
    ]],
    things = { { "caveExit", 8, 14 } },
    doors = { { 9, 13, "down", to = B2F, at = 3 } },
    people = {
      { "OBJ_EVENT_GFX_LUGIA", 9, 5, "down", name = "lugia", floats = true, hidden = "LUGIA_OFF_ISLANDS",
        talk = LUGIA },
    },
    arrives = { { "ifSet", "LUGIA_CAUGHT", yes = { { "set", "LUGIA_OFF_ISLANDS" } }, no = {} } },
    scenes = { { cells = { { 8, 12 }, { 9, 12 }, { 10, 12 }, { 11, 12 } }, var = "GYM_FLOOR", is = 0,
      steps = NOBODY } },
  }),
}
