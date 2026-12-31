-- The player's home in New Bark Town, both floors; or that of somebody else,
-- for who came on the boat (`elsewhere`, src/Mothers.lua).
local RESTS = {
  { "say", "MOM: What a lovely POKéMON!\nSit down, both of you.",
    elsewhere = "{MOM}: What a lovely\nPOKéMON! Sit down, both of you." },
  { "rest" },
  { "say", "MOM: There, as good as new!\nCall if you're late for dinner.",
    elsewhere = "{MOM}: There, as good\nas new! Come again any time." },
}

local SINK = { { "say", "The sink shines. It must be MOM's\nturn this week.",
  elsewhere = "The sink shines. {KID} must\nhave had the last turn." } }

-- When they come home without a POKéMON that can fight.
local waking = {
  { "walk", "mom", "look down" },
  { "say", "MOM: {PLAYER}! Look at the state\nof you… all of you!\\pSit down. Dinner can wait.",
    elsewhere = "{MOM}: {PLAYER}! Look\nat the state of you… all of you!\\pSit down. I'll make some tea." },
  { "rest" },
  { "say", "MOM: There. That's better, isn't it?\\p"
    .. "It's no shame to turn back. There's\nalways a CENTER on the road, too.",
    elsewhere = "{MOM}: There. That's\nbetter, isn't it?\\p"
      .. "It's no shame to turn back. There's\nalways a CENTER on the road, too." },
  { "walk", "mom", "look left" },
}

local NEWS = { "say", "MOM: PROF. ELM was asking for you,\n{PLAYER}. He sounded excited.\\p"
  .. "His laboratory is the big house to\nthe west. And comb your hair!" }

-- She comes to the stairs, the first time that the player goes down.
local GOOD_MORNING = {
  { "ifIs", "ELM", 0, yes = {
    { "song", "MUS_HELP" },
    { "walk", "mom", "look right", "!", "wait" },
    { "walk", "mom", "up", "right", "look right" },
    { "walk", "player", "down", "look left" },
    NEWS,
    { "walk", "mom", "left", "down", "look left" },
    { "song" },
  } },
  { "var", "MOM_CAME", 1 },
}

return {
  {
    id = "JO_PLAYERS_HOUSE_1F",
    mapType = 8, -- an inside
    song = "MUS_LITTLEROOT",
    room = { walls = "oldFresh", width = 12, height = 9, mats = { 2, 4, 6, 3 } },
    things = {
      { "oldSink", 0, 0 }, { "oldIcebox", 2, 0 }, { "chinaCupboard", 3, 0 }, { "paperWindow", 5, 0 },
      { "oldTelevision", 7, 0 }, { "homeStairsUp", 9, 1 }, { "mealTable", 3, 4 }, { "smallPine", 0, 7 },
      { "smallPine", 11, 7 }, { "entrance", 4, 8 },
    },
    doors = {
      { 5, 8, "down", to = "JO_NEW_BARK_TOWN", at = 2 },
      { 9, 2, "stairsUp", to = "JO_PLAYERS_HOUSE_2F", at = 1 },
    },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_2", 7, 4, "left", name = "mom", talk = {
        { "ifIs", "ELM", 0, yes = {
          NEWS,
        }, no = {
          { "ifIs", "ELM", 1, yes = {
            { "say", "MOM: An errand for PROF. ELM?\nWith a POKéMON of your own?\\p"
              .. "Go on, then! Don't keep it waiting." },
          }, no = RESTS },
        } },
      } },
    },
    bed = { heal = 90, x = 7, y = 5, healer = 1, script = "waking" },
    scripts = { waking = waking },
    scenes = { { var = "MOM_CAME", is = 0, steps = GOOD_MORNING } },
    signs = {
      { 0, 1, SINK },
      { 1, 1, SINK },
      { 2, 1, "FRESH WATER, SODA POP, and a cake\nthat says “NOT YET”." },
      { 3, 1, "The good plates.\nThey're for guests." },
      { 4, 1, "The good plates.\nThey're for guests." },
      { 7, 1, "A boat race on TV. The one with the\nSLOWPOKE on the sail is winning!" },
    },
  },
  {
    id = "JO_PLAYERS_HOUSE_2F",
    mapType = 8,
    song = "MUS_LITTLEROOT",
    room = { walls = "oldFresh", width = 11, height = 8, mats = { 3, 4, 5, 3 } },
    things = {
      { "oldDesk", 0, 0 }, { "oldDrawers", 2, 0 }, { "oldBooks", 3, 0 }, { "oldNote", 5, 0 },
      { "homeStairsDown", 8, 1 }, { "gameSet", 5, 3 }, { "quilts", 0, 4 }, { "smallPine", 10, 6 },
    },
    doors = { { 10, 2, "stairsDown", to = "JO_PLAYERS_HOUSE_1F", at = 2 } },
    signs = {
      { 0, 1, { { "say", "{PLAYER}'S computer. The desktop is a\nphoto of the sea.",
        elsewhere = "{KID}'S computer. The desktop\nis a photo of the sea." } } },
      { 1, 1, "Drawings of every POKéMON that ever\ncame near the window." },
      { 3, 1, "“A guide to JOHTO”, with a bookmark\nin every chapter." },
      { 4, 1, "“A guide to JOHTO”, with a bookmark\nin every chapter." },
      { 5, 1, "“Tidy the room.” It's been there\nfor a while." },
      { 5, 5, "The game is on pause.\nOne life left…" },
    },
  },
}
