-- MT. MORTAR, over Route 42: behind its three mouths a hall with a great fall
-- of water, and around it a maze on three floors.  Up the fall is the way to
-- the highest one, and at the bottom of all trains a master who gives away a
-- TYROGUE.  It is not dark, as in Johto's own games.
local HALL, MAZE = "JO_MT_MORTAR_1F", "JO_MT_MORTAR_1F_INSIDE"
local TOP, BOTTOM, ROAD = "JO_MT_MORTAR_2F", "JO_MT_MORTAR_B1F", "JO_ROUTE_42"

local function cave(id, fields)
  fields.id, fields.mapType, fields.song, fields.border = id, 4, "MUS_RG_MT_MOON", "#"
  fields.signs, fields.scenes = {}, {}
  return fields
end

local function ball(x, y, name, hidden, item)
  return { "OBJ_EVENT_GFX_ITEM_BALL", x, y, "down", name = name, hidden = hidden, found = item }
end

local function boulder(x, y)
  return { "OBJ_EVENT_GFX_PUSHABLE_BOULDER", x, y, "down", name = "boulder" }
end

local function fan(name, x, y, facing, sight, says)
  return { "OBJ_EVENT_GFX_POKE_MANIAC", x, y, facing, name = name, trainer = name, sight = sight,
    talk = { { "say", says } } }
end

-- He waits with his gift for who has no room for it, not even in the PC.
local GIFT = {
  { "mon", "TYROGUE", 10, yes = {
    { "set", "TYROGUE_GIVEN" },
    { "got", "{PLAYER} received TYROGUE!" },
    { "say", "KIYO: It becomes a kicker or a boxer.\nHow you train it decides which.\\p"
      .. "Raise both sides the same, and you\nmay see a third way." },
  }, no = {
    { "say", "KIYO: Your party and your BOXES are\nfull! Come back when there's room.\\p"
      .. "I'll be here. Where else would I be?" },
  } },
}

local KIYO = {
  { "ifSet", "TYROGUE_GIVEN", yes = {
    { "say", "KIYO: One thousand and one… One\nthousand and two…\\p"
      .. "I lost count again. Good luck to you\nand to TYROGUE!" },
  }, no = {
    { "ifSet", "KIYO_BEATEN", yes = GIFT, no = {
      { "say", "KIYO: You got down here? Then your\nPOKéMON can swim, climb and push!\\p"
        .. "I am KIYO, the KARATE KING. Show me\nif they can fight, too!" },
      { "fight", "kiyo", won = {
        { "set", "KIYO_BEATEN" },
        { "say", "KIYO: I trained here for years, and\nyou trained out there, with people.\\p"
          .. "So that is what I was missing!\nTake this one with you. It should\\lsee the world." },
        unpack(GIFT),
      } },
    } },
  } },
}

return {
  cave(HALL, {
    grid = [[
      ########################################
      ########################################
      ########################################
      ########################################
      ########################################
      #################c######################
      ########OOOOOOOOccccOOOOOOOOOOOO########
      ########OOOOOOOOccccOOOOOOOOOOOO########
      ########OOOOOO########OOOOOO####c#######
      ########OOOOOO########OOOOOO#cccc#######
      ######OOOOOOOO########OOOO##ccccccc#####
      ######OOOOOOOO########OOOO#cccccccc#####
      #####c######OOOOOOOOOOOO##ccccccccc#####
      #####cccccc#OOOOOOOOOOOO#cccccccccc#####
      #####ccccccc####OOOOOOOO#cccccccccc#####
      #####cccccccccc#OOOOOOOO#cccccccccc#####
      #####cccccccccc#OOOOOOOO#cccccccccc#####
      ################OOOOOOOO#######cc#######
      ################WWWWWWWW#######cc#######
      ################WWWWWWWW################
      ################WWWWWWWW############**##
      ###########c####WWWWWWWW#####c######**##
      ####**cccccccc**WWWWWWWW**cccc####c***##
      ####**ccc#######WWWWWWWW#####c####c##*##
      ##**ccccc#OOOOOOOOOOOOOOOOOO#c**ccc#**##
      ##**ccccc#OOOOOOOOOOOOOOOOOO#c**ccc#c*##
      ##**ccccc#OOOOOOOOOOOOOOOOOO#cccccc#cc##
      ##*##c#cc#OOOOOOOOOOOOOOOOOO#cccc#c#cc##
      ##**cc#cc#OOOO########OOOOOO#cccc#cccc##
      ##*ccc#cc#OOOO#cccccc#OOOOOO###cc#cc*c##
      ##*ccc#cc#OOOO#cccccc#OOOO#####cc#cccc##
      ##ccc*####OOOO###c####OOOO#####cc#*ccc##
      ##cc########OOOOccccOOOO#######cc#*ccc##
      ##cc########OOOOccccOOOO##########*ccc##
      ########################################
      ########################################
    ]],
    things = {
      { "caveExit", 2, 34 }, { "caveExit", 16, 34 }, { "caveExit", 36, 34 },
      { "caveWay", 17, 5 }, { "caveWay", 11, 21 }, { "caveWay", 29, 21 },
      { "ladderDown", 17, 29 }, { "ladderDown", 7, 13 }, { "ladderDown", 33, 13 },
    },
    doors = {
      { 3, 33, "down", to = ROAD, at = 2 },
      { 17, 33, "down", to = ROAD, at = 3 },
      { 37, 33, "down", to = ROAD, at = 4 },
      { 17, 5, "opening", to = TOP, at = 1 },
      { 11, 21, "opening", to = MAZE, at = 1 },
      { 29, 21, "opening", to = MAZE, at = 2 },
      { 17, 29, "ladder", to = BOTTOM, at = 2 },
      { 7, 13, "ladder", to = MAZE, at = 3 },
      { 33, 13, "ladder", to = MAZE, at = 4 },
    },
    people = {
      ball(13, 15, "ball1", "MORTAR_1F_ETHER", "ITEM_ETHER"),
      ball(31, 18, "ball2", "MORTAR_1F_REVIVE", "ITEM_REVIVE"),
    },
    buried = { { 25, 22, "ITEM_HYPER_POTION", hidden = "MORTAR_1F_HIDDEN_POTION" } },
  }),
  cave(MAZE, {
    grid = [[
      ########################################
      ########################################
      ####*ccccc***c*ccc**#cccccc#############
      ####ccc*ccccccccccc*#cccccc#############
      ##ccccc***cccccc*ccc#cccccccccc#########
      ##ccc********cc***cc###c#cccccc#########
      ##*c#cccccccc#***ccccccc#cccccc#########
      ##cc#cccccccc#*ccccc****#cc###c#########
      ##*c#c######c#cccc##ccccccc#*ccc**######
      ##*c#c#cccc#c#*cc*#cccccccc#*cccc*######
      ##cc#c#cccc#c#**c*#cccccccc#ccccccc*####
      ##cc#c###c##c#****#cc#######cc*cccc*####
      ##*c#cccccccccccccccc#***ccccccccc****##
      ##*c#cccccccccccccccc#**cccccccccc****##
      ##*c#c####ccccccccccc#*ccc######cc######
      ##*c#c#cc#c###########ccc*######KK######
      ##cc#c#cc#c#**#cccc#**c*######cccc**####
      ##cc#c#cc#c#**#cccc#**c*######ccccc*####
      ##cc#c#cc#c##cccccc#**cc########ccc*####
      ##cc#c##c#c##cccc###**cc########cccc####
      ##cc#cccccc##cccc#####c*****####cc**####
      ##cc###c#######cc#####**cc**####cc**####
      ##*cc}ccccc*###cc#####*cccc**ccccc######
      ##**c}ccccc*####c#####ccccccccccc*######
      ########cc*****ccc***ccc####cccc########
      ########******ccccccccc*#cc#KKKK########
      #########cccc#cc#######cccc#cccc########
      #########cccc#cc#cccccccccc#*ccc########
      #######cccccc#c*#cccccccccccc#cc########
      #######cc#####c*#####cccccccc#cc########
      #######cc###**ccc***#cccccccc#ccc#c*####
      ########c###cccccc**########c#KKK#cc####
      ######*ccccccccccccccc{c***ccccccccc####
      ######***ccc****c**ccc{ccccc*c**cccc####
      ##################**cc#ccc########c*####
      ##################**cc#KKK########c*####
      ####################cccccc########cc####
      ####################*ccccc########cc####
      ####ccc***##############ccc***####*c####
      ####ccccc*##############*ccc**####**####
      ####cccccc##############*cccc*#cccc#####
      ####***ccc##############ccccc*#cccc#####
      ########cccc########**cccccc#cccccc#####
      ########*ccc########cccc**cc#cccccc#####
      ##########cc######*ccc****cc#cccccc#####
      ##########cc######ccccc***KK###c########
      ##########cccccccccccccccccccccc########
      ##########ccccccc****ccccccccccc########
      ########################################
      ########################################
      ########################################
      ########################################
      ########################################
      ########################################
    ]],
    things = {
      { "caveExit", 10, 48 }, { "caveExit", 28, 48 }, { "ladderUp", 5, 38 }, { "ladderUp", 33, 40 },
      { "ladderDown", 3, 19 }, { "ladderUp", 9, 8 },
    },
    doors = {
      { 11, 47, "down", to = HALL, at = 5 },
      { 29, 47, "down", to = HALL, at = 6 },
      { 5, 39, "ladder", to = HALL, at = 8 },
      { 33, 41, "ladder", to = HALL, at = 9 },
      { 3, 19, "ladder", to = BOTTOM, at = 1 },
      { 9, 9, "ladder", to = TOP, at = 2 },
    },
    people = {
      boulder(21, 43),
      fan("miller", 33, 43, "left", 3,
        "I wanted a KING and a QUEEN. Now I\nhave to do everything they say!"),
      fan("markus", 24, 28, "left", 3,
        "Someone in a karate suit beat me and\nwent down, very deep.\\pDo they ever come up to eat?"),
      ball(35, 38, "ball1", "MORTAR_INSIDE_ESCAPE_ROPE", "ITEM_ESCAPE_ROPE"),
      ball(16, 10, "ball2", "MORTAR_INSIDE_MAX_REVIVE", "ITEM_MAX_REVIVE"),
      ball(10, 27, "ball3", "MORTAR_INSIDE_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball(22, 20, "ball4", "MORTAR_INSIDE_MAX_POTION", "ITEM_MAX_POTION"),
      ball(35, 19, "ball5", "MORTAR_INSIDE_NUGGET", "ITEM_NUGGET"),
      ball(8, 16, "ball6", "MORTAR_INSIDE_IRON", "ITEM_IRON"),
      ball(17, 17, "ball7", "MORTAR_INSIDE_ULTRA_BALL", "ITEM_ULTRA_BALL"),
    },
    buried = { { 30, 11, "ITEM_MAX_REPEL", hidden = "MORTAR_INSIDE_HIDDEN_REPEL" } },
  }),
  cave(TOP, {
    grid = [[
      ########################################
      ########################################
      ##########*cccccccccc**cc****ccc**######
      ##########cccc****ccccccccccccccc*######
      ##cccc####cc##cccc##*c##########c*######
      ##cccc####cc#cccccc#cc#####cccc#cc######
      ##cccccccccc#cccccc#cc#####cccc#cccc**##
      ##*cc*****KK###cc###c*#######c##cccc**##
      ##OOOOOOOOcc###cc#cccccc**##ccccccc*####
      ##OOOOOOOOcc####c#ccc*****##cccc*c**####
      ########**cc***cccc*####OOOOOO##########
      ########*cc*********####OOOOOO##########
      ########**####******####OOOOOO##########
      ########**####**cc**####OOOOOO##########
      ######OOOO####cccccccccccc####**########
      ######OOOO####cc**cccccccc####**########
      ######OOOOcccccc#c############**OOOOOO##
      ######OOOOc***cc#cccccc#######*cOOOOOO##
      ####**OOOO####cc#cccccc#*cccccccOOOOOO##
      ####**OOOO####cc###c#cc#ccc**cccOOOOOO##
      ####**OOOO####*ccccc#cc#cc#cc#**OOOO####
      ####**OOOO####******####cc#cc#**OOOO####
      ####*ccccccccccc***cc***cc#cc#**cc**####
      ####*ccccc**cccccccccccccc#cc#*ccccc####
      ########**#c############cc#cc#ccc*cc**##
      ########**#cccccc#######**##c#KK**ccc*##
      ###########cccccc#########**cccc**OOOO##
      ###########cc##c##########**cccc**OOOO##
      ####OOOOOO#cc#ccc*****OOOO####ccc*OOOO##
      ####OOOOOO####ccccc***OOOO####ccccOOOO##
      ####OOOOOOOOOOccccccccOOOO####OOOOOOOO##
      ####OOOOOOOOOO*cccccccOOOO####OOOOOOOO##
      ##*cc*##########cccccccc***cOOOOOO######
      ##cc**##########cc***cccccccOOOOOO######
      ########################################
      ########################################
    ]],
    things = { { "caveExit", 16, 34 }, { "ladderDown", 3, 5 } },
    doors = {
      { 17, 33, "down", to = HALL, at = 4 },
      { 3, 5, "ladder", to = MAZE, at = 6 },
    },
    people = {
      fan("hugh", 13, 26, "right", 2,
        "My SEADRA goes up any fall of water.\nI hold on, and I drink half of it."),
      ball(28, 22, "ball1", "MORTAR_2F_MAX_POTION", "ITEM_MAX_POTION"),
      ball(2, 33, "ball2", "MORTAR_2F_RARE_CANDY", "ITEM_RARE_CANDY"),
      ball(19, 17, "ball3", "MORTAR_2F_BULK_UP", "ITEM_TM08"),
      ball(16, 5, "ball4", "MORTAR_2F_DRAGON_SCALE", "ITEM_DRAGON_SCALE"),
      ball(9, 11, "ball5", "MORTAR_2F_ELIXIR", "ITEM_ELIXIR"),
      ball(28, 5, "ball6", "MORTAR_2F_ESCAPE_ROPE", "ITEM_ESCAPE_ROPE"),
    },
    buried = { { 24, 8, "ITEM_FULL_RESTORE", hidden = "MORTAR_2F_HIDDEN_RESTORE" } },
  }),
  cave(BOTTOM, {
    grid = [[
      ########################################
      ########################################
      ##cccc**cccc**############OOOOcc**######
      ##ccccccc**cc*############OOOOccc*######
      ##ccccc*####ccc*cc######OOOOOOOOccc*####
      ##cccccc####*ccccc######OOOOOOOOcccc####
      ##cc*ccc################OOOOOOOOOOOO####
      ##cccccc################OOOOOOOOOOOO####
      ####**ccc*############OOOOOOOOOOOOOOOO##
      ####***ccc############OOOOOOOOOOOOOOOO##
      ########*cccccOOOOOOOOOOOO########OOOO##
      ########*cccccOOOOOOOOOOOO###cccc#OOOO##
      ##################OOOOOOOO#cccccc#OOOO##
      ##################OOOOOOOO#cccc#c#OOOO##
      ####**############OOOO#####cccc#ccOOOO##
      ####cc############OOOO##########ccOOOO##
      ##*ccc########OOOOOOOO####OOOOOOOOOOOO##
      ##cccc########OOOOOOOO####OOOOOOOOOOOO##
      ##cc########OOOOOOOO######OOOO##########
      ##c*########OOOOOOOO######OOOO##########
      ##c*########OOOO##########OOOO##########
      ##cc########OOOO##########OOOO##########
      ##OOOO######OOOO########OOOOOO###cc#####
      ##OOOO######OOOO########OOOOOO###cc#####
      ##OOOO######OOOO######**OOOOOOOO#cccc###
      ##OOOO######OOOO######**OOOOOOOO#cccc###
      ##OOOO######OOOOcccccc#c####OOOO#cccc###
      ##OOOO######OOOOcc**cc#cccc#OOOO###c####
      ##OOOO######OOOO##cc##ccccc#OOOOOOcc**##
      ##OOOO######OOOO#cccccccc###OOOOOOcc**##
      ##OOOO####**OOOO#cccccccc###OOOOOOcc####
      ##OOOO####*cOOOO########c###OOOOOOcc####
      ####ccccccccOOOOc***c}ccccccOOOO########
      ####*ccc**ccOOOOccccc}ccccccOOOO########
      ########################################
      ########################################
    ]],
    things = { { "ladderUp", 3, 2 }, { "ladderUp", 19, 28 } },
    doors = {
      { 3, 3, "ladder", to = MAZE, at = 5 },
      { 19, 29, "ladder", to = HALL, at = 7 },
    },
    people = {
      { "OBJ_EVENT_GFX_BLACK_BELT", 16, 4, "down", name = "kiyo", talk = KIYO },
      boulder(9, 10),
      ball(29, 12, "ball1", "MORTAR_B1F_HYPER_POTION", "ITEM_HYPER_POTION"),
      ball(4, 16, "ball2", "MORTAR_B1F_CARBOS", "ITEM_CARBOS"),
      ball(34, 24, "ball3", "MORTAR_B1F_FULL_RESTORE", "ITEM_FULL_RESTORE"),
      ball(32, 3, "ball4", "MORTAR_B1F_MAX_ETHER", "ITEM_MAX_ETHER"),
      ball(21, 26, "ball5", "MORTAR_B1F_PP_UP", "ITEM_PP_UP"),
    },
    buried = { { 4, 6, "ITEM_MAX_REVIVE", hidden = "MORTAR_B1F_HIDDEN_REVIVE" } },
  }),
}
