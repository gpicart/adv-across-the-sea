-- The player's home in New Bark Town, both floors.
local function mom(words)
  return { { "say", words }, { "rest" }, { "say", "MOM: There, as good as new!\nCall if you're late for dinner." } }
end

-- When they come home without a POKéMON that can fight.
local waking = {
  { "walk", "mom", "look down" },
  { "say", "MOM: {PLAYER}! Look at the state\nof you… all of you!\\pSit down. Dinner can wait." },
  { "rest" },
  { "say", "MOM: There. That's better, isn't it?\\p"
    .. "It's no shame to turn back. There's\nalways a CENTER on the road, too." },
  { "walk", "mom", "look left" },
}

return {
  {
    id = "JO_PLAYERS_HOUSE_1F",
    mapType = 8, -- an inside
    song = "MUS_LITTLEROOT",
    room = { walls = "home", width = 12, height = 9 },
    things = {
      { "sink", 0, 0 },
      { "fridge", 2, 0 },
      { "cupboard", 3, 0 },
      { "window", 5, 0 },
      { "television", 7, 0 },
      { "stairsUp", 9, 1 },
      { "diningTable", 2, 3 },
      { "plant", 0, 7 },
      { "plant", 11, 7 },
      { "mat", 4, 8 },
    },
    doors = {
      { 5, 8, "down", to = "JO_NEW_BARK_TOWN", at = 2 },
      { 9, 2, "stairsUp", to = "JO_PLAYERS_HOUSE_2F", at = 1 },
    },
    people = {
      { "OBJ_EVENT_GFX_WOMAN_2", 7, 4, "left", name = "mom", talk = {
        { "ifIs", "ELM", 0, yes = {
          { "say", "MOM: PROF. ELM was asking for you,\n{PLAYER}. He sounded excited.\\p"
            .. "His laboratory is the big house to\nthe west. And comb your hair!" },
        }, no = {
          { "ifIs", "ELM", 1, yes = {
            { "say", "MOM: An errand for PROF. ELM?\nWith a POKéMON of your own?\\p"
              .. "Go on, then! Don't keep it waiting." },
          }, no = mom("MOM: What a lovely POKéMON!\nSit down, both of you.") },
        } },
      } },
    },
    bed = { heal = 90, x = 7, y = 5, healer = 1, script = "waking" },
    scripts = { waking = waking },
    signs = {
      { 0, 1, "The sink shines. It must be MOM's\nturn this week." },
      { 1, 1, "The sink shines. It must be MOM's\nturn this week." },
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
    room = { walls = "home", width = 11, height = 8 },
    things = {
      { "desk", 0, 0 },
      { "drawers", 2, 0 },
      { "bookcase", 3, 0 },
      { "notes", 5, 0 },
      { "stairsDown", 8, 1 },
      { "gameRug", 3, 4 },
      { "aerial", 5, 3 },
      { "bed", 0, 4 },
      { "plant", 10, 6 },
    },
    doors = { { 10, 2, "stairsDown", to = "JO_PLAYERS_HOUSE_1F", at = 2 } },
    signs = {
      { 0, 1, "{PLAYER}'S computer. The desktop is a\nphoto of the sea." },
      { 1, 1, "Drawings of every POKéMON that ever\ncame near the window." },
      { 3, 1, "“A guide to JOHTO”, with a bookmark\nin every chapter." },
      { 4, 1, "“A guide to JOHTO”, with a bookmark\nin every chapter." },
      { 5, 1, "“Tidy the room.” It's been there\nfor a while." },
      { 5, 5, "The game is on pause.\nOne life left…" },
    },
  },
}
