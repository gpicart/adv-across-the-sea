-- The ICE PATH, under the mountain between Route 44 and Blackthorn City: ice
-- to slide on, and boulders that fall to the floor below, where they stop
-- whoever slides.  With them all down there is a way to the last ladder
-- (adv_across_the_sea/tests/ice_floor_test.lua).
local ONE, UNDER, WEST, EAST, DEEP = "JO_ICE_PATH_1F", "JO_ICE_PATH_B1F", "JO_ICE_PATH_B2F_WEST",
  "JO_ICE_PATH_B2F_EAST", "JO_ICE_PATH_B3F"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border, fields.cold = id, 4, "MUS_RG_SEVII_CAVE", "#", true
  fields.signs, fields.scenes = {}, {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

-- One that has not fallen, and the same one stuck in the ice below.
local function boulder(x, y, number)
  return { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", x, y, "down", name = "boulder" .. number,
    hidden = "ICE_BOULDER_" .. number }
end

local function stone(x, y, number)
  return { "iceStone", x, y, "down", name = "stone" .. number, hidden = "ICE_STONE_" .. number, talk = {
    { "say", "It's stuck fast in the ice." },
  } }
end

return {
  cave(ONE, {
    grid = [[
      ########################################
      ########################################
      ##IIIII*IIIIIIII###uuuuuuuuuuuuuuuuE####
      ##IIIIIIIIIIIIII###uuuuuuuuuuuuuuuuEc###
      ##IIIIIIIIIIIIIIEuuuuuuuuuuuuuuuuuuEcc##
      ##IIIIIIIIII*IIIEuuuuEEEEEEEEEEEEnEEcc##
      ##*IIIIIIIIIIII*EuuuuEIIII*III**cccccc##
      ##IIIIIIIIIIIIIIEEEnEEIIIIIIIIcc*cccc###
      ##IIIIIIIIIIIIIIcccccc*IIIIIII##EuuuuE##
      ##IIIIIIIII*IIIIccccccII*IIII*##EuuuuE##
      ##II*IIIIIIIIIII########Euuuuuu#EuuuuE##
      ##IIII*IIIIIIII*########EuuuuuuEEEEnEE##
      ##IIIIII*IIIIIII####cc##EuuuuuuE**cccc##
      ##IIIIIIIIIIIIII##ccccc#EEEnEuuE*ccccc##
      #########******ccccc*cccccccEuuEcccccc##
      #########cccc***EuuuuuEcc*ccEuuEcccccc##
      #####cccccccccIIEuuuuuEcccc*EuuEII*ccc##
      ###cccccccccccIIEuuuuuE*****EuuEII*KKK##
      ####cc########IIEuuuuuuuuuuuuuuEIIIIII##
      ####cc########IIEEEEEEEuuuuuuEEEIIIIII##
      ##############IIIIII**EuuuuuuE##IIIIII##
      ##############IIIIII**EEEnEEEE##I*IIII##
      ##################IIcccccc######c*ccc*##
      ##################IIcccccc######c*cccc##
      ######################ccc###########cc##
      ####################################cc##
      ####################################cc##
      ####################################cc##
      ########################################
      ########################################
      ########################################
    ]],
    things = { { "coldExit", 3, 20 }, { "coldExit", 35, 28 }, { "coldDown", 37, 5 }, { "coldDown", 37, 13 } },
    doors = {
      { 4, 19, "down", to = "JO_ROUTE_44", at = 1 },
      { 36, 27, "down", to = "JO_BLACKTHORN_CITY", at = 7 },
      { 37, 5, "ladder", to = UNDER, at = 1 },
      { 37, 13, "ladder", to = UNDER, at = 7 },
    },
    people = {
      ball(31, 7, "ball1", "ICE_WATERFALL", "ITEM_HM07"),
      ball(32, 23, "ball2", "ICE_PP_UP", "ITEM_PP_UP"),
      ball(35, 9, "ball3", "ICE_PROTEIN", "ITEM_PROTEIN"),
    },
  }),
  cave(UNDER, {
    grid = [[
      ########################
      ########################
      ############cc##########
      ####cc##cccccccccccc####
      ####cccccc**ccccc*ccc###
      ####cccc*##cccc*c*ccc###
      ###cc**cc##cc*cc###cc###
      ###cc*ccc##ccccc###**###
      ###cc*ccc###cc*###ccc###
      ###cc*cc*###*cc##cccc###
      ##cc###ccccc*cc##cc*c###
      ##cc###ccccc**c###ccc###
      ##cc*cc****c**c###*cc###
      ##cc*cccccccc*cc*cccc###
      ##cc*ccc*c*cc*cc*ccccc##
      ##cc**ccccccc*ccccc*cc##
      ###cc***c*ccc**cccccc###
      ###ccc*ccccccc*****cc###
      ####cc#####cccccccccc###
      ########################
      ########################
      ########################
      ########################
      ########################
      #####uuuu###############
      ####EuuuuE##############
      ####EuuuuEEuuuuuuuuuu###
      ####EuuuuEEuuuuuuuuuuE##
      ####EuuuuEEuuuuuuuuuuE##
      ####EEEnEEEuuuuEEEEnEE##
      ######ccc*EuuuuEI*II*I##
      ######ccccEEEEEEIIIIII##
      #######cccccccIIIII*II##
      ##############*IIIIIII##
      ##############I*IIIIII##
      ###########cccIIII*III##
      #########III############
      #######cIII#############
      ########################
      ########################
    ]],
    things = { { "coldUp", 5, 17 }, { "coldDown", 19, 5 }, { "coldHole", 13, 4 }, { "coldHole", 6, 9 },
      { "coldHole", 7, 14 }, { "coldHole", 14, 15 }, { "coldUp", 7, 27 }, { "coldDown", 13, 29 } },
    doors = {
      { 5, 17, "ladder", to = ONE, at = 3 },
      { 19, 5, "ladder", to = WEST, at = 1 },
      { 13, 4, "hole", to = WEST, at = 3, falls = "ICE_STONE_1" },
      { 6, 9, "hole", to = WEST, at = 4, falls = "ICE_STONE_2" },
      { 7, 14, "hole", to = WEST, at = 5, falls = "ICE_STONE_3" },
      { 14, 15, "hole", to = WEST, at = 6, falls = "ICE_STONE_4" },
      { 7, 27, "ladder", to = ONE, at = 4 },
      { 13, 29, "ladder", to = EAST, at = 1 },
    },
    people = {
      boulder(13, 9, 1), boulder(9, 10, 2), boulder(10, 11, 3), boulder(19, 9, 4),
      ball(7, 37, "ball1", "ICE_IRON", "ITEM_IRON"),
    },
    buried = { { 19, 32, "ITEM_MAX_POTION", hidden = "ICE_HIDDEN_POTION" } },
  }),
  cave(WEST, {
    grid = [[
      ########################
      ########################
      ###cIIIIIIIIIIIIIIc*####
      ##ccIIIIIIIIIIIIIIcccc##
      ##ccIIIIIIIIIIIIIIccc*##
      ##ccIIIIIIIIIIIIIIcccc##
      ##IIIIIIIIIIIIIIIIIIII##
      ##IIIIIIIIIIIIIIIIIIII##
      ##IIIIIIIIIIIIIIIIIIII##
      ##IIIIIIIIIIIIIIIIIIII##
      ##IIIIIIIIccIIIIIIIIII##
      ##IIIIIIIIccIIIIIIIIII##
      ##IIIIIIIIccIIIIIIIIII##
      ##IIIIIIIIccIIIIIIIIII##
      ##IIIIIIIIIIIIIIIIIIII##
      ##IIIIIIIIIIIIIIIIIIII##
      ##ccIIIIIIIIIIIIIIIIcc##
      ##*cIIIIIIIIIIIIIIIIcc##
      ##ccccIIIIIIIIIIIIccc###
      ##c##cIIIIIIIIIIIIcc####
      ########################
      ########################
    ]],
    things = { { "coldUp", 19, 3 }, { "coldDown", 11, 13 } },
    doors = {
      { 19, 3, "ladder", to = UNDER, at = 2 },
      { 11, 13, "ladder", to = DEEP, at = 1 },
      -- Where who falls from above lands.
      { 13, 6, "ice", to = UNDER, at = 3 },
      { 6, 8, "ice", to = UNDER, at = 4 },
      { 6, 14, "ice", to = UNDER, at = 5 },
      { 14, 14, "ice", to = UNDER, at = 6 },
    },
    people = {
      stone(13, 5, 1), stone(6, 9, 2), stone(5, 14, 3), stone(14, 15, 4),
      ball(10, 11, "ball1", "ICE_FULL_HEAL", "ITEM_FULL_HEAL"),
      ball(2, 4, "ball2", "ICE_MAX_POTION", "ITEM_MAX_POTION"),
    },
    buried = { { 2, 19, "ITEM_CARBOS", hidden = "ICE_HIDDEN_CARBOS" } },
  }),
  cave(EAST, {
    grid = [[
      ##############
      ##############
      ########ccc###
      #####ccccccc##
      ####ccEuuEcc##
      ###cccEuuEcc##
      ##ccEuuuuEII##
      ##c*EuuEnEII##
      ##IIEuuEIIII##
      ##IIEnEEIIII##
      ##IIII*ccccc##
      ##IIII*KKKKK##
      ##II*IIIIIII##
      ##IIIIIIIIII##
      ##IIIIIIIIII##
      ##IIIIIIIIII##
      ##IIc*IIIIII##
      ##IIccIIII*I##
      ##IIIIIIIIc###
      ##I*III##I####
      ##############
      ##############
    ]],
    things = { { "coldUp", 5, 17 }, { "coldDown", 5, 5 } },
    doors = {
      { 5, 17, "ladder", to = UNDER, at = 8 },
      { 5, 5, "ladder", to = DEEP, at = 2 },
    },
    people = { ball(10, 18, "ball1", "ICE_REST", "ITEM_TM44") },
    buried = { { 4, 12, "ITEM_ICE_HEAL", hidden = "ICE_HIDDEN_HEAL" } },
  }),
  cave(DEEP, {
    grid = [[
      ####################
      ####################
      #######c##cc########
      ######cccccccc######
      #####cccEuuEcccc####
      ###cccccEuuE*cccc###
      ##c*ccc*EuuuuEc*cc##
      #cccccc*EnEuuEcccc##
      #ccc**c**cEuuEccc###
      ##cc*cccccEEnEcc####
      #######cccc*cccc####
      ########c*c*ccc#####
      ####################
      ####################
      ####################
    ]],
    things = { { "coldUp", 3, 7 }, { "coldUp", 15, 7 } },
    doors = {
      { 3, 7, "ladder", to = WEST, at = 2 },
      { 15, 7, "ladder", to = EAST, at = 2 },
    },
    people = {
      ball(5, 9, "ball1", "ICE_NEVER_MELT_ICE", "ITEM_NEVER_MELT_ICE"),
      { "OBJ_EVENT_GFX_ROCK_SMASH_ROCK", 6, 8, "down", name = "rock" },
    },
  }),
}
