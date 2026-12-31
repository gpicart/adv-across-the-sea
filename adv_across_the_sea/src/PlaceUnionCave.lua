-- Union Cave, between Route 32 and Route 33.  What is under it is in
-- src/PlaceUnionDeep.lua.
return {
  id = "JO_UNION_CAVE_1F",
  mapType = 4, -- under the ground
  song = "MUS_RG_MT_MOON",
  border = "#",
  grid = [[
    ############################
    ############################
    ############################
    ############################
    ############################
    ############################
    ########c*cc***ccccccc######
    ########cccccccccc*ccc######
    ######ccccOOOOOOOO##########
    ######c**cOOOOOOOO##########
    ######cccccccccc**##########
    ######ccccc**cccc*##########
    ######OOOO####cccccccc######
    ######OOOO####ccc*cccc######
    ######OOOO##########cc######
    ######OOOO##########cc######
    ####################c*######
    ####################c*######
    ################*ccccc######
    ################ccccc*######
    ########***ccccccccc########
    ########ccccccccc*cc########
    ######EuuuuEc*####cc########
    ######EuuuuEc*####cc########
    ######EuuuuEcc####*cc*######
    ######EuuEEEc*####**cc######
    ######EuuEcccc##############
    ######EuuE*cc*##############
    ######EuuEcc**##############
    ######EEnEcc**##############
    ######*cccccccccccccc*######
    ######**cccccccccccccc######
    ######OOOO####ccOOOOcc######
    ######OOOO####ccOOOOcc######
    ######OOOO####ccOOOOcc######
    ######OOOO####ccOOOOcc######
    ######cc######cc**##########
    ######cc######*cc*##########
    ############################
    ############################
    ############################
    ############################
    ############################
    ############################
  ]],
  things = { { "caveExit", 19, 8 }, { "caveExit", 19, 36 }, { "ladderDown", 7, 24 }, { "ladderDown", 7, 37 } },
  doors = {
    { 20, 7, "down", to = "JO_ROUTE_32", at = 2 },
    { 20, 35, "down", to = "JO_ROUTE_33", at = 1 },
    { 7, 24, "ladder", to = "JO_UNION_CAVE_B1F", at = 3 },
    { 7, 37, "ladder", to = "JO_UNION_CAVE_B1F", at = 4 },
  },
  people = {
    { "OBJ_EVENT_GFX_HIKER", 7, 10, "right", name = "daniel", trainer = "daniel", sight = 4, talk = {
      { "say", "They sold me a SLOWPOKETAIL. I didn't\nask where it came from.\\p"
        .. "Now I can't stop thinking about it." },
    } },
    { "OBJ_EVENT_GFX_POKE_MANIAC", 8, 25, "left", name = "larry", trainer = "larry", sight = 2, talk = {
      { "say", "On FRIDAYS something roars down\nthere. I stay up here on FRIDAYS." },
    } },
    { "OBJ_EVENT_GFX_HIKER", 15, 12, "right", name = "russell", trainer = "russell", sight = 1, talk = {
      { "say", "It's decided. I'm not coming out\nuntil my POKéMON are stronger." },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 19, 31, "left", name = "ray", trainer = "ray", sight = 5, talk = {
      { "say", "With some light, a cave is only a\nroom. With good POKéMON, too." },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 18, 23, "up", name = "bill", trainer = "bill", sight = 3, talk = {
      { "say", "Those ZUBAT confuse my POKéMON over\nand over. I've had enough!" },
    } },
    { "OBJ_EVENT_GFX_ITEM_BALL", 21, 25, "down", name = "ball1", hidden = "UNION_BALL", found = "ITEM_GREAT_BALL" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 8, 6, "down", name = "ball2", hidden = "UNION_X_ATTACK", found = "ITEM_X_ATTACK" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 8, 21, "down", name = "ball3", hidden = "UNION_POTION", found = "ITEM_POTION" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 16, 37, "down", name = "ball4", hidden = "UNION_AWAKENING",
      found = "ITEM_AWAKENING" },
  },
  signs = {},
  scenes = {},
}
