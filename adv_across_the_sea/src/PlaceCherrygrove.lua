-- Cherrygrove City, by the sea: the first CENTER and the first MART of Johto,
-- and three homes.  The road from the east meets the one that goes north.
local WayLists = require((...):gsub("[^.]+$", "") .. "WayLists")
local times, step, rows = WayLists.times, WayLists.step, WayLists.rows

local GATE = 42 -- the column where the city begins: the trees leave two rows
local ROWS = { 10, 11 }

local SHOES = {
  { "ifSet", "FLAG_SYS_B_DASH", yes = {
    { "say", "GUIDE: Oh, you've got good shoes on\nalready! Then these, for the road." },
    { "item", "ITEM_POTION", 2 },
  }, no = {
    { "got", "GUIDE gave {PLAYER} the\nRUNNING SHOES!" },
    { "set", "FLAG_SYS_B_DASH" },
    { "say", "GUIDE: Hold the B Button to run.\nBut not indoors, please!" },
  } },
}

-- From where he waits to his door, (33, 13), round whoever talks to him.
local GOES_HOME = { "ifFacing", "up",
  yes = { step({ "walk", "guide" }, times(2, "left"), times(4, "down"), times(4, "left"), "up") },
  no = { step({ "walk", "guide" }, times(4, "down"), times(6, "left"), "up") } }

-- The old man shows the city to whoever comes for the first time: he waits at
-- (39, 10), on the road.
local function tour(y)
  return {
    { "song", "MUS_RG_FOLLOW_ME" },
    step({ "follow", "guide", "left" }, times(2, "left"), rows(y, 7), times(2, "left")),
    { "say", "GUIDE: This is a POKéMON CENTER.\nLeave your team at the counter, and\\lthey come back as good as new.\\p"
      .. "I stop by every day, and I don't even\nbattle!" },
    step({ "follow", "guide", "left" }, times(5, "left")),
    { "say", "GUIDE: This is a POKéMON MART.\nBALLS, POTIONS and all you need." },
    step({ "follow", "guide", "left" }, times(7, "left")),
    { "say", "GUIDE: ROUTE 30 goes out this way.\\p"
      .. "People are training their POKéMON up\nthere. If they see you, they fight!" },
    step({ "follow", "guide", "left" }, times(3, "left"), times(7, "down"), times(3, "left")),
    { "say", "GUIDE: And this is the sea.\nLook at it!\\p"
      .. "Some POKéMON are only found in the\nwater. One day you'll go and see." },
    step({ "follow", "guide", "left" }, "down", "right", "right", "up", times(12, "right")),
    { "walk", "guide", "look left" },
    { "song" },
    { "say", "GUIDE: Here…\nIt's my home! Thanks for the walk.\\p"
      .. "Let me give you a little something." },
    SHOES[1],
    { "say", "GUIDE: Good luck on your journey!" },
    { "sound", "SE_DOOR" },
    { "walk", "guide", "up" },
    { "leave", "guide" },
    { "set", "GUIDE_INSIDE" },
    { "clear", "GUIDE_OUTSIDE" },
    { "var", "GUIDE", 2 },
  }
end

local function onArrival(y)
  local steps = {
    step({ "walk", "guide", "!", "right", "right" }, rows(10, y), { "look right" }),
    { "ask", "GUIDE: You're new at this, aren't\nyou? I can always tell!\\p"
      .. "Everybody is, once. Shall I show you\na few things?",
    yes = tour(y), no = {
      { "say", "GUIDE: Oh… I do enjoy it.\nCome and see me if you want." },
      step({ "walk", "guide" }, rows(y, 10), { "left", "left", "look down" }),
      { "var", "GUIDE", 1 },
    } },
  }
  return { cells = { { GATE, y } }, var = "GUIDE", is = 0, steps = steps }
end

-- Silver, on the way back to Elm: he comes from the east, where ROUTE 29 is
-- already, and goes on to the west.
local function silver(y)
  local aside = y == 10 and "down" or "up"
  local steps = {
    { "song", "MUS_RG_ENCOUNTER_RIVAL" },
    { "clear", "SILVER_OFF_ROAD" },
    { "place", "silver", 50, 10 },
    { "appear", "silver" },
    { "walk", "player", "look right", "!", "wait" },
    step({ "walk", "silver" }, times(6, "left"), rows(10, y), "left"),
    { "say", "…You. The one from the laboratory.\\p"
      .. "He gave you a POKéMON? You?\nWhat a waste.\\p"
      .. "Don't you get it? I've got a good\none too. I'll show you!" },
    { "fight", "silver1", won = { { "song", "MUS_RG_RIVAL_EXIT" }, { "say", "…Humph. Are you happy you won?" } },
      lost = { { "song", "MUS_RG_RIVAL_EXIT" }, { "say", "…Humph. That was a waste of time." } } },
    { "walk", "silver", aside, "left", "left" },
    { "walk", "player", "look left" },
    { "say", "Something falls from his pocket.\\p"
      .. "It's a TRAINER CARD. The name on it\nis SILVER." },
    { "walk", "silver", "look right", "!", "right" },
    { "say", "Hey! Give me that!\\p…You read my name, didn't you?" },
    { "say", "SILVER: I'm going to be the strongest\nTRAINER there is. Remember it." },
    step({ "walk", "silver" }, times(4, "left"), times(3, "up"), times(4, "left")),
    { "leave", "silver" },
    { "set", "SILVER_OFF_ROAD" },
    -- The one he took is not on Elm's table any more; he always takes one
    -- of JOHTO's.
    { "call", "ownTrio", cases = { {
      { "ifIs", "STARTER", 0, yes = { { "set", "FIRE_TAKEN" } } },
      { "ifIs", "STARTER", 1, yes = { { "set", "WATER_TAKEN" } } },
      { "ifIs", "STARTER", 2, yes = { { "set", "GRASS_TAKEN" } } },
    } } },
    { "clear", "OFFICER_GONE" },
    { "var", "ELM", 4 },
    { "song" },
  }
  return { cells = { { GATE, y } }, var = "ELM", is = 3, steps = steps }
end

local scenes = {}
for _, y in ipairs(ROWS) do scenes[#scenes + 1] = silver(y) end
for _, y in ipairs(ROWS) do scenes[#scenes + 1] = onArrival(y) end

return {
  id = "JO_CHERRYGROVE_CITY",
  mapType = 1, -- a town
  song = "MUS_RG_VERMILLION",
  border = "t",
  grid = [[
    tttttttttttttttttttttttt..ttttttttttttttttoooott
    tttttttttttttttttttttttt..ttttttttttttttttoooott
    tttttttttttttttttttttttt..tttt,,,,,,,,,,ttoooott
    tttttttttttttttttttttttt..tttt,,,,,,,,,,ttoooott
    wwwwwwwwtttttttttttttttt..tttt,,,,,,,,,,tttttttt
    wwwwwwwwtttttttttttttttt..tttt,,,,,,,,,,tttttttt
    wwwwwwww~~rr~~yy~~rryy,,................tttttttt
    wwwwwwww~~rr~~yy~~rryy,,................tttttttt
    wwwwwwww~~~~~~~~~~yyyy,,,,,,,,,,,,,,,,..,[ffffff
    wwwwwwww~~~~~~~~~~yyyyy,,,,,,,ff,,,,,,..,[FFFFFF
    wwwwwwww~~~~~~~~~~yyyy,,,,,,,,f,,,,,,...........
    wwwwwwww~~~~~~~~~~yyyy,,,,,,,,f,,,,,,...........
    wwwwwwww~~~~~~~~~~yyyy,,...,,,,,,,,,,..,,itttttt
    wwwwwwww~~~~~~~~~~yyy,,,...,,,,i,,,,,..,,,tttttt
    wwwwwwwwrr~~~~~~~~yyyy,,...............,,,,,tttt
    wwwwwwwwrr~~~~~~~~yyyy,,...............,,,,,tttt
    wwwwwwww~~~~rr~~~~~~yyyy,,,,,,,,,,,,..,,,,,,tttt
    wwwwwwww~~~~rr~~~~~~yyyy,,,,,,FFFFFF..,,,,,,tttt
    wwwwwwww~~~~~~yyyy~~~~~~ttttttffffff.....,tttttt
    wwwwwwww~~~~~~yyyy~~~~~~ttttttffffff.....,tttttt
    wwwwwwww~~~~~~~~~~rr~~~~~~tttttttttttttttttttttt
    wwwwwwww~~~~~~~~~~rr~~~~~~tttttttttttttttttttttt
    wwwwwwww~~~~~~rr~~~~~~~~~~tttttttttttttttttttttt
    wwwwwwww~~~~~~rr~~~~~~~~~~tttttttttttttttttttttt
    wwwwwwwwwwwwwwwwwwwwwwwwwwtttttttttttttttttttttt
    wwwwwwwwwwwwwwwwwwwwwwwwwwtttttttttttttttttttttt
    wwwwwwwwwwwwwwwwwwwwwwwwwwtttttttttttttttttttttt
    wwwwwwwwwwwwwwwwwwwwwwwwwwtttttttttttttttttttttt
  ]],
  things = {
    { "mart", 30, 5 }, { "center", 35, 5 }, { "pinkHome", 24, 11 }, { "pinkHome", 32, 13 },
    { "pinkHome", 38, 17 },
  },
  doors = {
    { 37, 5, "door", to = "JO_CHERRYGROVE_CENTER", at = 1 },
    { 32, 5, "door", to = "JO_CHERRYGROVE_MART", at = 1 },
    { 25, 11, "door", to = "JO_CHERRYGROVE_GYM_HOUSE", at = 1 },
    { 39, 17, "door", to = "JO_CHERRYGROVE_EVOLUTION_HOUSE", at = 1 },
    { 33, 13, "door", to = "JO_CHERRYGROVE_GUIDE_HOUSE", at = 1 },
  },
  connections = {
    { map = "JO_ROUTE_29", dir = "east", offset = 0 },
    { map = "JO_ROUTE_30", dir = "north", offset = 16 },
  },
  people = {
    { "OBJ_EVENT_GFX_OLD_MAN_1", 39, 10, "down", name = "guide", hidden = "GUIDE_INSIDE", talk = {
      { "say", "GUIDE: No time for a walk? My legs are\ntired too, to tell the truth.\\p"
        .. "But take this all the same!" },
      SHOES[1],
      { "say", "GUIDE: Now I'm going home.\nGood luck on your journey!" },
      GOES_HOME,
      { "sound", "SE_DOOR" },
      { "leave", "guide" },
      { "set", "GUIDE_INSIDE" },
      { "clear", "GUIDE_OUTSIDE" },
      { "var", "GUIDE", 2 },
    } },
    { "silver", 46, 10, "left", hidden = "SILVER_OFF_ROAD" },
    { "OBJ_EVENT_GFX_WOMAN_1", 35, 15, "down", restless = true, talk = {
      { "ifIs", "GUIDE", 2, yes = {
        { "say", "The old man took you for a walk?\\p"
          .. "He does that with everybody.\nHe must know every stone by now." },
      }, no = {
        { "say", "There's an old man who shows the city\nto newcomers. He's always on\\lthe road from ROUTE 29." },
      } },
    } },
    { "OBJ_EVENT_GFX_YOUNGSTER", 31, 10, "down", restless = true, talk = {
      { "ifIs", "ELM", 2, yes = {
        { "say", "MR. POKéMON's house? Up ROUTE 30,\nand then a good way more." },
      }, no = {
        { "say", "I fought everybody on the road.\\p"
          .. "They fought back. My POKéMON are a\nmess! I need the CENTER…" },
      } },
    } },
    { "OBJ_EVENT_GFX_FISHER", 18, 13, "left", talk = {
      { "ifSet", "MYSTIC_WATER_GIVEN", yes = {
        { "say", "Back to my fishing, then." },
      }, no = {
        { "say", "A POKéMON I caught was holding this.\nI think it's MYSTIC WATER.\\p"
          .. "It's no use to me. Do you want it?" },
        { "item", "ITEM_MYSTIC_WATER" },
        { "set", "MYSTIC_WATER_GIVEN" },
      } },
    } },
  },
  signs = {
    { 41, 12, "CHERRYGROVE CITY\n“It smells of flowers and of the sea.”" },
    { 31, 13, "The GUIDE's home\n“Newcomers, ask for a walk!”" },
  },
  scenes = scenes,
}
