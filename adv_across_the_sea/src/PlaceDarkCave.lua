-- The DARK CAVE, which joins Route 31, Route 46 and Route 45 under the
-- mountain.  Nothing is seen in it without FLASH, its stones have to be
-- broken, and its two halves meet over the water.
local WEST, EAST = "JO_DARK_CAVE_WEST", "JO_DARK_CAVE_EAST"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border, fields.dark = id, 4, "MUS_RG_MT_MOON", "#", true
  fields.signs, fields.scenes = {}, {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

local function rock(x, y, number)
  return { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", x, y, "down", name = "rock" .. number }
end

return {
  cave(WEST, {
    grid = [[
      ########################################
      ########################################
      ##*cccccccccOOOOcc########**ccc***ccc*##
      ##ccc*****ccOOOOcc########c*cccccccccc##
      ##cc***c{cccOOOOcc########cccc######cc##
      ##cc**cc{cccOOOOcc########*ccc######cc##
      ##cc*ccc{cc*OOOOOO######**ccc*######c*##
      ##cc*ccc{cc*OOOOOO######cccc**######c*##
      ##c**ccc{cccOOOOOO####**ccccc*####**cc##
      ##c****c{cccOOOOOO####*ccccccc####*ccc##
      ##cccc{c{cccOOOO######cc####cc######cc##
      ##KK*c{c{cccOOOO######cc####cc######cc##
      ##cc*c{cOOOOOOOO######cc####cc######cc##
      ##cccc{cOOOOOOOO######cc####cc######KK##
      ##cc##*ccccccccccccccccc####*ccccccccc##
      ##cc##*ccc***ccc*ccccccc####*ccccccccc##
      ##############################cc####cc##
      ##############################KK####c*##
      ##############################cc####cc##
      ##############################cc####cc##
      ##############################cc####*c##
      ##############################KK####*c##
      ##############################cccc{ccc##
      ##############################cccc{ccc##
      ##############################cc####cc##
      ##############################KK####c*##
      ##############################cc####cc##
      ##############################cc####cc##
      ##############################cc####cc##
      ##############################KK####cc##
      ##############################cc####cc##
      ##############################cc####cc##
      ##############################*cccccc*##
      ##############################***cccc*##
      ########################################
      ########################################
    ]],
    things = { { "caveExit", 2, 16 }, { "caveWay", 17, 1 }, { "caveExit", 34, 34 } },
    doors = {
      { 3, 15, "down", to = "JO_ROUTE_31", at = 2 },
      { 17, 1, "opening", to = EAST, at = 2 },
      { 35, 33, "down", to = "JO_ROUTE_46", at = 2 },
    },
    people = {
      rock(16, 14, 1), rock(27, 6, 2), rock(7, 14, 3), rock(36, 31, 4),
      ball(6, 8, "ball1", "DARK_CAVE_POTION", "ITEM_POTION"),
      ball(36, 22, "ball2", "DARK_CAVE_FULL_HEAL", "ITEM_FULL_HEAL"),
      ball(35, 9, "ball3", "DARK_CAVE_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball(30, 28, "ball4", "DARK_CAVE_DIRE_HIT", "ITEM_DIRE_HIT"),
    },
    buried = { { 26, 3, "ITEM_ELIXIR", hidden = "DARK_CAVE_HIDDEN_ELIXIR" } },
  }),
  cave(EAST, {
    grid = [[
      ##############################
      ##############################
      ####**ccc***########*cccccc*##
      ####*cccc***########ccccccc*##
      ##cccccc**Euuuuuuuuu#####Ecc##
      ##ccKK****EuuuuuuuuuuuuuuEcc##
      ##ccccEuuuuuuuuuuuuuuuuuuEcc##
      ##ccKKEuuuuuuEEEEEEnEEEEEEcc##
      ##ccccEuuuuuuE####ccccc*OOOO##
      ##ccccEEEnEEEE####ccccc*OOOO##
      ####cccccc****######cc**OOOO##
      ####*ccccccc**######cc**OOOO##
      ####ccccccc*########c*OOOOOO##
      ####ccc*c***########c*OOOOOO##
      ####cc##########*cccc*OOOOOO##
      ####KK##########cccc**OOOOOO##
      ##cccc######OOOOOOOOOOOOOOOO##
      ##KKKK######OOOOOOOOOOOOOOOO##
      ##cccc######OOOOOOOOOOOOOOOO##
      ##cccc######OOOOOOOOOOOOOOOO##
      ##cc*c{c*cc**cccOOOOEuuuuEcc##
      ##cccc{cccccccc*OOOOEuuuuEcc##
      ##cccc{ccc####ccOOOOEuuuuEcc##
      ##*ccc{c**####ccOOOOEuuEnEcc##
      ##cc##########*ccc**EuuEccc*##
      ##cc##########**ccccEEEEccc*##
      ##################cccccccc####
      ##################ccccccc*####
      ##############################
      ##############################
      ##############################
    ]],
    things = { { "caveWay", 23, 1 }, { "caveExit", 2, 26 } },
    doors = {
      { 23, 1, "opening", to = "JO_ROUTE_45", at = 1 },
      { 3, 25, "down", to = WEST, at = 2 },
    },
    people = {
      { "OBJ_EVENT_GFX_POKE_MANIAC", 7, 3, "right", name = "startled", talk = {
        { "ifSet", "BLACK_GLASSES_GIVEN", yes = {
          { "say", "With BLACKGLASSES on, DARK-type moves\nare stronger. So are bumps." },
        }, no = {
          { "say", "Aah! You scared me!\\pI had my BLACKGLASSES on, so I didn't\nsee you come.\\p"
            .. "What am I doing here? Never you mind!\\p"
            .. "Look, take a pair of BLACKGLASSES,\nand you never saw me. Deal?" },
          { "item", "ITEM_BLACK_GLASSES" },
          { "set", "BLACK_GLASSES_GIVEN" },
        } },
      } },
      ball(21, 24, "ball1", "DARK_CAVE_REVIVE", "ITEM_REVIVE"),
      ball(7, 22, "ball2", "DARK_CAVE_TM", "ITEM_TM32"),
    },
  }),
}
