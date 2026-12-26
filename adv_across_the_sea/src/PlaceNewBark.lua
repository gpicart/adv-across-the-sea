-- Silver comes up the road once the player has a POKéMON; `y` is the row they
-- meet on.  He moves to CHERRYGROVE CITY when there is one.
local function onRoad(y)
  local aside = y == 14 and "up" or y == 16 and "down"
  local come = { "walk", "silverRoad", "right", "right", "right", "right", "right", "right" }
  if aside then come[#come + 1] = aside end
  come[#come + 1] = "right"
  local steps = {
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "clear", "SILVER_OFF_ROAD" },
    { "appear", "silverRoad" },
    { "walk", "player", "look left", "!", "wait" },
    come,
    { "say", "…You again. The one from the\nlaboratory.\\p"
      .. "He gave you a POKéMON? You?\nWhat a waste.\\p"
      .. "I helped myself to a good one.\nI'll show you the difference!" },
    { "fight", "silverRoad", won = {
      { "say", "…Humph. Enjoy it while it lasts.\\p"
        .. "I'm going to be the strongest\nTRAINER there is. Remember that." },
    }, lost = {
      { "say", "…Humph. See? You don't deserve\nthat POKéMON.\\p"
        .. "I'm going to be the strongest\nTRAINER there is. Remember that." },
    } },
    { "song", "MUS_RG_RIVAL_EXIT" },
    { "walk", "silverRoad", "left", "left", "left", "left", "left", "left", "left", "left" },
    { "leave", "silverRoad" },
    { "set", "SILVER_OFF_ROAD" },
    -- The one he took is not on Elm's table any more.
    { "ifIs", "STARTER", 0, yes = { { "set", "FIRE_TAKEN" } } },
    { "ifIs", "STARTER", 1, yes = { { "set", "WATER_TAKEN" } } },
    { "ifIs", "STARTER", 2, yes = { { "set", "GRASS_TAKEN" } } },
    { "var", "ELM", 3 },
    { "song" },
  }
  return { cells = { { 12, y } }, var = "ELM", is = 2, steps = steps }
end

-- New Bark Town: Elm's laboratory, the player's home and two neighbours.  The
-- rocks in the water close the way to the east until Johto's eight badges are
-- won.  Around it there are eight cells to each side and two above and below
-- that nobody reaches, so that the woods and the sea are seen going on.
return {
  id = "JO_NEW_BARK_TOWN",
  mapType = 1, -- a town
  song = "MUS_LITTLEROOT",
  border = "t",
  grid = [[
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,ff,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,ff,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,f,,,,,,,tttttttttttt
    tttttttttttttttt,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttt,,,,,,,,,,,......,,,,....,,,,,tttttttt
    tttttttt,,,ff,,,,,,......,,,,....,,,,,tttttttt
    ::::::::.........................,~~rrwwwwwwww
    ::::::::.........................,~~rrwwwwwwww
    ::::::::.........................,~~rrwwwwwwww
    xxxxxxxx,,,,,,,,,,i....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rrwwwwwwww
    tttttttttt,,,,,,,,,....,,,,,,,,..,,,,,tttttttt
    ttttttttttf,,,,,,,,....,,,,,,,,..,,,,,tttttttt
    ttttttttttf,...........,,,...,,..,tttttttttttt
    tttttttttt,,.....................,tttttttttttt
    tttttttttt,,,,,,,,,..............,tttttttttttt
    tttttttttt,,,,,,,,,,,,,,,,,,,,,,,,tttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
    tttttttttttttttttttttttttttttttttttttttttttttt
  ]],
  things = {
    { "fenceCorner", 16, 7 },
    { "fence", 17, 7 },
    { "sideFence", 16, 8 },
    { "sideFence", 16, 9 },
    { "sideFence", 16, 10 },
    { "lab", 18, 11 },
    { "mailbox", 17, 11 },
    { "playersHome", 29, 11 },
    { "mailbox", 28, 11 },
    { "home", 12, 21 },
    { "home", 25, 21 },
    { "mailbox", 24, 21 },
  },
  doors = {
    { 19, 11, "door", to = "JO_ELMS_LAB", at = 1 },
    { 30, 11, "door", to = "JO_PLAYERS_HOUSE_1F", at = 1 },
    { 13, 21, "door", to = "JO_NEW_BARK_NEIGHBORS", at = 1 },
    { 26, 21, "door", to = "JO_FRIENDS_HOUSE", at = 1 },
    { 24, 8, "left", to = "JO_ELMS_HOUSE", at = 1 },
  },
  people = {
    { "silver", 16, 11, "right", hidden = "SILVER_GONE", talk = {
      { "say", "…So this is where he keeps them." },
      { "walk", "silver", "wait", "!" },
      { "say", "…What are you staring at?\nMind your own business!" },
      { "walk", "silver", "look right" },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 21, 16, "down", restless = true, talk = {
      { "say", "The light in the laboratory stays\non all night.\\p"
        .. "PROF. ELM forgets to sleep when he\nis on to something!" },
    } },
    { "OBJ_EVENT_GFX_OLD_WOMAN", 12, 14, "right", talk = {
      { "ifIs", "ELM", 2, yes = {
        { "say", "Off on an errand? Good for you!\\p"
          .. "If your POKéMON gets tired, go home.\nThere's no bed like your own." },
      }, no = {
        { "say", "West of here the grass is tall, and\nwild POKéMON jump out of it.\\p"
          .. "Don't go alone, dear!" },
      } },
    } },
    { "friend", 32, 13, "down", hidden = "FRIEND_INSIDE", talk = {
      { "ifGirl", yes = {
        { "say", "GOLD: {PLAYER}! PROF. ELM is looking\nfor you.\\p"
          .. "He was so excited that he put his\nglasses on upside down!" },
      }, no = {
        { "say", "KRIS: {PLAYER}! PROF. ELM is looking\nfor you.\\p"
          .. "He was so excited that he put his\nglasses on upside down!" },
      } },
    } },
    { "silver", 4, 15, "right", name = "silverRoad", hidden = "SILVER_OFF_ROAD" },
  },
  signs = {
    { 18, 17, "NEW BARK TOWN\n“The wind brings news of the sea.”" },
    { 17, 11, "PROF. ELM'S LABORATORY\nHis home is up the stairs." },
    { 28, 11, "{PLAYER}'S house" },
    { 24, 21, { { "ifGirl", yes = { { "say", "GOLD'S house" } }, no = { { "say", "KRIS'S house" } } } } },
  },
  scenes = { onRoad(14), onRoad(15), onRoad(16) },
}
