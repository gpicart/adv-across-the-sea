local WayLists = require((...):gsub("[^.]+$", "") .. "WayLists")
local step, rows = WayLists.step, WayLists.rows
local HOME = 13 -- the row where she stands, at the ninth column

-- Nobody goes into the tall grass without a POKéMON: she sees to that, and
-- walks back with them.
local function stopped(y, stage)
  return { cells = { { 7, y } }, var = "ELM", is = stage, steps = {
    { "song", "MUS_HELP" },
    { "walk", "watcher", "look left", "!" },
    { "say", "Wait! Where are you going?" },
    { "walk", "player", "look right" },
    step({ "walk", "watcher", "left" }, rows(HOME, y), "look left"),
    { "say", "There are wild POKéMON in the grass.\nYou can't go without one of yours!\\p"
      .. "Come back with me." },
    { "follow", "watcher", "right", "right", "right" },
    { "walk", "watcher", "look left" },
    { "say", "PROF. ELM was asking for you.\nGo and see him first, dear." },
    { "song" },
    step({ "walk", "watcher" }, rows(y, HOME), "left", "look down"),
  } }
end

-- Silver throws whoever talks to him one cell back; `way`: where they stand.
local function pushes(way, back)
  return {
    { "together", "player", "silver", "run " .. way },
    { "walk", "player", "look " .. back },
    { "walk", "silver", "wait", back },
  }
end

-- Between the rocks of the sea, until the way to the LEAGUE opens.
local function whirlpool(number)
  return { "whirlpool", 36, 15 + number, "down", name = "whirlpool" .. number, floats = true, hidden = "RISING_BADGE",
    talk = { { "say", "A big whirlpool. Nobody could swim\nacross it.\\p"
      .. "They say that it lets by whoever has\nCLAIR's BADGE." } } }
end

local scenes = {}
for y = 14, 17 do
  for stage = 0, 1 do scenes[#scenes + 1] = stopped(y, stage) end
end

-- New Bark Town: Elm's laboratory, the player's home and two neighbours.  The
-- rocks in the water close the way to the east, but for two whirlpools that
-- are there until Johto's last badge is won.  Around it there are cells that nobody reaches, so that the woods and
-- the sea are seen going on.  To the west is Route 29.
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
    .................................,~~rr~~~~~~~~
    .................................,~~rr~~~~~~~~
    tt...............................,~~~~~~~~~~~~
    tt,,,,,,,,,,,,,,,,i....,,,,,,,,..,~~~~~~~~~~~~
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rr~~~~~~~~
    tttttttttt,,,,,,,,,....,,,,,,,,..,~~rr~~~~~~~~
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
    { 20, 11, "door", to = "JO_ELMS_LAB", at = 1 },
    { 30, 11, "door", to = "JO_PLAYERS_HOUSE_1F", at = 1 },
    { 13, 21, "door", to = "JO_NEW_BARK_NEIGHBORS", at = 1 },
    { 26, 21, "door", to = "JO_FRIENDS_HOUSE", at = 1 },
    { 25, 8, "left", to = "JO_ELMS_HOUSE", at = 1 },
  },
  people = {
    { "silver", 18, 8, "right", hidden = "SILVER_GONE", talk = {
      { "say", "…So this is where he keeps them." },
      { "walk", "silver", "wait", "!" },
      { "say", "…What are you staring at?\nMind your own business!" },
      { "ifFacing", "right", yes = pushes("left", "right"), no = {
        { "ifFacing", "up", yes = pushes("down", "up"), no = pushes("up", "down") },
      } },
      { "walk", "silver", "look right" },
    } },
    { "OBJ_EVENT_GFX_FAT_MAN", 21, 16, "down", restless = true, talk = {
      { "say", "The light in the laboratory stays\non all night.\\p"
        .. "PROF. ELM forgets to sleep when he\nis on to something!" },
    } },
    { "OBJ_EVENT_GFX_OLD_WOMAN", 9, 13, "down", name = "watcher", talk = {
      { "ifIs", "ELM", 2, yes = {
        { "say", "Off on an errand? Good for you!\\p"
          .. "If your POKéMON gets tired, go home.\nThere's no bed like your own." },
      }, no = {
        { "say", "West of here the grass is tall, and\nwild POKéMON jump out of it.\\p"
          .. "Don't go alone, dear!" },
      } },
    } },
    { "friend", 32, 13, "down", hidden = "FRIEND_INSIDE", talk = {
      { "ifLyra", yes = {
        { "say", "ETHAN: {PLAYER}! PROF. ELM is looking\nfor you.\\p"
          .. "He was so excited that he put his\nglasses on upside down!" },
      }, no = {
        { "say", "LYRA: {PLAYER}! PROF. ELM is looking\nfor you.\\p"
          .. "He was so excited that he put his\nglasses on upside down!" },
      } },
    } },
    whirlpool(1), whirlpool(2),
  },
  signs = {
    { 18, 17, "NEW BARK TOWN\n“The wind brings news of the sea.”" },
    { 18, 11, "PROF. ELM'S LABORATORY\nHis home is up the stairs." },
    { 28, 11, { { "say", "{PLAYER}'S house", elsewhere = "{KID}'S house" } } },
    { 24, 21, { { "ifLyra", yes = { { "say", "ETHAN'S house" } }, no = { { "say", "LYRA'S house" } } } } },
  },
  connections = {
    { map = "JO_ROUTE_29", dir = "west", offset = 2 }, { map = "JO_ROUTE_27", dir = "east", offset = 8 },
  },
  scenes = scenes,
}
