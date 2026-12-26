-- What is under Union Cave: a floor with two ways out into the RUINS OF ALPH,
-- and a lake below it, where a LAPRAS sings on FRIDAYS.
local FIRST, B1F, B2F, RUINS = "JO_UNION_CAVE_1F", "JO_UNION_CAVE_B1F", "JO_UNION_CAVE_B2F", "JO_RUINS_OF_ALPH"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border = id, 4, "MUS_RG_MT_MOON", "#"
  fields.signs, fields.scenes = {}, {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

local function fighter(who, name, x, y, facing, says)
  return { who, x, y, facing, name = name, trainer = name, sight = 3, talk = { { "say", says } } }
end

local LAPRAS = {
  { "cry", "LAPRAS" },
  { "wild", "LAPRAS", 20 },
  { "leave", "lapras" },
  { "set", "LAPRAS_AWAY" },
  { "call", "laprasMet", 1 },
}
local SINGS = {
  { "call", "laprasSings", 1, cases = { { { "clear", "LAPRAS_AWAY" } } }, no = { { "set", "LAPRAS_AWAY" } } },
}

return {
  cave(B1F, {
    grid = [[
      ####################
      ####################
      ##ccc**ccc**########
      ##ccccccccc*########
      ########ccccc*cc**##
      ########ccccccccc*##
      ##########*c####cc##
      ##########*c####cc##
      ##**######cc####cc##
      ##**######cc####cc##
      ##ccccccc*ccc}cccc##
      ##ccc**cccccc}cccc##
      ################cc##
      ################cc##
      ################OO##
      ################OO##
      ##c***OOOOOOOOOOOO##
      ##c***OOOOOOOOOOOO##
      ##c*EuuuuEOO########
      ##c*EuuuuEOO########
      ##ccEuuuuEcc########
      ##*cEEEnEEcc########
      ##*cccccccccc*****##
      ##***ccccccccccccc##
      ####################
      ####################
      ####################
      ####################
      ####################
      ####################
      ##ccOOOOOOOOOOcccc##
      ##ccOOOOOOOOOOcccc##
      ##ccccOOOO##########
      ##ccccOOOO##########
      ####################
      ####################
      ####################
    ]],
    things = { { "caveExit", 2, 4 }, { "caveExit", 2, 12 }, { "ladderUp", 7, 19 }, { "ladderUp", 3, 32 },
      { "ladderDown", 17, 31 } },
    doors = {
      { 3, 3, "down", to = RUINS, at = 10 },
      { 3, 11, "down", to = RUINS, at = 11 },
      { 7, 19, "ladder", to = FIRST, at = 3 },
      { 3, 33, "ladder", to = FIRST, at = 4 },
      { 17, 31, "ladder", to = B2F, at = 1 },
    },
    people = {
      fighter("OBJ_EVENT_GFX_HIKER", "phillip", 9, 4, "right",
        "I was looking for a way to the ruins.\nIs it behind you, by any chance?"),
      fighter("OBJ_EVENT_GFX_HIKER", "leonard", 16, 7, "down",
        "Down here nobody hears you laugh.\nSo I laugh as loud as I like!"),
      fighter("OBJ_EVENT_GFX_POKE_MANIAC", "andrew", 5, 32, "left",
        "On FRIDAYS I hear a song from below.\nThe rest of the week, only drops."),
      fighter("OBJ_EVENT_GFX_POKE_MANIAC", "calvin", 17, 30, "left",
        "I should write about how that battle\nwent. My readers will love it."),
      { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", 7, 10, "down", name = "boulder" },
      ball(2, 16, "ball1", "UNION_TM", "ITEM_TM34"),
      ball(17, 23, "ball2", "UNION_X_DEFEND", "ITEM_X_DEFEND"),
    },
  }),
  cave(B2F, {
    grid = [[
      ####################
      ####################
      ##**cccc########cc##
      ##**cc*c########cc##
      ##*ccc*ccc######cc##
      ##cccccccc######cc##
      ##OOOOOOOO######cc##
      ##OOOOOOOO######cc##
      ##OOOOOOOOOO####OO##
      ##OOOOOOOOOO####OO##
      ##EuuE**OOOOOOOOOO##
      ##EuuE**OOOOOOOOOO##
      ##EuuuuuuEOO########
      ##EuuuuuuEOO########
      ##EuuuuuuEOO########
      ##EEEnEEEEOO########
      ##*cccOOOOOOOOcccc##
      ##*cccOOOOOOOOcc**##
      ##*c####OOEuuuuuuE##
      ##*c####OOEuuuuuuE##
      ##*c####OOEuuuuuuE##
      ##cc####OOEEEEEnnE##
      ##cc####OOOOccccc*##
      ##cc####OOOO*ccccc##
      ##*c################
      ##*c################
      ##cc################
      ##cc################
      ##cc####OOOOOOOOOO##
      ##cc####OOOOOOOOOO##
      ##ccOOOOOOOOOOOOOO##
      ##ccOOOOOOOOOOOOOO##
      ######OOOOOOOOOO####
      ######OOOOOOOOOO####
      ####################
      ####################
      ####################
    ]],
    things = { { "ladderUp", 5, 2 } },
    doors = { { 5, 3, "ladder", to = B1F, at = 5 } },
    arrives = SINGS,
    people = {
      fighter("OBJ_EVENT_GFX_COOLTRAINER_M", "nick", 15, 19, "down",
        "Your way of battling is as clear as\nthis water. I'll remember it."),
      fighter("OBJ_EVENT_GFX_COOLTRAINER_F", "gwen", 5, 13, "right",
        "One EEVEE, and so many ways to grow.\nI couldn't choose, so I didn't."),
      fighter("OBJ_EVENT_GFX_COOLTRAINER_F", "emma", 3, 30, "up",
        "Did you hear it? They say it's only\nhere one day of the week."),
      ball(16, 2, "ball1", "UNION_ELIXIR", "ITEM_ELIXIR"),
      ball(12, 19, "ball2", "UNION_HYPER_POTION", "ITEM_HYPER_POTION"),
      { "OBJ_EVENT_GFX_LAPRAS", 11, 31, "left", name = "lapras", floats = true, hidden = "LAPRAS_AWAY", talk = LAPRAS },
    },
  }),
}
