-- Route 32, from Violet City to Union Cave: hills, the lake with its long
-- pier, a POKéMON CENTER where the anglers rest, and the way to the RUINS OF
-- ALPH.
local FIRST_ROW = 10 -- where a TRAINER of Violet stops who has not beaten FALKNER

local WAIT = {
  { "walk", "guard", "look left", "!" },
  { "say", "Hey, wait! Why such a hurry?" },
  { "walk", "player", "look right" },
}

local ASKS = {
  { "ifSet", "ZEPHYR_BADGE", no = {
    { "say", "Have you been to VIOLET's GYM?\\p"
      .. "There you find out what your POKéMON\ncan do, and what you can.\\p"
      .. "Every TRAINER of JOHTO goes through\nit. Come back when you have!" },
    { "walk", "player", "up", "up" },
  }, yes = {
    { "ifSet", "AIDE_AWAY", no = {
      { "say", "{PLAYER}, aren't you? Somebody with\nglasses was asking about you.\\p"
        .. "He's waiting at the CENTER of VIOLET.\nHe looked worried!" },
      { "walk", "player", "up", "up" },
    }, yes = {
      { "say", "What fine POKéMON! I can see that\nVIOLET CITY did them good.\\p"
        .. "Take this, so that you remember us." },
      { "item", "ITEM_MIRACLE_SEED" },
      { "set", "SEED_GIVEN" },
      { "var", "ROUTE_32", 1 },
      { "say", "Held by a POKéMON, it makes its\nGRASS-type moves stronger." },
    } },
  } },
}

local function join(...)
  local out = {}
  for _, list in ipairs({ ... }) do
    for _, step in ipairs(list) do out[#out + 1] = step end
  end
  return out
end

local cells = {}
for x = 22, 23 do cells[#cells + 1] = { x, FIRST_ROW } end

local TAIL = {
  { "ask", "Psst! A SLOWPOKETAIL. Tasty, and good\nfor you! For you, ¥1,000,000. Yes?", yes = {
    { "say", "…You don't have it, do you?\nAnd I thought you were rich." },
  }, no = {
    { "say", "No? Then get out of the way!\nYou're scaring my customers." },
  } },
}

return {
  id = "JO_ROUTE_32",
  mapType = 3, -- a route
  song = "MUS_RG_ROUTE3",
  border = "t",
  grid = [[
    tttttttttttttttttt,,tttttttttttt
    tttttttttttttttttt,,tttttttttttt
    ,,,,,,,,,,tt,,,,,,,,tttttttttttt
    ,,,,,,,,,,tt,i,,,,,,tttttttttttt
    ,,,,,,,,........,,,,,,tttttttttt
    ,,,,,,,,........ff,,,,tttttttttt
    tttttttttttttttt,,,,f,,,tttttttt
    tttttttttttttttt,i,,ff,,tttttttt
    tttt^^^^tttttt^^^^^^tt,,tttttttt
    tttt^^^^tttttt^^^^^^tt,,tttttttt
    ttttoo^^^^tt^^^^^^^^^^,,tttttttt
    ttttoo^^^^tt^^^^^^^^^^,,tttttttt
    ttttoo^^^^tt....^^^^^^,,tttttttt
    ttttoo^^^^tt....^^^^^^,,tttttttt
    tttt^^^^^^tttt....ff,>,,tttttttt
    tttt^^^^^^tttt....,f,>,,tttttttt
    tttt^^^^^^tttt..^^,,,>ggtttttttt
    tttt^^^^^^tttt..^^,,vJggtttttttt
    tttt....tttttt,,^^^^ggggtttttttt
    tttt....tttttt,,^^^^ggggtttttttt
    tttttttttttttt,,^^^^,,ggtttttttt
    tttttttttttttt,b^^^^,,ggtttttttt
    tttttttttttttt,,ggggggtttttttttt
    tttttttttttttt,,ggggggtttttttttt
    ttttttttttttttgg,,ggtttttttttttt
    ttttttttttttttgg,,ggtttttttttttt
    tttttttttttt,f,,..tt^^^^tttttttt
    ttttttttttttff,,..tt^^^^tttttttt
    ttttttttgg^^^^^^..^^^^^^tttttttt
    ttttttttgg^^^^^^V.^^^^^^tttttttt
    ttttttgggg^^^^^^..^^^^^^tttttttt
    ttttttgggg^^^^^^..^^^^^^tttttttt
    ttttttgggg^^^^,,..^^^^^^tttttttt
    ttttttgggg^^^^,,..^^^^^^tttttttt
    ttttttgggggg......^^^^^^tttttttt
    ttttttgggggg......^^^^^^tttttttt
    tttttt........^^^^^^^^^^tttttttt
    tttttt........^^^^^^^^^^tttttttt
    tttttt..^^^^^^^^^^^^^^^^tttttttt
    tttttt..^^^^^^^^^^^^^^^^tttttttt
    tttttt..^^^^^^^^^^^^^^^^tttttttt
    tttttt..^^^^^^^^^^^^^^^^tttttttt
    tttttt..,,gggggg~~rr~~~~wwwwwwww
    tttttt..ffgggggg~~rr~~~~wwwwwwww
    tttt....~~~~~~==~~~~~~~~wwwwwwww
    tttt....~~~~~~==~~~~~~~~wwwwwwww
    tttt,,gg~~~~~~==~~~~~~~~wwwwwwww
    tttt,,gg~~~~~~==~~~~~~~~wwwwwwww
    tttt,,gg~~~~~~==~~~~~~~~wwwwwwww
    tttt,,gg~~~~~~==~~~~~~~~wwwwwwww
    ttttggtt~~======~~~~~~~~wwwwwwww
    ttttggtt~~======~~~~~~~~wwwwwwww
    ttttggtt~~~~~~==~~rr~~~~wwwwwwww
    ttttggtt~~~~~~==~~rr~~~~wwwwwwww
    ttttggttgggg~~====~~~~~~wwwwwwww
    ttttggttgggg~~====~~~~~~wwwwwwww
    ttttggttttgg~~~~==~~~~~~wwwwwwww
    ttttggttttgg~~~~==~~~~~~wwwwwwww
    tttt,,ttgggg~~~~==rr~~~~wwwwwwww
    tttt,,ttgggg~~~~==rr~~~~wwwwwwww
    tttt,,ggggtt~~~~==~~~~~~wwwwwwww
    tttt,,ggggtt~~~~==~~~~~~wwwwwwww
    ttttgggg,,tttt....tt~~~~wwwwwwww
    ttttgggg,,tttt....tt~~~~wwwwwwww
    ttttgggg,,......tttt~~~~wwwwwwww
    ttttgggg,,......tttt~~~~wwwwwwww
    ttttgg,,....tttttttt~~~~wwwwwwww
    ttttgg,,....tttttttt~~~~wwwwwwww
    ttttttff..ttbbbbbbtt~~~~wwwwwwww
    tttttt,f..tt,,,,,,tt~~~~wwwwwwww
    tttttt,,..bb,btttttt~~~~wwwwwwww
    tttttt,,..bb,,tttttt~~~~wwwwwwww
    tttttt,,.....,,,,,tt~~~~wwwwwwww
    tttttt,,.....,,,,,tt~~~~wwwwwwww
    tttt^^^^^^,,.,,,,,tt~~~~wwwwwwww
    tttt^^^^^^,,.,,,,,tt~~~~wwwwwwww
    tttt^^^^^^,,......tt~~~~wwwwwwww
    tttt^^^^^^,,......tt~~~~wwwwwwww
    tttt^^^^^^^^^^..tttttt~~wwwwwwww
    tttt^^^^^^^^^^..tttttt~~wwwwwwww
    tttt^^^^^^^^^^..tttttt~~wwwwwwww
    tttt^^^^^^^^^^..tttttt~~wwwwwwww
    tttt^^^^^^,,,>..^^tttttttttttttt
    tttt^^^^^^v,vJ..^^tttttttttttttt
    tttt^^^^^^........tttttttttttttt
    tttt^^^^^^........tttttttttttttt
    tttt^^^^^^^^..i...tttttttttttttt
    tttt^^^^^^^^......tttttttttttttt
    tttt^^^^^^^^^^^^^^^^tttttttttttt
    tttt^^^^^^^^^^^^^^^^tttttttttttt
    tttt^^^^^^^^^^^^^^^^tttttttttttt
    tttt^^^^^^^^^^^^^^^^tttttttttttt
  ]],
  things = {
    { "center", 13, 75 }, { "mouth", 10, 81 }, { "mouth", 6, 17 }, { "sideGate", 1, 5 },
    { "pillar", 9, 48 }, { "pillar", 25, 48 }, { "railBridge", 0, 46 },
  },
  doors = {
    { 15, 75, "door", to = "JO_ROUTE_32_CENTER", at = 1 },
    { 10, 81, "opening", to = "JO_UNION_CAVE_1F", at = 1 },
    { 8, 4, "left", to = "JO_RUINS_EAST_GATE", at = 2 },
  },
  connections = {
    { map = "JO_VIOLET_CITY", dir = "north", offset = 4 },
  },
  people = {
    { "OBJ_EVENT_GFX_CUT_TREE", 14, 21, "down", name = "cut1" },
    { "OBJ_EVENT_GFX_COOLTRAINER_M", 23, FIRST_ROW, "left", name = "guard", talk = {
      { "ifSet", "SEED_GIVEN", yes = {
        { "say", "What you learned in VIOLET CITY will\nbe with you all the way." },
      }, no = {
        { "say", "SPROUT TOWER first, then the GYM.\nThat's how it's done in VIOLET." },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 16, 24, "right", name = "albert", trainer = "albert", sight = 4, talk = {
      { "say", "I'll look for more POKéMON.\nNew ones, and stronger!" },
    } },
    { "OBJ_EVENT_GFX_PICNICKER", 14, 32, "left", name = "liz", trainer = "liz", sight = 5, talk = {
      { "say", "And in the middle of my call! Now I\nhave to begin the story again." },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 8, 65, "right", name = "gordon", trainer = "gordon", sight = 4, talk = {
      { "say", "There's something moving in the grass.\nI'll go and see." },
    } },
    { "OBJ_EVENT_GFX_CAMPER", 7, 47, "left", name = "roland", trainer = "roland", sight = 4, talk = {
      { "say", "Winning was never the point. That's\nwhat I tell them afterwards." },
    } },
    { "OBJ_EVENT_GFX_FISHER", 12, 51, "right", name = "justin", trainer = "justin", sight = 1, talk = {
      { "say", "Quiet, and a calm mind. In fishing\nand in battles it's the same." },
    } },
    { "OBJ_EVENT_GFX_FISHER", 16, 58, "right", name = "ralph", trainer = "ralph", sight = 3, talk = {
      { "say", "Fishing is for all your life.\nAnd so are POKéMON!" },
    } },
    { "OBJ_EVENT_GFX_FISHER", 10, 50, "left", name = "henry", trainer = "henry", sight = 3, talk = {
      { "say", "The ones I've only just caught aren't\nready. Of course not." },
    } },
    { "OBJ_EVENT_GFX_CAMPER", 15, 84, "right", name = "peter", trainer = "peter", sight = 4, talk = {
      { "say", "FALKNER gave me that BADGE himself.\nI should train where he does." },
    } },
    { "OBJ_EVENT_GFX_FISHER", 19, 15, "right", name = "roarer", talk = {
      { "ifSet", "ROAR_GIVEN", yes = {
        { "say", "GRAAAH!\nThat's how you do it!\\p"
          .. "When it hears that, a wild POKéMON\ndoesn't wait to see who it was." },
      }, no = {
        { "say", "GRAAAH!\nI shout, and everybody runs away!\\p"
          .. "But you came closer. I like that!\nHere, this is for you." },
        { "item", "ITEM_TM05" },
        { "set", "ROAR_GIVEN" },
        { "say", "GRAAAH!\nIt's ROAR, what else?" },
      } },
    } },
    { "OBJ_EVENT_GFX_LASS", 17, 69, "left", name = "frieda", talk = {
      { "ifDay", "friday", yes = {
        { "ifSet", "FRIEDA_GAVE", yes = {
          { "say", "FRIEDA: Which day do you like best?\nMine is Friday, of course!" },
        }, no = {
          { "say", "FRIEDA: It's Friday, at last! I'm\nFRIEDA of Friday.\\p"
            .. "You found me in here? Then this is\nyours!" },
          { "item", "ITEM_POISON_BARB" },
          { "set", "FRIEDA_GAVE" },
          { "say", "FRIEDA: Give it to a POKéMON with\nPOISON-type moves. They get stronger!" },
        } },
      }, no = {
        { "say", "FRIEDA: So it isn't Friday today?\nThen there's nothing to do…" },
      } },
    } },
    { "OBJ_EVENT_GFX_BALDING_MAN", 11, 72, "left", name = "seller", talk = TAIL },
    { "OBJ_EVENT_GFX_ITEM_BALL", 10, 55, "down", name = "ball1", hidden = "ROUTE_32_BALL",
      found = "ITEM_GREAT_BALL" },
    { "OBJ_EVENT_GFX_ITEM_BALL", 7, 32, "down", name = "ball2", hidden = "ROUTE_32_REPEL", found = "ITEM_REPEL" },
  },
  buried = {
    { 16, 69, "ITEM_GREAT_BALL", hidden = "ROUTE_32_HIDDEN_BALL" },
    { 15, 42, "ITEM_SUPER_POTION", hidden = "ROUTE_32_HIDDEN_POTION" },
  },
  signs = {
    { 17, 7, "ROUTE 32\nVIOLET CITY - AZALEA TOWN" },
    { 13, 3, "RUINS OF ALPH\nEast way in" },
    { 16, 75, "POKéMON CENTER\nRest before UNION CAVE!" },
    { 14, 86, "UNION CAVE\nThrough it, AZALEA TOWN." },
  },
  scenes = { { cells = cells, var = "ROUTE_32", is = 0, steps = join(WAIT, ASKS) } },
}
