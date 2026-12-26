-- The insides of Goldenrod City, but its DEPT. STORE and its GYM.
local TownInsides = require((...):gsub("[^.]+$", "") .. "TownInsides")
local TOWN, INSIDE = "JO_GOLDENROD_CITY", 8

local BICYCLE = {
  { "ifSet", "BICYCLE_GIVEN", yes = {
    { "say", "My BICYCLES are the best! You can ride\nthem wherever you like." },
  }, no = {
    { "ask", "Oh… I moved here, and I can't sell a\nsingle BICYCLE. Why?\\p"
      .. "Would you ride one so that people see\nit?", yes = {
      { "say", "Really? Wonderful! Take this one. It's\nyours for as long as you want!" },
      { "item", "ITEM_BICYCLE" },
      { "set", "BICYCLE_GIVEN" },
      { "say", "Go all over JOHTO with it, and tell\neverybody where you got it!" },
    }, no = { { "say", "Oh… Is there nobody kind left in the\nworld?" } } },
  } },
}

-- What she says of the first POKéMON, from the fondest down.
local function fond(rows)
  local steps = { { "say", rows[#rows] } }
  for i = #rows - 1, 1, -1 do
    steps = { { "ifFond", rows[i][1], yes = { { "say", rows[i][2] } }, no = steps } }
  end
  return steps
end

local FRIEND = fond({
  { 250, "It's so happy with you! It must love\nyou with all its heart." },
  { 200, "I can feel that it trusts you.\nIt really does." },
  { 150, "It's friendly with you. I'd say that\nit's happy." },
  { 100, "It's very cute, that one." },
  { 50, "You should treat it better. It isn't\nused to you yet." },
  "It doesn't like you at all. Look at\nthat face!",
})
table.insert(FRIEND, 1, { "say", "Whoever is good to their POKéMON is\nloved in return.\\pLet me see your first one…" })

local QUIZ = {
  { "ask", "Welcome! Every day we ask our visitors\nthree questions. Shall we?", yes = {
    { "ask", "The first one! Are there POKéMON that\nonly come out at night?", yes = {
      { "ask", "Right! Now the second one. Is FALKNER\nthe LEADER of AZALEA TOWN?", yes = {
        { "say", "Oh, no! He's in VIOLET CITY. Come and\ntry again!" },
      }, no = {
        { "ask", "Very good! And the last one. Does KURT\nmake BALLS by hand?", yes = {
          { "say", "Three out of three! We'll say your\nname on the air tonight.\\p"
            .. "What a pity that you can't hear it on\nthe road. We're working on that!" },
        }, no = { { "say", "But he does, one by one! Come and try\nagain." } } },
      } },
    }, no = { { "say", "There are! Haven't you heard HOOTHOOT?\nCome and try again." } } },
  }, no = { { "say", "Another day, then!" } } },
}

local TRAIN = {
  { "ifFacing", "up", yes = {
    { "say", "Do you have a PASS for the MAGNET\nTRAIN?\\p…No? Then I can't let you through.\nI'm sorry." },
  }, no = {
    { "say", "The MAGNET TRAIN goes to SAFFRON CITY,\non the other side of the sea." },
  } },
}

-- What wakes the odd tree of Route 36.
local BOTTLE = {
  { "ifItem", "ITEM_SQUIRTBOTTLE", yes = {
    { "say", "Be careful with that tree, will you?" },
    { "stop" },
  } },
  { "ifSet", "FLORIA_OFF_SHOP", yes = {
    { "say", "My sister went to ROUTE 36 to look at\na tree that moves without any wind.\\p"
      .. "What if it's dangerous?" },
  }, no = { { "ifSet", "PLAIN_BADGE", yes = {
    { "say", "You want my bottle, too? I don't want\nyou to get hurt…\\p"
      .. "Oh, you beat WHITNEY? Then you'll be\nall right. Here it is!" },
    { "item", "ITEM_SQUIRTBOTTLE" },
  }, no = {
    { "say", "FLORIA wants to borrow my bottle to\nwater that tree of ROUTE 36.\\p"
      .. "Not without somebody strong at her\nside. As strong as WHITNEY!" },
  } } } },
}

return {
  TownInsides.center("JO_GOLDENROD_CENTER", TOWN, 1, 5, {
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 10, 6, "right", talk = {
      { "say", "The LEADER here cries when she loses.\\p"
        .. "Don't leave at once, or you'll go\nwithout your BADGE!" },
    } },
    { "OBJ_EVENT_GFX_WOMAN_2", 4, 7, "down", restless = true, talk = {
      { "say", "If I had a BICYCLE, I'd get across the\ncity in no time." },
    } },
  }),
  {
    id = "JO_GOLDENROD_NAMES_HOUSE",
    mapType = INSIDE,
    song = "MUS_RG_CELADON",
    room = { walls = "home", width = 11, height = 8 },
    things = { { "bookcase", 0, 0 }, { "bookcase", 2, 0 }, { "window", 5, 0 }, { "television", 8, 0 },
      { "diningTable", 2, 3 }, { "plant", 0, 6 }, { "plant", 10, 6 }, { "mat", 4, 7 } },
    doors = { { 5, 7, "down", to = TOWN, at = 3 } },
    people = {
      { "OBJ_EVENT_GFX_OLD_MAN_1", 5, 2, "down", name = "rater", same = { "FR_LAVENDER_TOWN_HOUSE2", 1 } },
      { "OBJ_EVENT_GFX_LASS", 8, 5, "left", talk = {
        { "say", "He's my grandpa. When I was born, it\ntook him three weeks." },
      } },
    },
    signs = {
      { 0, 1, "“Ten thousand names”.\nHe has written most of them." },
      { 1, 1, "“Ten thousand names”.\nHe has written most of them." },
    },
  },
  {
    id = "JO_GOLDENROD_FLOWER_SHOP",
    mapType = INSIDE,
    song = "MUS_RG_CELADON",
    room = { walls = "bright", width = 11, height = 8 },
    things = { { "flowerStand", 0, 0 }, { "window", 4, 0 }, { "flowerStand", 8, 0 }, { "redBucket", 3, 1 },
      { "blueBucket", 7, 1 }, { "yellowBucket", 0, 3 }, { "redBucket", 0, 4 }, { "blueBucket", 0, 5 },
      { "blueBucket", 10, 3 }, { "yellowBucket", 10, 4 }, { "redBucket", 10, 5 }, { "showTable", 4, 3 },
      { "mat", 4, 7 } },
    doors = { { 5, 7, "down", to = TOWN, at = 4 } },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_1", 3, 4, "down", talk = BOTTLE },
      { "OBJ_EVENT_GFX_LASS", 8, 4, "down", name = "floria", hidden = "FLORIA_OFF_SHOP", restless = true, talk = {
        { "ifSet", "TREE_FELL", yes = {
          { "say", "FLORIA: So it was a POKéMON! I knew\nit!" },
        }, no = { { "ifSet", "PLAIN_BADGE", yes = {
          { "say", "FLORIA: You beat WHITNEY? Wow! Ask my\nsister now!" },
        }, no = {
          { "say", "FLORIA: My sister says that tree may\nbe dangerous.\\p"
            .. "If I could beat WHITNEY, maybe she'd\nlend me her bottle…" },
        } } } },
      } },
    },
    signs = {},
  },
  {
    id = "JO_GOLDENROD_STATION",
    mapType = INSIDE,
    song = "MUS_RG_VERMILLION",
    room = { walls = "laboratory", width = 15, height = 10 },
    things = { { "map", 2, 0 }, { "labWindow", 5, 0 }, { "stepsUp", 7, 1 }, { "labWindow", 9, 0 }, { "notes", 11, 0 },
      { "plant", 0, 1 }, { "plant", 14, 1 }, { "showTable", 1, 5 }, { "showTable", 11, 5 }, { "plant", 0, 8 },
      { "plant", 14, 8 }, { "mat", 6, 9 } },
    doors = { { 7, 9, "down", to = TOWN, at = 5 } },
    people = {
      { "OBJ_EVENT_GFX_POLICEMAN", 7, 3, "down", name = "officer", talk = TRAIN },
      { "OBJ_EVENT_GFX_GENTLEMAN", 10, 7, "left", talk = {
        { "say", "I'm the PRESIDENT of all this. I\ndreamt of a train faster than any\\lPOKéMON.\\p"
          .. "And there it is! With it KANTO is just\nnext door." },
      } },
      { "OBJ_EVENT_GFX_HIKER", 4, 4, "right", restless = true, talk = {
        { "say", "The train isn't here yet. What if I\ncarry everybody on my back?\\p…No. Better not." },
      } },
    },
    signs = {
      { 2, 1, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 3, 1, "The line: GOLDENROD CITY, the sea, and\nSAFFRON CITY." },
      { 11, 1, "TO SAFFRON CITY\nPlease have your PASS ready." },
    },
  },
  {
    id = "JO_GOLDENROD_BIKE_SHOP",
    mapType = INSIDE,
    like = "FR_CERULEAN_CITY_BIKE_SHOP",
    doors = { { 5, 8, "down", to = TOWN, at = 6 } },
    people = { { "OBJ_EVENT_GFX_CLERK", 7, 3, "down", name = "seller", talk = BICYCLE } },
    signs = {
      { 4, 3, "A brand new BICYCLE!" }, { 4, 4, "A brand new BICYCLE!" }, { 2, 3, "A brand new BICYCLE!" },
      { 2, 7, "Just out: a BICYCLE that folds!" },
    },
  },
  {
    id = "JO_GOLDENROD_FRIENDS_HOUSE",
    mapType = INSIDE,
    song = "MUS_RG_CELADON",
    room = { walls = "home", width = 11, height = 8 },
    things = { { "sink", 0, 0 }, { "fridge", 2, 0 }, { "window", 5, 0 }, { "cupboard", 8, 0 },
      { "greenTable", 2, 3 }, { "plant", 0, 6 }, { "plant", 10, 6 }, { "mat", 4, 7 } },
    doors = { { 5, 7, "down", to = TOWN, at = 7 } },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_1", 1, 4, "down", name = "friend", talk = FRIEND },
      { "OBJ_EVENT_GFX_FAT_MAN", 8, 3, "down", restless = true, talk = {
        { "say", "I lose, and mine faint. I lose again,\nand they faint again…\\p"
          .. "Maybe that's why they don't like me." },
      } },
      { "OBJ_EVENT_GFX_LITTLE_BOY", 9, 5, "left", talk = {
        { "say", "When I use something on my POKéMON, it\njumps for joy!" },
      } },
    },
    signs = {},
  },
  {
    id = "JO_GOLDENROD_GAME_CORNER",
    mapType = INSIDE,
    like = "FR_CELADON_CITY_GAME_CORNER",
    doors = { { 9, 13, "down", to = TOWN, at = 10 } },
    people = {
      { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 4, 2, "down", name = "prizes", talk = {
        { "say", "Welcome! I'm so sorry: the machines\nare being looked at.\\p"
          .. "Without them there are no coins, and\nwithout coins no prizes." },
      } },
      { "OBJ_EVENT_GFX_BALDING_MAN", 4, 7, "right", talk = {
        { "say", "This one pays more than the others.\\pI'm keeping my place until it's back." },
      } },
      { "OBJ_EVENT_GFX_GENTLEMAN", 13, 8, "left", talk = {
        { "say", "It took me months to win BLIZZARD for\nmy POKéMON. It was worth it!" },
      } },
      { "OBJ_EVENT_GFX_FISHER", 8, 11, "down", restless = true, talk = {
        { "say", "I lost everything in one afternoon.\\p"
          .. "I was so angry that I threw my COIN\nCASE away, down in the UNDERGROUND!" },
      } },
    },
    signs = { { 5, 6, "OUT OF ORDER" }, { 5, 9, "OUT OF ORDER" }, { 6, 7, "OUT OF ORDER" },
      { 11, 8, "OUT OF ORDER" }, { 12, 6, "Somebody left a drink here.\nIt smells sweet." },
      { 12, 9, "OUT OF ORDER" }, { 17, 7, "OUT OF ORDER" } },
  },
  {
    id = "JO_GOLDENROD_POINTS_HOUSE",
    mapType = INSIDE,
    song = "MUS_RG_CELADON",
    room = { walls = "wooden", width = 10, height = 8 },
    things = { { "woodenBookcase", 0, 0 }, { "woodenWindow", 3, 0 }, { "painting", 6, 0 }, { "woodenSink", 8, 0 },
      { "woodenTable", 3, 3 }, { "plant", 0, 6 }, { "plant", 9, 6 }, { "mat", 3, 7 } },
    doors = { { 4, 7, "down", to = TOWN, at = 11 } },
    people = {
      { "OBJ_EVENT_GFX_COOLTRAINER_M", 2, 4, "right", talk = {
        { "say", "Once, in the middle of a battle, my\nPOKéMON stood there doing nothing.\\p"
          .. "Its moves had no PP left. Not one!" },
      } },
      { "OBJ_EVENT_GFX_LASS", 7, 5, "left", talk = {
        { "say", "If a healthy POKéMON can't use its\nmoves, take it to a CENTER.\\p"
          .. "Or give it an ETHER, if you have one." },
      } },
    },
    signs = {
      { 0, 1, "“The points that count”.\nIt's about PP. It's quite long." },
      { 1, 1, "“The points that count”.\nIt's about PP. It's quite long." },
    },
  },
  {
    id = "JO_RADIO_TOWER_1F",
    mapType = INSIDE,
    song = "MUS_RG_CELADON",
    room = { walls = "laboratory", width = 17, height = 9 },
    things = { { "notes", 2, 0 }, { "labWindow", 5, 0 }, { "labWindow", 7, 0 }, { "computer", 9, 0 },
      { "notes", 12, 0 }, { "stepsUp", 14, 1 }, { "showTable", 4, 4 }, { "machines", 0, 0 }, { "plant", 0, 7 },
      { "plant", 16, 7 },
      { "mat", 7, 8 } },
    doors = { { 8, 8, "down", to = TOWN, at = 12 } },
    people = {
      { "OBJ_EVENT_GFX_CABLE_CLUB_RECEPTIONIST", 5, 3, "down", name = "reception", talk = {
        { "say", "Welcome! I'm sorry, but today nobody\nmay go up. They're on the air." },
      } },
      { "OBJ_EVENT_GFX_WOMAN_2", 11, 4, "down", name = "quiz", talk = QUIZ },
      { "OBJ_EVENT_GFX_POLICEMAN", 14, 3, "down", name = "stairs", talk = {
        { "say", "Only those who work here may go up.\nCome back another day!" },
      } },
      { "OBJ_EVENT_GFX_LASS", 2, 5, "right", restless = true, talk = {
        { "say", "BEN's voice is so sweet… I leave the\nradio on just to hear him." },
      } },
      { "OBJ_EVENT_GFX_YOUNGSTER", 13, 6, "left", talk = {
        { "say", "I like MARY, the one who talks about\nPOKéMON with PROF. OAK.\\p"
          .. "I've never seen her. Only heard her." },
      } },
    },
    signs = {
      { 2, 1, "1F RECEPTION\n2F SALES\\l3F OFFICES\\l4F STUDIOS\\l5F DIRECTOR" },
      { 12, 1, "THE LUCKY NUMBER!\nListen to us, and it may be yours." },
    },
  },
}
