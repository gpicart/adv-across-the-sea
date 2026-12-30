-- VICTORY ROAD: three floors of one cave, one above the other in the same map,
-- that ladders join.  SILVER waits by the way out.
local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

-- SILVER comes from the right to the cell above the player's, at column `x`.
local function silver(x)
  local steps = { "walk", "silver" }
  for _ = 1, 3 do steps[#steps + 1] = "up" end
  for _ = x + 1, 20 do steps[#steps + 1] = "left" end
  steps[#steps + 1] = "up"
  local back = { "walk", "silver", "down" }
  for _ = x + 1, 20 do back[#back + 1] = "right" end
  for _ = 1, 3 do back[#back + 1] = "down" end
  return {
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "clear", "SILVER_OFF_VICTORY_ROAD" },
    { "appear", "silver" },
    { "say", "SILVER: Wait." },
    { "walk", "player", "look down" },
    steps,
    { "say", "SILVER: So you're going to the LEAGUE.\\pYou? Don't make me laugh.\\p"
      .. "I'm not who I was. I chose the best\nPOKéMON there are, and they do what I\\lsay.\\p"
      .. "Nobody can beat me now. {PLAYER}!\nI'll show you!" },
    { "fight", "silver5", won = { { "song", "MUS_RG_RIVAL_EXIT" },
      { "say", "SILVER: I gave it all I had, and I\nstill couldn't…\\p"
      .. "There's something you have, and I\ndon't.\\p"
      .. "That man with the dragons told me so.\nI think I begin to see it." } } },
    { "say", "SILVER: I'm not giving up. I'll be the\nstrongest of all.\\p"
      .. "I'll find out why I lose, and then\nI'll look for you.\\p"
      .. "Don't you dare lose to anybody else\nuntil then!" },
    back,
    { "leave", "silver" },
    { "set", "SILVER_OFF_VICTORY_ROAD" },
    { "var", "VICTORY_ROAD", 1 },
    { "song" },
  }
end

return {
  id = "JO_VICTORY_ROAD",
  mapType = 4, -- a cave
  song = "MUS_RG_VICTORY_ROAD",
  border = "#",
  grid = [[
    ########################
    ########################
    ########################
    ########################
    #############cccc#######
    ##############cc########
    ########cc####cc########
    #######cccc##cccc#######
    ##cccccc**ccccccccccc###
    ##ccccc****ccccccccccc##
    ##ccc*****EuuuuuuuuEcc##
    ##********EuuuuuuuuEcc##
    ##EuuuuuuEEuuuuuuuuEcc##
    ##EuuuuuuEEuuEEEEEnEcc##
    ##EuuuuuuEEuuEcccccccc##
    ##EEEnEuuEEuuEcccc**####
    ###cccEuuuuuuE****cc####
    ###cccEEEEEEEE**cccc####
    ####ccccccc}ccccccc#####
    #####cccccc}ccccc#######
    ########################
    ########################
    ########################
    ########################
    ###ccc##################
    ##ccccccc###############
    ##ccccccccc}ccc#########
    ##ccc*ccccc}cccc####c###
    ####cccc#####ccc####cc##
    ####KK#######ccc###ccc##
    ####cc########cc##cccc##
    ##cccc########cc##cccc##
    ##ccEuuuuuuuuEccc#cccc##
    ##ccEuuuuuuuuEccc#KKKK##
    ##ccEuuuuuuuuEcccccccc##
    ##ccEEEnEEEuuE*ccccccc##
    ##cccccc{cEuuuuuuuuEcc##
    ###cc*cc{cEuuuuuuuuEcc##
    ####cccc{cEuuuuuuuuEcc##
    ######cc{cEEEEEnEEEEcc##
    #########ccccccccccccc##
    ############cccccccc####
    ########################
    ########################
    ########################
    ########################
    ##cccc########c##cc#####
    ##cccc########c###cc####
    ###ccccc####cccccccc####
    ###cccccc#####cc*cccc###
    ###cccEuuuuuuuuuuuuEcc##
    ###cccEuuuuuuuuuuuuEcc##
    ####ccEuuuuuuuuuuuuEcc##
    ####ccEEEnEEEuuEEnEEcc##
    ####ccccccccEuuE#ccccc##
    ####ccccccccEuuE#cccc###
    ####c*EuuE**EuuE########
    ####ccEuuE**EuuE########
    ####ccEuuuuuuuuE########
    ####KKEuuuuuuuuE########
    ####ccEuuuuuuuuE########
    ####ccEEEnEEEEEE########
    ###cccc*cc**ccccc#######
    ###cc*ccc**cccccc#######
    ####cccccccccccc########
    ########cccc##c#########
    ########################
    ########################
  ]],
  things = {
    { "caveWay", 15, 3 }, { "caveExit", 10, 66 },
    { "ladderUp", 3, 46 }, { "ladderDown", 3, 33 }, { "ladderUp", 15, 28 }, { "ladderDown", 15, 15 },
    { "ladderUp", 19, 30 }, { "ladderDown", 19, 17 }, { "ladderUp", 2, 25 }, { "ladderDown", 2, 9 },
  },
  doors = {
    { 11, 65, "down", to = "JO_LEAGUE_GATE", at = 2 },
    { 3, 46, "ladder", to = "JO_VICTORY_ROAD", at = 3 },
    { 3, 33, "ladder", to = "JO_VICTORY_ROAD", at = 2 },
    { 15, 28, "ladder", to = "JO_VICTORY_ROAD", at = 5 },
    { 15, 15, "ladder", to = "JO_VICTORY_ROAD", at = 4 },
    { 19, 30, "ladder", to = "JO_VICTORY_ROAD", at = 7 },
    { 19, 17, "ladder", to = "JO_VICTORY_ROAD", at = 6 },
    { 2, 9, "ladder", to = "JO_VICTORY_ROAD", at = 9 },
    { 2, 25, "ladder", to = "JO_VICTORY_ROAD", at = 8 },
    { 15, 3, "opening", to = "JO_LEAGUE_PLATEAU", at = 1 },
  },
  people = {
    { "silver", 20, 11, "down", name = "silver", hidden = "SILVER_OFF_VICTORY_ROAD" },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 7, 64, "right", name = "max", trainer = "maxzoe", sight = 1, talk = {
      { "say", "MAX: We'll heal and try the LEAGUE\nagain. Third time lucky." },
    } },
    { "OBJ_EVENT_GFX_COOLTRAINER_F", 7, 63, "right", name = "zoe", trainer = "maxzoe", sight = 1, talk = {
      { "say", "ZOE: They say your rival waits near\nthe exit. Somebody's always waiting." },
    } },
    ball(5, 26, "ball1", "VICTORY_ROAD_TM", "ITEM_TM27"),
    ball(14, 46, "ball2", "VICTORY_ROAD_MAX_REVIVE", "ITEM_MAX_REVIVE"),
    ball(20, 27, "ball3", "VICTORY_ROAD_FULL_RESTORE", "ITEM_FULL_RESTORE"),
    ball(17, 46, "ball4", "VICTORY_ROAD_FULL_HEAL", "ITEM_FULL_HEAL"),
    ball(9, 36, "ball5", "VICTORY_ROAD_HP_UP", "ITEM_HP_UP"),
  },
  buried = {
    { 5, 27, "ITEM_MAX_POTION", hidden = "VICTORY_ROAD_HIDDEN_MAX_POTION" },
    { 5, 63, "ITEM_FULL_HEAL", hidden = "VICTORY_ROAD_HIDDEN_FULL_HEAL" },
  },
  signs = {},
  scenes = {
    { cells = { { 14, 6 } }, var = "VICTORY_ROAD", is = 0, steps = silver(14) },
    { cells = { { 15, 6 } }, var = "VICTORY_ROAD", is = 0, steps = silver(15) },
  },
}
